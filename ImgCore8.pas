(*****************************************************************************

  Image Core 8
    Unit version 1.27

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
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to support BeOS.
    1.12 - Updated code to use updated Semaphore and Trace units.
    1.13 - Updated code to support Linux.
    1.20 - Updated code to support Delphi and Windows64.
    1.21 - Updated code for tracing.
    1.22 - Various enhancements for improved performance.
    1.23 - Added Arm 32-bit assembler code.
    1.24 - Revised AMD 64-bit code for faster performance.
    1.25 - Added Arm 64-bit assembler code.
    1.26 - Optimized Arm 64-bit assembler code.
    1.27 - More optimizations for speed

  Authors:
    Paul Renaud - 2019-2025, 2015-2017, 2003-1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.4+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MS-DOS, MDOS, PC-DOS
    Windows Intel(32/64).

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

Unit ImgCore8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

    Uses
      MiscBase,
      Semaphor;

    Type
     { This object is used for generating unique numbers to use for identifying records or objects }
      Element_Number_Type = Object( Semaphore_Object_Type )
                              Constructor Start( Var My_Result: Integer_Type );
                             {$IfDef FreePascal}
                              Destructor Finish;
                             {$Else}
                              Destructor Finish( Var My_Result: Integer_Type );
                             {$EndIf}
                              Function Get_New_Number: LongInt;
                             Private
                              Number: LongInt;
                            End;

     { Defines the basic internal pixel type }
      Image_Element = Byte;

     { Array used for easy access. - DO NOT CHANGE! }
      BImage_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Image_Element ) ) ] of Image_Element;

     {$IfDef Delphi}
      Integer = SmallInt;
     {$EndIf}

     { Defines the type used for the Z buffer }
      ZBuffer_Element = Integer;

     { Defines a mapping for the z-buffer - DO NOT CHANGE! }
      ZBuffer_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( ZBuffer_Element ) ) ] of ZBuffer_Element;

(***************************************

  Procedure:  Blitz insert.

    This procedure quickly puts an image
    into the given image area.

***************************************)

    Procedure Blitz_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                            Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );

(***************************************

  Procedure:  Blitz Exchange.

    This procedure takes the given image
    and exchanges it's contents with the
    given image area except for
    transparent areas.

***************************************)

    Procedure Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                              Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );

(***************************************

  Procedure:  Dump insert.

    This procedure takes an image and
    puts it into the give image area
    without checking for transparency.

***************************************)

    Procedure Dump_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                           Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );

(***************************************

  Procedure:  Blitz 3-dimensional Insert.

    This procedure quickly puts an image
    into the given Z-buffered image.

***************************************)

    Procedure Blitz_3D_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                               Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type;
                               Var ZBuffer: ZBuffer_Type; Depth: Integer );

{----------------------------------------------------------------------------}

  Implementation

   { Uses alternative assembler code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternative faster code }
    {$UnDef Faster}
    {$Define Faster}

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ErrorBse;

    Const
      Z_Element_Size = SizeOf( ZBuffer_Element );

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

    Constructor Element_Number_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Element_Number_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Initialize( My_Result );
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
        New_Number: LongInt;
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
              Error_Dialog( 'ImgCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_New_Number := -My_Result;
              Exit;
            End;
       { Get the new number }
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
              Error_Dialog( 'ImgCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_New_Number := -My_Result;
              Exit;
            End;
       { Set the result }
        Get_New_Number := New_Number;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', New_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put line.

    This procedure gets the data from
    Source and  puts it in the area
    defined by Destination.  Length is
    taken in bytes and represents the
    size of the source in bytes.

***************************************)

    Procedure Put_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          If Source_Array[ Indexer ] <> 0
            then
              Destination_Array[ Indexer ] := Source_Array[ Indexer ];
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
        JECxZ !Finished
        Mov ESi, Source
        Mov EDi, Destination
        !ByteLoop:
        LodSB
        Test Al, Al
        JZ !Over
        StoSB
        Loop !ByteLoop
        Jmp !Finished
        !Over:
        Inc EDi
        Loop !ByteLoop
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          ClD
          JECxZ @Finished
          Mov ESi, Source
          Mov EDi, Destination
          @ByteLoop:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @ByteLoop
          Jmp @Finished
          @Over:
          Inc EDi
          Loop @ByteLoop
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Cx, Length
        ClD
        JCxZ @Finished
        LDs Si, Source
        LEs Di, Destination
        @ByteLoop:
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        Loop @ByteLoop
        Jmp @Finished
        @Over:
        Inc Di
        Loop @ByteLoop
        @Finished:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Length
          ClD
          JRCxZ @Finished
          Mov RSi, Source
          Mov RDi, Destination
          @ByteLoop:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @ByteLoop
          Jmp @Finished
          @Over:
          Inc RDi
          Loop @ByteLoop
          @Finished:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R3, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R3, #0
          BEq .LOut
          .Loop:
          LdRB R0, [ R1 ], #1
          Cmp R0, #0
          StRNEB R0, [ R2 ]
          Add R2, R2, #1
          SubS R3, R3, #1
          BNE .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W3, Length
          LdR X1, Source
          LdR X2, Destination
          CBZ W3, .LOut
          .Loop:
          LdRB W0, [ X1 ], #1
          CBZ W0, .LOver
          StRB W0, [ X2 ]
          .LOver:
          Add X2, X2, #1
          SubS W3, W3, #1
          B.NE .Loop
          .LOut:
        End [ 'W0', 'X1', 'X2', 'W3' ];
       {$Else}
        For Indexer := 1 to Length do
          If Source_Array[ Indexer ] <> 0
            then
              Destination_Array[ Indexer ] := Source_Array[ Indexer ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exchange line.

    This procedure exchanges the data
    from the Source with that in
    Destination.  Length is the size of
    the source in bytes.

***************************************)

    Procedure Exchange_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Indexer: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ] <> 0 ) and ( Destination_Array[ Indexer ] <> 0 )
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
        Mov ECx, Length
        ClD
        JECxZ !Finished
        Mov ESi, Destination
        Mov EDi, Source
        !Around:
        Mov Al, [ EDi ]
        Test Al, Al
        JZ !Over
        Cmp byte ptr [ ESi ], 0
        JE !Over
        XChg Al, [ ESi ]
        StoSB
        Inc ESi
        Loop !Around
        Jmp !Finished
        !Over:
        Inc ESi
        Inc EDi
        Loop !Around
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          ClD
          JECxZ @Finished
          Mov ESi, Destination
          Mov EDi, Source
          XOr EBx, EBx
          @Around:
          Mov Al, [ EDi ]
          Test Al, Al
          JZ @Over
          Cmp [ ESi ], Bl
          JE @Over
          XChg Al, [ ESi ]
          StoSB
          Inc ESi
          Loop @Around
          Jmp @Finished
          @Over:
          Inc ESi
          Inc EDi
          Loop @Around
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Cx, Length
        ClD
        JCxZ @Finished
        LDs Si, Destination
        LEs Di, Source
        @Around:
        Mov Al, [ Es:Di ].Image_Element
        Test Al, Al
        JZ @Over
        Cmp [ Ds:Si ].Image_Element, 0
        JE @Over
        XChg [ Ds:Si ].Image_Element, Al
        StoSB
        Inc Si
        Loop @Around
        Jmp @Finished
        @Over:
        Inc Si
        Inc Di
        Loop @Around
        @Finished:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Indexer: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exchange_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Length
          Mov RSi, Destination
          Mov RDi, Source
          JRCxZ @Finished
          XOr RBx, RBx
          ClD
          @Around:
          Mov Al, [ RDi ]
          Test Al, Al
          JZ @Over
          Cmp [ RSi ], Bl
          JE @Over
          XChg Al, [ RSi ]
          Inc RSi
          StoSB
          Loop @Around
          Jmp @Finished
          @Over:
          Inc RSi
          Inc RDi
          Loop @Around
          @Finished:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R4, Length
          LdR R0, Source
          LdR R1, Destination
          Cmp R4, #0
          BEq .LOut
          .Loop:
          LdRB R2, [ R0 ]
          Cmp R2, #0
          BEq .LOver
          LdRB R3, [ R1 ]
          Cmp R3, #0
          BEq .LOver
          StRB R2, [ R1 ]
          StRB R3, [ R0 ]
          .LOver:
          Add R0, R0, #1
          Add R1, R1, #1
          SubS R4, R4, #1
          BNE .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W4, Length
          LdR X0, Source
          LdR X1, Destination
          CBZ W4, .LOut
          .Loop:
          LdRB W2, [ X0 ]
          CBZ W2, .LOver
          LdRB W3, [ X1 ]
          CBZ W3, .LOver
          StRB W2, [ X1 ]
          StRB W3, [ X0 ]
          .LOver:
          Add X0, X0, #1
          Add X1, X1, #1
          SubS W4, W4, #1
          B.NE .Loop
          .LOut:
        End [ 'X0', 'X1', 'W2', 'W3', 'W4' ];
       {$Else}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ] <> 0 ) and ( Destination_Array[ Indexer ] <> 0 )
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
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump line.

    This procedure gets the data from
    Source and puts it in the area
    defined by Destination.  Length is
    taken in bytes and represents the
    size of the source in bytes.

