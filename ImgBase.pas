(*****************************************************************************

  Image Base
    Unit version 1.06

  This unit contains structual information defining the basic structures
    common to both 8-bit and 32-bit libraries.

  Features:
    Defines the rudementary data structure for the image system.
    Some key routines are optimized in assembler for optimal performance.

  Versions
    1.00 - Original version derived from various other units.
    1.01 - Minor code improvements.
    1.02 - Minor changes for speed.
    1.03 - Added support for Arm32.
    1.04 - Added Arm64 assembler code.
    1.05 - Minor AMD 64-bit assembler code optimization.
    1.06 - More Optimizations.

  Authors:
    Paul Renaud - 2016-2025, 2003, 2002, 2000, 1999, 1996, 1992.

  Compilers:
    Turbo Pascal versions 6+
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Inte(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the
  Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit ImgBase;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase,
      Semaphor;

    Const
     { Defines the largest integer number }
      Biggest_Integer = 2147483647;

     { Defines the maximum width for an image }
      Maximum_Width = 9000;

     { Defines the maximum height for an image }
      Maximum_Height = 9000;

    Type
     { Defines additional elements for an image }
      Attribute_Type = Set of ( Has_Own_Thread, Has_ZBuffer );

     { Defines base structure for storing and accessing an image }
      Base_Image_Type = Object( Semaphore_Object_Type )
                          X_Area,
                          Y_Area: Word;
                          Identity: Byte;
                          Internal_Attributes: Attribute_Type;
                          Function  Get_Offset( X, Y: LongInt ): LongInt; {virtual;}
                          Procedure Internal_Fill_Line( X1, Y1, X2, Y2: LongInt; Var Data; Width: Word_Type ); virtual;
                         { These routines must be overridden }
                          Procedure Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                          Procedure Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                          Procedure Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                          Procedure Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                          Procedure Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                          Procedure Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                        End;

     { Used for passing writing routine for rotation and skewing routines. }
      Pass_Type = Procedure( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );

     { Holds vital information necessary to make even quicker screen and image exchanges for even better animation. }
      Quick_Object = Object
                       Area,
                       Hold: Pointer;
                       Length,
                       Height: LongInt;
                       X_Area,
                       Position: Integer_Type;
                       Bank: Word;
                       Point1,
                       Point2: Byte;
                       Visible: Boolean;
                       Constructor Start;
                       Destructor Finish;
                     End;

     { Defines a pointer to the quick exchange object }
      Quick_Exchange_Pointer = ^Quick_Exchange_Record;

     { Defines the nodes needed to create as stack of quick exchange records }
      Quick_Exchange_Record = Record
                                Next: Quick_Exchange_Pointer;
                                Data: Quick_Object;
                              End;

     { Defines the quick stack object type for the screen stacking system }
      Quick_Stack_Type = Object( Semaphore_Object_Type )
                           List: Quick_Exchange_Pointer;
                           Constructor Start( Var My_Result: Integer_Type );
                          {$IfDef FreePascal}
                           Destructor Finish;
                          {$Else}
                           Destructor Finish( Var My_Result: Integer_Type );
                          {$EndIf}
                         End;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Uses alternative assembly code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates additional code for debugging }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

   {$IfDef Trace}
    Var
     { defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Image type - Get offset.

    This function returns the offset of
    the given location into the array.
    If the location is out of bounds it
    returns the constant value
      Biggest_Integer.

***************************************)

    Function Base_Image_Type.Get_Offset( X, Y: LongInt ): LongInt;
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset starting' );
       {$EndIf}
        If ( Y > 0 ) and ( X > 0 ) and ( Y <= Y_Area ) and ( X <= X_Area )
          then
            Get_Offset := ( Pred( Y ) * X_Area ) + X
          else
            Get_Offset := Biggest_Integer;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov EAx, Y
        Mov EBx, X
        Cmp EAx, 0
        JLE !Out_Of_Bounds
        Cmp EBx, 0
        Mov EDi, Self
        JLE !Out_Of_Bounds
        Cmp Ax, [ EDi ].Base_Image_Type.Y_Area
        JG !Out_Of_Bounds
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ EDi ].Base_Image_Type.X_Area
       {$Else}
        Mov Cx, [ EDI ].Base_Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf}
        Dec EAx
        Cmp EBx, ECx
        JG !Out_Of_Bounds
        Mul ECx
        Add EAx, EBx
        Jmp !Done
        !Out_Of_Bounds:
        Mov EAx, Biggest_Integer
        !Done:
       {$IfDef Ver30}
        Mov Result, EAx
       {$EndIf}
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EAx, Y
          Mov EBx, X
          Test EAx, EAx
          JLE @Out_Of_Bounds
          Mov EDi, Self
          Test EBx, EBx
          JLE @Out_Of_Bounds
          MovZX ECx, [ EDi ].Base_Image_Type.Y_Area
          MovZX EDx, [ EDi ].Base_Image_Type.X_Area
          Cmp EAx, ECx
          JG @Out_Of_Bounds
          Dec EAx
          Cmp EBx, EDx
          JG @Out_Of_Bounds
          Mul EDx
          Add EAx, EBx
          Jmp @Done
          @Out_Of_Bounds:
          Mov EAx, Biggest_Integer
          @Done:
         {$IfDef FreePascal}
          Mov @Result, EAx
         {$Else}
          Mov Result, EAx
         {$EndIf}
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp word ptr Y + 2, 0
        JNE @Out_Of_Bounds
        Cmp word ptr X + 2, 0
        JNE @Out_Of_Bounds
        Mov Ax, word ptr Y
        Mov Bx, word ptr X
        Cmp Ax, 0
        JBE @Out_Of_Bounds
        Cmp Bx, 0
        JBE @Out_Of_Bounds
        LEs Di, Self
        Cmp Ax, [ Es:Di ].Base_Image_Type.Y_Area
        JA @Out_Of_Bounds
        Mov Cx, [ Es:Di ].Base_Image_Type.X_Area
        Cmp Bx, Cx
        JA @Out_Of_Bounds
        Dec Ax
        Mul Cx
        Add Ax, Bx
        AdC Dx, 0
        Jmp @Done
        @Out_Of_Bounds:
        Mov Ax, $FFFF
        Mov Dx, $7FFF
        @Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RAx, Y
          MovSXD RBx, X
          Test EAx, EAx
          JLE @Out_Of_Bounds
          Mov R8, Self
          Test EBx, EBx
          JLE @Out_Of_Bounds
          MovZX RCx, [ R8 ].Base_Image_Type.Y_Area
          MovZX RDx, [ R8 ].Base_Image_Type.X_Area
          Cmp EAx, ECx
          JG @Out_Of_Bounds
          Dec RAx
          Cmp EBx, EDx
          JG @Out_Of_Bounds
          Mul RDx
          Add RAx, RBx
          Jmp @Done
          @Out_Of_Bounds:
          Mov EAx, Biggest_Integer
          @Done:
          Mov @Result, EAx
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Get_Offset := Biggest_Integer;
        Asm
          LdR R0, Y
          LdR R1, X
          Cmp R0, #0
          BLE .LOut
          LdR R3, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R2, [ R3, Base_Image_Type.Y_Area ]
          LdRH R3, [ R3, Base_Image_Type.X_Area ]
          Cmp R0, R2
          BGt .LOut
          Cmp R1, R3
          BGt .LOut
          Sub R0, R0, #1
          MlA R0, R0, R3, R1
          StR R0, __Result
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Get_Offset := Biggest_Integer;
        Asm
          LdR W0, Y
          LdR W1, X
          Cmp W0, WZR
          B.LE .LOut
          LdR X3, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W2, [ X3, Base_Image_Type.Y_Area ]
          LdRH W3, [ X3, Base_Image_Type.X_Area ]
          Cmp W0, W2
          B.Gt .LOut
          Cmp W1, W3
          B.Gt .LOut
          Sub W0, W0, #1
          MAdd W0, W0, W3, W1
          StR W0, __Result
          .LOut:
        End [ 'W0', 'W1', 'W2', 'W3' ];
       {$Else}
        If ( Y > 0 ) and ( X > 0 ) and ( Y <= Y_Area ) and ( X <= X_Area )
          then
            Get_Offset := ( Pred( Y ) * X_Area ) + X
          else
            Get_Offset := Biggest_Integer;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Get_Offset finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward fill across.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Forward_Fill_Across called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward fill down.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Forward_Fill_Down called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward fill up.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Forward_Fill_Up called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill across.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Backward_Fill_Across called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill down.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Backward_Fill_Down called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill up.

    This procedure is to be overridden.