***************************************)

    Procedure Dump_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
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
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        ClD
        JECxZ !Finished
        Mov ESi, Source
        Mov EDi, Destination
        Rep
          MovSB
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line starting' );
       {$EndIf}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          ClD
          JECxZ @Finished
          Mov ESi, Source
          Mov EDi, Destination
          Rep
            MovSB
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Cx, Length
        ClD
        JCxZ @Finished
        LDs Si, Source
        LEs Di, Destination
        Rep
          MovSB
        @Finished:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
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
          JRCxZ @Finished
          ClD
         {$IfNDef Faster}
          Rep
            MovSB
         {$Else}
          ShR RCx, 1
          JNC @Skip
          MovSB
          @Skip:
          JRCxZ @Finished
          Rep
            MovSW
         {$EndIf}
          @Finished:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BEq .LOut
          .Loop:
          LdRB R3, [ R1 ], #1
          StRB R3, [ R2 ], #1
          SubS R0, R0, #1
          BNE .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          CBZ W0, .LOut
          .Loop:
          LdRB W3, [ X1 ], #1
          StRB W3, [ X2 ], #1
          SubS W0, W0, #1
          B.NE .Loop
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
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put 3-dimensional line.

    This procedure gets the data from
    Source and puts it in the area
    defined by Destination.  Length is
    taken in bytes and represents the
    size of the source in bytes.

***************************************)

    Procedure Put_3D_Line( Var Source, Destination, ZBuffer; Length: Word_Type; Depth: Integer );
     {$IfNDef Optimize}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Z_Buffer_Array: ZBuffer_Type absolute ZBuffer;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line starting' );
       {$EndIf}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ] <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Destination_Array[ Indexer ] := Source_Array[ Indexer ];
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        Mov Bx, Depth
        JECxZ !Finished
        Mov EDi, Destination
        Mov ESi, Source
        Mov EDx, ZBuffer
        ClD
        !ByteLoop:
        LodSB
        Test Al, Al
        JZ !Over1
        Cmp [ EDx ], Bx
        JL !Over1
        Mov [ EDx ], Bx
        Add EDx, 2
        StoSB
        Loop !ByteLoop
        Jmp !Finished
        !Over1:
        Add EDx, Z_Element_Size
        Inc EDi
        Loop !ByteLoop
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ECx, Length
          Mov Bx, Depth
          JECxZ @Finished
          Mov EDi, Destination
          Mov ESi, Source
          Mov EDx, ZBuffer
          ClD
          @ByteLoop:
          LodSB
          Test Al, Al
          JZ @Over1
          Cmp [ EDx ], Bx
          JL @Over1
          Mov [ EDx ], Bx
          Add EDx, Z_Element_Size
          StoSB
          Loop @ByteLoop
          Jmp @Finished
          @Over1:
          Add EDx, Z_Element_Size
          Inc EDi
          Loop @ByteLoop
          @Finished:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Mov Bx, Depth
        Mov Cx, Length
        JCxZ @FinishedPL
        LEs Di, Destination
        LDs Si, Source
        @ByteLoopPL:
        LodSB
        Test Al, Al
        JZ @OverPL
        Push Es
        Push Di
        LEs Di, ZBuffer
        Cmp [ Es:Di ].Zbuffer_Element, Bx
        JL @OverPA
        Mov [ Es:Di ].Zbuffer_Element, Bx
        Add word ptr ZBuffer, Z_Element_Size
        Pop Di
        Pop Es
        StoSB
        Loop @ByteLoopPL
        Jmp @FinishedPL
        @OverPA:
        Pop Di
        Pop Es
        @OverPL:
        Add word ptr ZBuffer, Z_Element_Size
        Inc Di
        Loop @ByteLoopPL
        @FinishedPL:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Array: BImage_Type absolute Source;
        Destination_Array: BImage_Type absolute Destination;
        Z_Buffer_Array: ZBuffer_Type absolute ZBuffer;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Length
          MovZX RBx, Depth
          Mov RDi, Destination
          Mov RSi, Source
          Mov EDx, ZBuffer
          JRCxZ @Finished
          ClD
          @ByteLoop:
          LodSB
          Test Al, Al
          JZ @Over1
          Cmp [ EDx ], Bx
          JL @Over1
          Mov [ EDx ], Bx
          Add EDx, Z_Element_Size
          StoSB
          Loop @ByteLoop
          Jmp @Finished
          @Over1:
          Add EDx, Z_Element_Size
          Inc RDi
          Loop @ByteLoop
          @Finished:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdRSH R1, Depth
          LdR R2, Source
          LdR R3, Destination
          LdR R4, ZBuffer
          Cmp R0, #0
          BEq .LOut
          .Loop1:
          LdRB R5, [ R2 ], #1
          Cmp R5, #0
          BEq .LOver
          LdRSH R6, [ R4 ]
          Cmp R6, R1
          BLt .LOver
          StRB R5, [ R3 ]
          StRH R1, [ R4 ]
          .LOver:
          Add R3, R3, #1
          Add R4, R4, Z_Element_Size
          SubS R0, R0, #1
          BNE .Loop1
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdRSH W1, Depth
          LdR X2, Source
          LdR X3, Destination
          LdR X4, ZBuffer
          CBZ W0, .LOut
          .Loop1:
          LdRB W5, [ X2 ], #1
          LdRSH W6, [ X4 ]
          CBZ W5, .LOver
          Cmp W6, W1
          B.Lt .LOver
          StRB W5, [ X3 ]
          StRH W1, [ X4 ]
          .LOver:
          Add X3, X3, #1
          Add X4, X4, Z_Element_Size
          SubS W0, W0, #1
          B.NE .Loop1
          .LOut:
        End [ 'W0', 'W1', 'X2', 'X3', 'X4', 'W5', 'W6' ];
       {$Else}
        For Indexer := 1 to Length do
          If ( Source_Array[ Indexer ] <> 0 ) and ( Z_Buffer_Array[ Indexer ] >= Depth )
            then
              Begin
                Z_Buffer_Array[ Indexer ] := Depth;
                Destination_Array[ Indexer ] := Source_Array[ Indexer ];
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_3D_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz 3-dimensional Insert.

    As previously defined.