*************************************************)

    Procedure Base_Image_Type.Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Base_Image_Type.Line_Backward_Fill_Up called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type -  Internal fill line.

    This procedure draws a line of pixels from the
    array across the image area from the first
    specified point to the last one.

*************************************************)

    Procedure Base_Image_Type.Internal_Fill_Line( X1, Y1, X2, Y2: LongInt; Var Data; Width: Word_Type );
      Const
        Title = 'Base_Image_Type.Internal_Fill_Line';
      Var
        A,
        B: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        A := X2 - X1;
        B := Y2 - Y1;
        If A > 0
          then
            If B > 0
              then
                Line_Forward_Fill_Down( X1, Y1, A, B, Data, Width )
              else
                If B < 0
                  then
                    Line_Forward_Fill_Up( X1, Y1, A, -B, Data, Width )
                  else
                    Line_Forward_Fill_Across( X1, Y1, A, B, Data, Width )
          else
            If B > 0
              then
                Line_Backward_Fill_Down( X1, Y1, -A, B, Data, Width )
              else
                If B < 0
                  then
                    Line_Backward_Fill_Up( X1, Y1, -A, -B, Data, Width )
                  else
                    Line_Backward_Fill_Across( X1, Y1, -A, B, Data, Width );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Quick stack type - Start.

    This method initializes the stack
    system type.

***************************************)

    Constructor Quick_Stack_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Quick_Stack_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
            End;
       { Initialize list }
        List := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Quick stack type - Finish.

    This method disposes of the whole
    structure and resets everything to
    it's origional condition.

***************************************)

    Destructor Quick_Stack_Type.Finish;
      Const
        Title = 'Quick_Stack_Type.Finish';
      Var
        Hold: Quick_Exchange_Pointer;
       {$IfDef FreePascal}
        My_Result: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef FreePascal}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$Else}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$EndIf}
        If My_Result = 0
          then
            While List <> Nil do
              Begin
                Hold := List;
                List := List^.Next;
               { Dispose of the memory }
                Memory_Lock;
                Dispose( Hold );
                Memory_Unlock;
              End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Quick object - Start.

    This method initializes the quick
    object.

***************************************)

    Constructor Quick_Object.Start;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Object.Start starting' );
       {$EndIf}
        Area := Nil;
        Hold := Nil;
        Visible := False;
        Bank := 0;
        X_Area := 0;
        Position := 0;
        Length := 0;
        Height := 0;
        Point1 := 0;
        Point2 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Object.Start finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Quick object - Finish.

    This method deinitializes the quick
    object.

***************************************)

    Destructor Quick_Object.Finish;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Object.Finish starting' );
       {$EndIf}
        Area := Nil;
        Hold := Nil;
        Visible := False;
        Bank := 0;
        X_Area := 0;
        Position := 0;
        Length := 0;
        Height := 0;
        Point1 := 0;
        Point2 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Quick_Object.Finish finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgBase.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgBase initialized' );
   {$EndIf}
  End.