***************************************)

    Procedure Blitz_3D_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                               Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type;
                               Var ZBuffer: ZBuffer_Type; Depth: Integer );
     {$IfNDef Optimize}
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
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EBx, Start
        Mov EDx, Top
        Inc EBx
        Mov ESi, Area1
        Mov EDi, Area2
        Add ESi, Hold1
        Mov EAx, Hold2
        Add EDi, EAx
        Dec EAx
        Dec ESi
        SAL EAx, 1
        Dec EDi
        Add ZBuffer, EAx
        !Biggest_Loop:
        Cmp EBx, Finish
        JG !All_Done
        Cmp EDx, Top_Limit
        JGE !All_Done
        Push ESi
        Push EDi
        Push EBx
        Push EDx
        Mov ECx, Amount
        Mov Bx, Depth
        JECxZ !FinishedPL
        Mov EDx, ZBuffer
        !ByteLoopPL:
        LodSB
        Test Al, Al
        JZ !OverPL
        Cmp [ EDx ], Bx
        JL !OverPL
        Mov [ EDx ], Bx
        Add EDx, Z_Element_Size
        StoSB
        Loop !ByteLoopPL
        Jmp !FinishedPL
        !OverPL:
        Add EDx, Z_Element_Size
        Inc EDi
        Loop !ByteLoopPL
        !FinishedPL:
        Pop EDx
        Pop EBx
        Pop EDi
        Pop ESi
        Add EDi, Hold2_Add
        Mov EAx, Hold2_Add
        Add ESi, Hold1_Add
        SAL EAx, 1
        Inc EDx
        Add ZBuffer, EAx
        Inc EBx
        Jmp !Biggest_Loop
        !All_Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert started' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov EBx, Start
          Mov EDx, Top
          Inc EBx
          Mov ESi, Area1
          Mov EDi, Area2
          Add ESi, Hold1
          Mov EAx, Hold2
          LEA EDi, [ EDi + EAx - 1 ]
          LEA EAx, [ EAx * 2 - 2 ]
          Dec ESi
          Add ZBuffer, EAx
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Cmp EBx, Finish
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
         { Put_3D_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Push ESi
          Push EDi
          Push EBx
          Push EDx
          Mov ECx, Amount
          Mov Bx, Depth
          JECxZ @FinishedPL
          Mov EDx, ZBuffer
          @ByteLoopPL:
          LodSB
          Test Al, Al
          JZ @OverPL
          Cmp [ EDx ], Bx
          JL @OverPL
          Mov [ EDx ], Bx
          Add EDx, Z_Element_Size
          StoSB
          Loop @ByteLoopPL
          Jmp @FinishedPL
          @OverPL:
          Add EDx, Z_Element_Size
          Inc EDi
          Loop @ByteLoopPL
          @FinishedPL:
          Pop EDx
          Pop EBx
          Pop EDi
          Pop ESi
         { Inc( Hold2, Hold2_Add ) }
         { Inc( Hold1, Hold1_Add ) }
          Add EDi, Hold2_Add
          Mov EAx, Hold2_Add
          Add ESi, Hold1_Add
          SAL EAx, 1
         { Repeat the loop }
          Inc EDx
          Add ZBuffer, EAx
          Inc EBx
          Jmp @Biggest_Loop
          @All_Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Mov Bx, Start
        Inc Bx
        Mov Dx, Top
        LDs Si, Area1
        Add Si, Hold1
        Dec Si
        LEs Di, Area2
        Add Di, Hold2
        Dec Di
        Mov Ax, Hold2
        Dec Ax
        SAL Ax, 1
        Add word ptr ZBuffer, Ax
       { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
        @Biggest_Loop:
        Cmp Bx, Finish
        JG @All_Done
        Cmp Dx, Top_Limit
        JGE @All_Done
       { Begin }
        Push Si
        Push Di
        Push word ptr ZBuffer
       { Put_3D_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
        Push Bx
        Mov Bx, Depth
        Mov Cx, Amount
        JCxZ @FinishedPL
        @ByteLoopPL:
        LodSB
        Test Al, Al
        JZ @OverPL
        Push Es
        Push Di
        LEs Di, ZBuffer
        Cmp [ Es:Di ].Zbuffer_Element, Bx
        JL @OverPA
        Mov [ Es:Di ].Zbuffer_Element, Bx
        Add word ptr ZBuffer, Z_Element_Size
        Pop Di
        Pop Es
        StoSB
        Loop @ByteLoopPL
        Jmp @FinishedPL
        @OverPA:
        Pop Di
        Pop Es
        @OverPL:
        Add word ptr ZBuffer, Z_Element_Size
        Inc Di
        Loop @ByteLoopPL
        @FinishedPL:
        Pop Bx
       { Inc( Hold2, Hold2_Add ) }
        Pop word ptr ZBuffer
        Pop Di
        Add Di, Hold2_Add
       { Inc( Hold1, Hold1_Add ) }
        Pop Si
        Add Si, Hold1_Add
        Mov Ax, Hold2_Add
        SAL Ax, 1
        Add word ptr ZBuffer, Ax
       { Repeat the loop }
        Inc Dx
        Inc Bx
        Jmp @Biggest_Loop
        @All_Done:
        Pop Ds
      End;
     {$Else}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert started' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov R9d, Start
          Mov R10d, Hold1
          Mov EDx, Top
          LEA R9, [ R9d + 1 ]
          Mov EDi, Hold2
          Mov R8, ZBuffer
          LEA RDi, [ EDi ]
          LEA R10, [ R10d - 1 ]
          LEA R8, [ R8 + RDi * 2 - 2 ]
          Add RDi, Area2
          Add R10, Area1
          Dec RDi
          Mov R12d, Hold1_Add
          Mov R13d, Hold2_Add
          LEA R12, [ R12d ]
          LEA R13, [ R13d ]
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Cmp R9d, Finish
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
          Mov RSi, R10
          Mov R11, RDi
          Push R8
         { Put_3D_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Mov ECx, Amount
          MovSX RBx, Depth
          JECxZ @FinishedPL
          LEA RCx, [ ECx ]
          @ByteLoopPL:
          LodSB
          Test Al, Al
          JZ @OverPA
          Cmp [ R8 ], Bx
          JL @OverPA
          Mov [ R8 ], Bx
          Add R8, Z_Element_Size
          StoSB
          Loop @ByteLoopPL
          Jmp @FinishedPL
          @OverPA:
          Add R8, Z_Element_Size
          Inc RDi
          Loop @ByteLoopPL
          @FinishedPL:
         { Inc( Hold2, Hold2_Add ) }
          Pop R8
          LEA RDi, [ R11 + R13 ]
         { Inc( Hold1, Hold1_Add ) }
          Add R10, R12
          LEA R8, [ R8 + R13 * 2 ]
         { Repeat the loop }
          Inc RDx
          Inc R9
          Jmp @Biggest_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13' ];
       {$Else}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Put_3D_Line( Area1[ Hold1 ], Area2[ Hold2 ], ZBuffer[ Hold2 ], Amount, Depth );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_3D_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz insert.

    As previously defined.

***************************************)

    Procedure Blitz_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                            Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );
     {$IfNDef Optimize}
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
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EBx, Start
        ClD
        Inc EBx
        Mov EDx, Top
        Mov ESi, Area1
        Mov EDi, Area2
        Add ESi, Hold1
        Add EDi, Hold2
        Dec ESi
        Dec EDi
        !Biggest_Loop:
        Cmp EBx, Finish
        JG !All_Done
        Cmp EDx, Top_Limit
        JGE !All_Done
        Push ESi
        Push EDi
        Mov ECx, Amount
        ShR ECx, 1
        JNC !Start_Main
        LodSB
        Test Al, Al
        JZ !Over
        StoSB
        Jmp !Start_Main
        !Over:
        Inc EDi
        !Start_Main:
        JECxZ !Finished
        !WordLoop:
        LodSW
        Test Al, Al
        JZ !Al_Is_Zero
        Test Ah, Ah
        JZ !Ah_Is_Zero
        StoSW
        Loop !WordLoop
        Jmp !Finished
        !Al_Is_Zero:
        Inc EDi
        Test Ah, Ah
        JZ !Ah_Is_Also_Zero
        Mov Al, Ah
        StoSB
        Loop !WordLoop
        Jmp !Finished
        !Ah_Is_Zero:
        StoSB
        !Ah_Is_Also_Zero:
        Inc EDi
        Loop !WordLoop
        !Finished:
        Pop EDi
        Inc EDx
        Pop ESi
        Inc EBx
        Add EDi, Hold2_Add
        Add ESi, Hold1_Add
        Jmp !Biggest_Loop
        !All_Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EBx, Start
          ClD
          Inc EBx
          Mov EDx, Top
          Mov ESi, Area1
          Mov EDi, Area2
          Add ESi, Hold1
          Add EDi, Hold2
          Dec ESi
          Dec EDi
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Cmp EBx, Finish
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
          Push ESi
          Push EDi
         { Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Mov ECx, Amount
          ShR ECx, 1
          JNC @Start_Main
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Jmp @Start_Main
          @Over:
          Inc EDi
          @Start_Main:
          JECxZ @Finished
          @WordLoop:
          LodSW
          Test Al, Al
          JZ @Al_Is_Zero
          Test Ah, Ah
          JZ @Ah_Is_Zero
          StoSW
          Loop @WordLoop
          Jmp @Finished
          @Al_Is_Zero:
          Inc EDi
          Test Ah, Ah
          JZ @Ah_Is_Also_Zero
          Mov Al, Ah
          StoSB
          Loop @WordLoop
          Jmp @Finished
          @Ah_Is_Zero:
          StoSB
          @Ah_Is_Also_Zero:
          Inc EDi
          Loop @WordLoop
          @Finished:
         { Inc( Hold2, Hold2_Add ) }
          Pop EDi
          Inc EDx
         { Inc( Hold1, Hold1_Add ) }
          Pop ESi
          Inc EBx
          Add EDi, Hold2_Add
          Add ESi, Hold1_Add
         { Repeat the loop }
          Jmp @Biggest_Loop
          @All_Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Bx, Start
        ClD
        Inc Bx
        Mov Dx, Top
       { Preinitialize the pointers }
        LDs Si, Area1
        LEs Di, Area2
        Add Si, Hold1
        Add Di, Hold2
        Dec Si
        Dec Di
       { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
        @Biggest_Loop:
        Cmp Bx, Finish
        JG @All_Done
        Cmp Dx, Top_Limit
        JGE @All_Done
       { Begin }
        Push Si
        Push Di
       { Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
        Mov Cx, Amount
        ShR Cx, 1
        JNC @Start_Main
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        Jmp @Start_Main
        @Over:
        Inc Di
        @Start_Main:
        JCxZ @Finished
        @WordLoop:
        LodSW
        Test Al, Al
        JZ @Al_Is_Zero
        Test Ah, Ah
        JZ @Ah_Is_Zero
        StoSW
        Loop @WordLoop
        Jmp @Finished
        @Al_Is_Zero:
        Inc Di
        Test Ah, Ah
        JZ @Ah_Is_Also_Zero
        Mov Al, Ah
        StoSB
        Loop @WordLoop
        Jmp @Finished
        @Ah_Is_Zero:
        StoSB
        @Ah_Is_Also_Zero:
        Inc Di
        Loop @WordLoop
        @Finished:
       { Inc( Hold2, Hold2_Add ) }
        Pop Di
        Inc Dx
       { Inc( Hold1, Hold1_Add ) }
        Pop Si
        Inc Bx
        Add Di, Hold2_Add
        Add Si, Hold1_Add
       { Repeat the loop }
        Jmp @Biggest_Loop
        @All_Done:
        Pop Ds
      End;
     {$Else}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov EBx, Start
          Mov EDx, Top
          Mov R8d, Hold1
          Mov R9d, Hold2
          Mov R10d, Hold1_Add
          Mov R11d, Hold2_Add
          Mov R12d, Amount
          LEA RBx, [ EBx + 1 ]
          LEA RDx, [ EDx ]
          LEA R8, [ R8d - 1 ]
          LEA R9, [ R9d - 1 ]
          LEA R10, [ R10d ]
          LEA R11, [ R11d ]
          LEA R12, [ R12d ]
          Add R8, Area1
          Add R9, Area2
          ClD
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Cmp EBx, Finish
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
          Mov RSi, R8
          Mov RDi, R9
         { Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Mov RCx, R12
         {$IfDef Faster}
          JRCxZ @Finished
          @My_Repeat:
         { This code does the processing 16 bytes at a time }
          Cmp RCx, 16
          JLE @Single
          MovDQU Xmm0, [ RSi ]
          MovDQU Xmm1, [ RDi ]
          PXOr Xmm2, Xmm2
          PCmpEqB Xmm2, Xmm0
          VPAndN Xmm0, Xmm2, Xmm0
          PAnd Xmm1, Xmm2
          POr Xmm1, Xmm0
          MovDQU [ RDi ], Xmm1
          Add RSi, 16
          Add RDi, 16
          Sub RCx, 16
          JG @My_Repeat
          JZ @Finished
         { This code does the processing a single byte at a time }
          @Single:
          LodSB
          Test Al, Al
          JZ @Over
          Mov [ RDi ], Al
          @Over:
          Inc RDi
          Loop @My_Repeat
         {$Else}
          JRCxZ @Finished
          @My_Repeat:
          LodSB
          Test Al, Al
          JZ @Over
          Mov [ RDi ], Al
          @Over:
          Inc RDi
          Loop @My_Repeat
         {$EndIf} {Faster}
          @Finished:
         { Inc( Hold1, Hold1_Add ) }
          Add R8, R10
         { Inc( Hold2, Hold2_Add ) }
          Add R9, R11
         { Repeat the loop }
          Inc RDx
          Inc RBx
          Jmp @Biggest_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Arm32}
{$IfDef Old}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ], #1
          Cmp R0, #0
          StRNEB R0, [ R4 ]
          Add R4, R4, #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          LdR R0, Hold1_Add
         (* Inc( Hold2, Hold2_Add ) *)
          LdR R1, Hold2_Add
          Add R7, R7, R0
          Add R6, R6, R1
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
{$Else}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
          LdR R2, Hold1_Add
          LdR R10, Hold2_Add
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ], #1
          Cmp R0, #0
          StRNEB R0, [ R4 ]
          Add R4, R4, #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          Add R7, R7, R2
         (* Inc( Hold2, Hold2_Add ) *)
          Add R6, R6, R10
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'R10' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Area1
          LdR X2, Area2
          LdR W6, Hold2
          LdR W7, Hold1
          LdR W8, Top
         (* Indexer := Succ( Start ) *)
          LdR W9, Start
          Sub X1, X1, #1
          Sub X2, X2, #1
          Add W9, W9, #1
          LdR W10, Top_Limit
          LdR W11, Finish
          LdR W12, Hold1_Add
          LdR W13, Hold2_Add
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          Cmp W9, W11
          B.Gt .LOut
          Cmp W8, W10
          B.GE .LOut
         (* Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR W3, Amount
          Add X5, X1, X7
          Add X4, X2, X6
          .Loop:
          LdRB W0, [ X5 ], #1
          CBZ W0, .LOver
          StRB W0, [ X4 ]
          .LOver:
          Add X4, X4, #1
          SubS W3, W3, #1
          B.Gt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          Add W7, W7, W12
         (* Inc( Hold2, Hold2_Add ) *)
          Add W6, W6, W13
         (* Inc( Top ) *)
          Add W8, W8, #1
         (* Inc( Indexer ) *)
          Add W9, W9, #1
          B .LRepeat
          .LOut:
        End [ 'W0', 'X1', 'X2', 'W3', 'X4', 'X5', 'W6', 'W7', 'W8', 'W9', 'W10', 'W11', 'W12', 'W13' ];
       {$Else}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Put_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
            Inc( Top );
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Blitz Exchange.

    As previously defined.

***************************************)

    Procedure Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                              Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );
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
      Asm
        ClD
        Inc dword ptr Start
        Mov EDx, Top
        Mov EDi, Area2
        Mov ESi, Area1
        Add EDi, Hold2
        Add ESi, Hold1
        Dec EDi
        Dec ESi
        !Biggest_Loop:
        Mov EBx, Finish
        Cmp Start, EBx
        JG !All_Done
        Cmp EDx, Top_Limit
        JGE !All_Done
        Push ESi
        Push EDi
        Mov ECx, Amount
        JECxZ !Short_Finished
        ShR ECx, 1
        JNC !Around
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Over1
        Mov Bl, [ EDi ]
        Test Bl, Bl
        JZ !Over1
        Mov [ EDi ], Al
        Mov [ ESi ], Bl
        !Over1:
        Inc ESi
        Inc EDi
        JECxZ !Finished
        !Around:
        Mov Ax, [ ESi ]
        Mov Bx, [ EDi ]
        Test Al, Al
        JZ !Skip_low
        Test Bl, Bl
        JZ !Skip_low
        Test Ah, Ah
        JZ !Skip_high
        Test Bh, Bh
        JZ !Skip_high
        StoSW
        Mov [ ESi ], Bx
        Add ESi, 2
        Loop !Around
        Jmp !Finished
        !Skip_Low:
        Inc ESi
        Inc EDi
        Test Ah, Ah
        JZ !Skip_high2
        Test Bh, Bh
        JZ !Skip_high2
        Mov [ EDi ], Ah
        Mov [ ESi ], Bh
        !Skip_high2:
        Inc EDi
        Inc ESi
        Loop !Around
        !Short_Finished:
        Jmp !Finished
        !Skip_High:
        Mov [ EDi ], Al
        Mov [ ESi ], Bl
        Add EDi, 2
        Add ESi, 2
        Loop !Around
        !Finished:
        Pop EDi
        Pop ESi
        Add EDi, Hold2_Add
        Add ESi, Hold1_Add
        Inc EDx
        Inc dword ptr Start
        Jmp !Biggest_Loop
        !All_Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Inc Start
          Mov EDx, Top
         { Preinitialize pointers }
          Mov EDi, Area2
          Mov ESi, Area1
          Add EDi, Hold2
          Add ESi, Hold1
          Dec EDi
          Dec ESi
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Mov EBx, Finish
          Cmp Start, EBx
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
          Push ESi
          Push EDi
         { Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Mov ECx, Amount
          JECxZ @Short_Finished
          ShR ECx, 1
          JNC @Around
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Over1
          Mov Bl, [ EDi ]
          Test Bl, Bl
          JZ @Over1
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          @Over1:
          Inc ESi
          Inc EDi
          JECxZ @Finished
          @Around:
          Mov Ax, [ ESi ]
          Mov Bx, [ EDi ]
          Test Al, Al
          JZ @Skip_low
          Test Bl, Bl
          JZ @Skip_low
          Test Ah, Ah
          JZ @Skip_high
          Test Bh, Bh
          JZ @Skip_high
          StoSW
          Mov [ ESi ], Bx
          Add ESi, 2
          Loop @Around
          Jmp @Finished
          @Skip_Low:
          Inc ESi
          Inc EDi
          Test Ah, Ah
          JZ @Skip_high2
          Test Bh, Bh
          JZ @Skip_high2
          Mov [ EDi ], Ah
          Mov [ ESi ], Bh
          @Skip_high2:
          Inc EDi
          Inc ESi
          Loop @Around
          @Short_Finished:
          Jmp @Finished
          @Skip_High:
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          Add EDi, 2
          Add ESi, 2
          Loop @Around
          @Finished:
         { Hold1 := Hold1 + Hold1_Add }
          Pop EDi
         { Hold2 := Hold2 + Hold2_Add }
          Pop ESi
          Add EDi, Hold2_Add
          Add ESi, Hold1_Add
         { Repeat the loop }
          Inc EDx
          Inc Start
          Jmp @Biggest_Loop
          @All_Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Inc Start
        Mov Dx, Top
       { Preinitialize pointers }
        LEs Di, Area2
        LDs Si, Area1
        Add Di, Hold2
        Add Si, Hold1
        Dec Di
        Dec Si
       { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
        @Biggest_Loop:
        Mov Bx, Finish
        Cmp Start, Bx
        JG @All_Done
        Cmp Dx, Top_Limit
        JGE @All_Done
       { Begin }
        Push Si
        Push Di
       { Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
        Mov Cx, Amount
        JCxZ @Finished
        ShR Cx, 1
        JNC @Around
        Mov Al, [ Ds:Si ]
        Test Al, Al
        JZ @Over1
        Mov Bl, [ Es:Di ]
        Test Bl, Bl
        JZ @Over1
        Mov [ Es:Di ], Al
        Mov [ Ds:Si ], Bl
        @Over1:
        Inc Si
        Inc Di
        JCxZ @Finished
        @Around:
        Mov Ax, [ Ds:Si ]
        Mov Bx, [ Es:Di ]
        Test Al, Al
        JZ @Skip_low
        Test Bl, Bl
        JZ @Skip_low
        Test Ah, Ah
        JZ @Skip_high
        Test Bh, Bh
        JZ @Skip_high
        StoSW
        Mov [ Ds:Si ], Bx
        Add Si, 2
        Loop @Around
        Jmp @Finished
        @Skip_Low:
        Inc Si
        Inc Di
        Test Ah, Ah
        JZ @Skip_high2
        Test Bh, Bh
        JZ @Skip_high2
        Mov [ Es:Di ], Ah
        Mov [ Ds:Si ], Bh
        @Skip_high2:
        Inc Di
        Inc Si
        Loop @Around
        Jmp @Finished
        @Skip_High:
        Mov [ Es:Di ], Al
        Mov [ Ds:Si ], Bl
        Add Di, 2
        Add Si, 2
        Loop @Around
        @Finished:
       { Hold1 := Hold1 + Hold1_Add }
        Pop Di
        Add Di, Hold2_Add
       { Hold2 := Hold2 + Hold2_Add }
        Pop Si
        Add Si, Hold1_Add
       { Repeat the loop }
        Inc Dx
        Inc Start
        Jmp @Biggest_Loop
        @All_Done:
        Pop Ds
      End;
     {$Else}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Blitz_Exchange starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Inc Start
          Mov EDx, Top
         { Preinitialize pointers }
          Mov ESi, Hold1
          Mov EDi, Hold2
          LEA RSi, [ ESi - 1 ]
          LEA RDi, [ EDi - 1 ]
          Add RSi, Area1
          Add RDi, Area2
          ClD
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Prefetch [ RDi ]
          Prefetch [ RSi ]
          MovSX RBx, Finish
          Cmp Start, EBx
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
         { Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          MovSXD RCx, Amount
          Mov R8, RSi
          Mov R9, RDi
          JRCxZ @Short_Finished
          ShR RCx, 1
          JNC @Around
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Over1
          Mov Bl, [ RDi ]
          Test Bl, Bl
          JZ @Over1
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          @Over1:
          Inc RSi
          Inc RDi
          JRCxZ @Finished
          @Around:
          Mov Ax, [ RSi ]
          Mov Bx, [ RDi ]
          Test Al, Al
          JZ @Skip_low
          Test Bl, Bl
          JZ @Skip_low
          Test Ah, Ah
          JZ @Skip_high
          Test Bh, Bh
          JZ @Skip_high
          StoSW
          Mov [ RSi ], Bx
          Add RSi, 2
          Loop @Around
          Jmp @Finished
          @Skip_Low:
          Inc RSi
          Inc RDi
          Test Ah, Ah
          JZ @Skip_high2
          Test Bh, Bh
          JZ @Skip_high2
          Mov [ RDi ], Ah
          Mov [ RSi ], Bh
          @Skip_high2:
          Inc RDi
          Inc RSi
          Loop @Around
          @Short_Finished:
          Jmp @Finished
          @Skip_High:
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          Add RDi, 2
          Add RSi, 2
          Loop @Around
          @Finished:
         { Hold1 := Hold1 + Hold1_Add }
          MovSXD RAx, Hold2_Add
         { Hold2 := Hold2 + Hold2_Add }
          MovSXD RBx, Hold1_Add
          LEA RDi, [ R9 + RAx ]
          LEA RSi, [ R8 + RBx ]
         { Repeat the loop }
          Inc RDx
          Inc Start
          Jmp @Biggest_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
{$IfDef Old}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ]
          Cmp R0, #0
          BEq .LOver
          LdRB R1, [ R4 ]
          Cmp R1, #0
          BEq .LOver
          StRB R0, [ R4 ]
          StRB R1, [ R5 ]
          .LOver:
          Add R5, R5, #1
          Add R4, R4, #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          LdR R0, Hold1_Add
         (* Inc( Hold2, Hold2_Add ) *)
          LdR R1, Hold2_Add
          Add R7, R7, R0
          Add R6, R6, R1
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
{$Else}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
          LdR R2, Hold1_Add
          LdR R10, Hold2_Add
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ]
          Cmp R0, #0
          BEq .LOver
          LdRB R1, [ R4 ]
          Cmp R1, #0
          BEq .LOver
          StRB R0, [ R4 ]
          StRB R1, [ R5 ]
          .LOver:
          Add R5, R5, #1
          Add R4, R4, #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          Add R7, R7, R2
         (* Inc( Hold2, Hold2_Add ) *)
          Add R6, R6, R10
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'R10' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W2, Top_Limit
          LdR W6, Hold2
          LdR W7, Hold1
          LdR W8, Top
         (* Indexer := Succ( Start ) *)
          LdR W9, Start
          LdR X10, Area1
          LdR X11, Area2
          LdR W12, Finish
          LdR W13, Hold1_Add
          LdR W14, Hold2_Add
          Add W9, W9, #1
          Sub X10, X10, #1
          Sub X11, X11, #1
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          Cmp W9, W12
          B.Gt .LOut
          Cmp W8, W2
          B.GE .LOut
         (* Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR W3, Amount
          Add X5, X10, X7
          Add X4, X11, X6
          .Loop:
          LdRB W0, [ X5 ]
          LdRB W1, [ X4 ]
          CBZ W0, .LOver
          CBZ W1, .LOver
          StRB W0, [ X4 ]
          StRB W1, [ X5 ]
          .LOver:
          Add X5, X5, #1
          Add X4, X4, #1
          SubS W3, W3, #1
          B.Gt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          Add W7, W7, W13
         (* Inc( Hold2, Hold2_Add ) *)
          Add W6, W6, W14
         (* Inc( Top ) *)
          Add W8, W8, #1
         (* Inc( Indexer ) *)
          Add W9, W9, #1
          B .LRepeat
          .LOut:
        End [ 'W0', 'W1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'W8', 'W9', 'X10', 'X11', 'W12', 'W13', 'W14' ];
       {$Else}
        Indexer := Succ( Start );
        While ( Indexer <= Finish ) and ( Top < Top_Limit ) do
          Begin
            Exchange_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount );
            Inc( Hold1, Hold1_Add );
            Inc( Hold2, Hold2_Add );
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
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump insert.

    As previously defined.

***************************************)

    Procedure Dump_Insert( Start, Finish, Amount, Hold1, Hold2, Hold1_Add, Hold2_Add: Word_Type;
                           Top, Top_Limit: Integer_Type; Var Area1, Area2: BImage_Type );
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
      Asm
        Mov EBx, Start
        ClD
        Inc EBx
        Mov ESi, Area1
        Mov EDi, Area2
        Add ESi, Hold1
        Add EDi, Hold2
        Dec ESi
        Dec EDi
        Mov EDx, Top
        !Biggest_Loop:
        Cmp EBx, Finish
        JG !All_Done
        Cmp EDx, Top_Limit
        JGE !All_Done
        Push ESi
        Push EDi
        Mov ECx, Amount
       {$IfNDef Faster}
        Rep
          MovSB
       {$Else}
        ShR ECx, 1
        JNC !Skip1
        MovSB
        !Skip1:
        JECxZ !Skip2
        Rep
          MovSW
        !Skip2:
       {$EndIf}
        Pop EDi
        Pop ESi
        Add EDi, Hold2_Add
        Add ESi, Hold1_Add
        Inc EDx
        Inc EBx
        Jmp !Biggest_Loop
        !All_Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EBx, Start
          ClD
          Inc EBx
          Mov ESi, Area1
          Mov EDi, Area2
          Add ESi, Hold1
          Add EDi, Hold2
          Dec ESi
          Dec EDi
          Mov EDx, Top
         { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
          @Biggest_Loop:
          Cmp EBx, Finish
          JG @All_Done
          Cmp EDx, Top_Limit
          JGE @All_Done
         { Begin }
          Push ESi
          Push EDi
         { Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
          Mov ECx, Amount
         {$IfNDef Faster}
          Rep
            MovSB
         {$Else}
          ShR ECx, 1
          JNC @Skip1
          MovSB
          @Skip1:
          JECxZ @Skip2
          Rep
            MovSW
          @Skip2:
         {$EndIf}
         { Hold2 := Hold2 + Hold2_Add }
          Pop EDi
         { Hold1 := Hold1 + Hold1_Add }
          Pop ESi
          Add EDi, Hold2_Add
          Add ESi, Hold1_Add
         { Repeat the loop }
          Inc EDx
          Inc EBx
          Jmp @Biggest_Loop
          @All_Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Mov Bx, Start
        ClD
        Inc Bx
        Mov Dx, Top
       { Preinitialize the pointers }
        LDs Si, Area1
        LEs Di, Area2
        Add Si, Hold1
        Add Di, Hold2
        Dec Si
        Dec Di
       { While ( Indexer <= Finish ) and ( Top < Top_Limit ) do }
        @Biggest_Loop:
        Cmp Bx, Finish
        JG @All_Done
        Cmp Dx, Top_Limit
        JGE @All_Done
       { Begin }
        Push Si
        Push Di
       { Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) }
        Mov Cx, Amount
        Rep
          MovSB
       { Hold2 := Hold2 + Hold2_Add }
        Pop Di
       { Hold1 := Hold1 + Hold1_Add }
        Pop Si
        Add Di, Hold2_Add
        Add Si, Hold1_Add
       { Repeat the loop }
        Inc Dx
        Inc Bx
        Jmp @Biggest_Loop
        @All_Done:
        Pop Ds
      End;
     {$Else}
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert starting' );
       {$EndIf}
       {$IfDef Arm32}
{$IfDef Old}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ], #1
          StRB R0, [ R4 ], #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          LdR R0, Hold1_Add
         (* Inc( Hold2, Hold2_Add ) *)
          LdR R1, Hold2_Add
          Add R7, R7, R0
          Add R6, R6, R1
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
{$Else}
        Asm
         (* Indexer := Succ( Start ) *)
          LdR R9, Start
          LdR R8, Top
          Add R9, R9, #1
          LdR R7, Hold1
          LdR R6, Hold2
          LdR R2, Hold1_Add
          LdR R10, Hold2_Add
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          LdR R0, Finish
          Cmp R9, R0
          BGt .LOut
          LdR R1, Top_Limit
          Cmp R8, R1
          BGE .LOut
         (* Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR R5, Area1
          LdR R4, Area2
          LdR R3, Amount
          Add R5, R5, R7
          Add R4, R4, R6
          Sub R5, R5, #1
          Sub R4, R4, #1
          .Loop:
          LdRB R0, [ R5 ], #1
          StRB R0, [ R4 ], #1
          SubS R3, R3, #1
          BGt .Loop
         (* Inc( Hold1, Hold1_Add ) *)
          Add R7, R7, R2
         (* Inc( Hold2, Hold2_Add ) *)
          Add R6, R6, R10
         (* Inc( Top ) *)
          Add R8, R8, #1
         (* Inc( Indexer ) *)
          Add R9, R9, #1
          B .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'R10' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
          LdR W1, Top_Limit
          LdR W2, Finish
          LdR W7, Hold1
          LdR W6, Hold2
          LdR W8, Top
         (* Indexer := Succ( Start ) *)
          LdR W9, Start
          LdR W12, Hold1_Add
          LdR W13, Hold2_Add
          LdR X15, Area1
          LdR X14, Area2
          Add W9, W9, #1
          Sub X15, X15, #1
          Sub X14, X14, #1
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          Cmp W9, W2
          B.Gt .LOut
          Cmp W8, W1
          B.GE .LOut
         (* Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR W3, Amount
          Add X5, X15, X7
          Add X4, X14, X6
          CBZ W3, .LOver
          .Loop:
          LdRB W0, [ X5 ], #1
          StRB W0, [ X4 ], #1
          SubS W3, W3, #1
          B.Gt .Loop
          .LOver:
         (* Inc( Hold1, Hold1_Add ) *)
          Add W7, W7, W12
         (* Inc( Hold2, Hold2_Add ) *)
          Add W6, W6, W13
         (* Inc( Top ) *)
          Add W8, W8, #1
         (* Inc( Indexer ) *)
          Add W9, W9, #1
          B .LRepeat
          .LOut:
        End [ 'X0', 'W1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'W8', 'W9', 'W10', 'X12', 'W13', 'X14', 'X15' ];
{$Else}
        Asm
          LdR W2, Finish
          LdR W6, Hold2
          LdR W7, Hold1
          LdR W8, Top
         (* Indexer := Succ( Start ) *)
          LdR W9, Start
          LdR W12, Hold1_Add
          LdR W13, Hold2_Add
          LdR X14, Area2
          LdR X15, Area1
          LdR W16, Top_Limit
          Add W9, W9, #1
          Sub X15, X15, #1
          Sub X14, X14, #1
         (* While ( Indexer <= Finish ) and ( Top < Top_Limit ) do *)
          .LRepeat:
          Cmp W9, W2
          B.Gt .LOut
          Cmp W8, W16
          B.GE .LOut
         (* Dump_Line( Area1[ Hold1 ], Area2[ Hold2 ], Amount ) *)
          LdR W3, Amount
          Add X5, X15, X7
          Add X4, X14, X6
          TBZ W3, #0, .LOver1
          LdRB W0, [ X5 ], #1
          StRB W0, [ X4 ], #1
          Sub W3, W3, #1
          .LOver1:
          TBZ W3, #1, .LOver2
          LdRH W0, [ X5 ], #2
          StRH W0, [ X4 ], #2
          Sub W3, W3, #2
          .LOver2:
          TBZ W3, #2, .LOver3
          LdR W0, [ X5 ], #4
          StR W0, [ X4 ], #4
          Sub W3, W3, #4
          .LOver3:
          TBZ W3, #3, .LOver4
          LdR X0, [ X5 ], #8
          StR X0, [ X4 ], #8
          Sub W3, W3, #8
          .LOver4:
          CBZ W3, .LOver5
          .Loop:
          LdP X0, X1, [ X5 ], #16
          StP X0, X1, [ X4 ], #16
          SubS W3, W3, #16
          B.Gt .Loop
          .LOver5:
         (* Inc( Hold1, Hold1_Add ) *)
          Add W7, W7, W12
         (* Inc( Hold2, Hold2_Add ) *)
          Add W6, W6, W13
         (* Inc( Top ) *)
          Add W8, W8, #1
         (* Inc( Indexer ) *)
          Add W9, W9, #1
          B .LRepeat
          .LOut:
        End [ 'X0', 'W1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'W8', 'W9', 'W10', 'X12', 'W13', 'X14', 'X15', 'W16' ];
{$EndIf}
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
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dump_Insert finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the trace file if needed.
    Verify the element sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImgCore8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgCore8.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Image_Element ) <> 1
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'ImgCore8.Txt: Image_Element size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Error: Image_Element size error!' );
         {$EndIf}
          Severe_Error_Dialog( 'ImgCore8: Image_Element size error', Invalid_Structure );
          RunError( Invalid_Structure );
        End;
    If SizeOf( ZBuffer_Element ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'ImgCore8.Txt: ZBiffer_Element size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDone( Trace_File, 'Error: ZBuffer_Element size error!' );
         {$EndIf}
          Severe_Error_Dialog( 'ImgCore8: ZBuffer_Element size error', Invalid_Structure );
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgCore8 started' );
   {$EndIf}
  End.


