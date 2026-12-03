(*****************************************************************************

  Image Base 8
    Unit version 2.66

  This unit contains structual information defining the basic image class.

  Features:
    Defines the rudementary data structure for the image system.
    Some key routines are optimized in assembler for optimal performance.

  Limitations:
    Some compilers don't implement MaxAvail right so it has to be bypassed.

  Versions
    1.00 - Original version.
    1.10 - Updated unit for DIVE.
    1.20 - Added support for Windows95.
    1.21 - Fixed a few bugs.
    1.22 - Added code for Virtual Pascal.
    2.00 - Did a major code rewrite to object pascal.
    2.10 - Updated code to draw circles better.
    2.20 - Updated code to support Free Pascal compiler.
    2.21 - Updated code to eliminate a minor bug.
    2.30 - Updated code to draw 3-Dimensional lines more accurately
    2.31 - Fixed minor bugs in Intel 16 assembler code.
    2.40 - Updated trace code to use trace unit and other enhancements.
    2.50 - Updated code for Delphi and Windows64.
    2.51 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.52 - Updated code for larger structures in 64 bit mode.
    2.53 - Updates to enhance performance.
    2.54 - Updated code for larger circles/arcs.
    2.55 - Updated code for tracing.
    2.56 - Updated code for consolidation.
    2.57 - Various tweaks for faster preformance.
    2.60 - Minor performance improvements.
    2.61 - Added Arm 32-bit assembler code.
    2.62 - Minor code alterations for increased performance.
    2.63 - Changed AMD 64-bit code for faster performance.
    2.64 - Added Arm 64-bit assembler code.
    2.65 - Additional performance optimizations.
    2.66 - More alterations for speed.

  Authors:
    Paul Renaud - 2016-2025, 2003, 2002, 2000, 1999, 1996, 1992.

  Compilers:
    Turbo Pascal versions 6+
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows(32/64).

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

Unit ImgBase8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set up unit for overlay & Numeric co-processor }
   {$EndIf}

    Uses
      ImgBase,
      ImgCore8,
      MiscBase,
      Semaphor;

    Const
     { This constant is used internally to eliminate errors }
      Image_Identifier = 134;

    Type
     { Pointer to image array type }
      BImage_Type_Pointer = ^BImage_Type;

     { Pointer to zbuffer array type }
      ZBuffer_Type_Pointer = ^ZBuffer_Type;

     { Defines a pointer to Image_Type }
      Image_Pointer_Type = ^Image_Type;

     { These types support the blitz Image exchange system for the rapid animation subsystem. }
      Blitz_Exchange_Pointer = ^Blitz_Exchange_Record;
      Blitz_Exchange_Record = Record
                                New_Image_Pointer,
                                Image_Pointer: Image_Pointer_Type;
                                Next: Blitz_Exchange_Pointer;
                                Top,
                                Hold1,
                                Hold2,
                                Top_Limit: LongInt;
                                Size1,
                                Size2,
                                Start,
                                Finish,
                                Amount: Word_Type;
                                Visible: Boolean;
                              End;

     { Defines structure for storing and accessing an image }
      Image_Type = Object( Base_Image_Type )
                     Image_Area: BImage_Type_Pointer;
                     ZBuffer: ZBuffer_Type_Pointer;
                     Constructor Start( Width, Height: Word; Var My_Result: Integer_Type );
                     Constructor Start2( Var My_Result: Integer_Type );
                    {$IfDef FreePascal}
                     Destructor Finish; virtual;
                    {$Else}
                     Destructor Finish( Var My_Result: Integer_Type ); virtual;
                    {$EndIf}
                     Function  Add_Zbuffer: Boolean;
                     Function  Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type; virtual;
                     Procedure Internal_3D_Horizontal_Fill_Line( X, Y, Z, Amount: LongInt; Var Data );
                     Procedure Internal_Clear_zBuffer;
                     Procedure Internal_Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                               C2_X, C2_Y, Depth, Color: LongInt );
                     Procedure Internal_Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                                X_Radius, Y_Radius, Color: LongInt );
                     Procedure Internal_Draw_3D_Ellipse( CX, CY, CZ, X_Radius, Y_Radius, Color: LongInt );
                     Procedure Internal_Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2, Color: LongInt );
                     Procedure Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                            C2_X, C2_Y, Color: LongInt ); virtual;
                     Procedure Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius,
                                                            Y_Radius, Color: LongInt ); virtual;
                     Procedure Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius, Color: LongInt ); virtual;
                     Procedure Internal_Draw_Line( X1, Y1, X2, Y2, Color: LongInt ); virtual;
                     Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                        Var Data: Blitz_Exchange_Record );
                     Procedure Internal_Exchange_Pixel( Column, Row: LongInt; Var Color: LongInt ); virtual;
                     Procedure Internal_Fill_Image( Color: LongInt ); virtual;
                     Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Function  Internal_Get_Pixel( Column, Row: LongInt ): LongInt; virtual;
                     Procedure Internal_Plot_3D_Pixel( Column, Row: LongInt;
                                                       Depth: ZBuffer_Element; Color: LongInt );
                     Procedure Internal_Plot_Pixel( Column, Row, Color: LongInt ); virtual;
                     Procedure Internal_Put_3D_Image( Left, Top, Depth: LongInt; Var New_Image: Image_Type );
                     Procedure Internal_Put_3D_Pixel( Column, Row: LongInt;
                                                      Depth: ZBuffer_Element; Color: LongInt );
                     Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Procedure Internal_Put_Pixel( Column, Row, Color: LongInt ); virtual;
                     Procedure Internal_Rotate_Put_Image( X, Y, Rotation: LongInt; Var New_Image: Image_Type ); virtual;
                     Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Procedure Internal_Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: Integer_Type;
                                                        Var New_Image: Image_Type ); virtual;
                     Procedure Internal_Twist_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt;
                                                         Var Data; Width, Height: LongInt ); virtual;
                     Function  Plot_Pixel( X, Y, Color: LongInt ): Integer_Type; virtual;
                     Function  Pop_Image( Var Data: Blitz_Exchange_Record ): Integer_Type; virtual;
                     Function  Push_Image( Left, Top: LongInt; Var Image: Image_Type;
                                           Var Data: Blitz_Exchange_Record ): Integer_Type;
                     Function  Put_3D_Image( Left, Top, Depth: LongInt; Var New_Image: Image_Type ): Integer_Type;
                     Function  Put_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type; virtual;
                     Function  Set_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type; virtual;
                    Private
                     Function  Calculate_Size( X_Size, Y_Size: Word ): LongInt;
                     Procedure Image_Backward_Fill_Down( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                         X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Backward_Fill_Up( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                       X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Forward_Fill_Down( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                        X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Forward_Fill_Up( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                      X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Down( X, Y, A, B, Color: LongInt );
                     Procedure Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Up( X, Y, A, B, Color: LongInt );
                   End;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates alternative code for faster performance }
    {$UnDef Faster}
    {$Define Faster}

   { Uses alternative assembly code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    Const
     { This value defines the limit to the resolution of the Bezier Spline. }
      Bezier_Spline_Time_Limit = 100;

     { This defines internal error codes }
      Generic_Error = 1000;
      Not_Supported = 1001;

   {$IfDef Trace}
    Var
     { defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}
{$IfNDef SpeedPascal}
{----------------------------------------------------------------------------}

(***************************************

  These procedure are defined here to
  take the place of the specific types
  since only the Speed Pascal/2 compiler
  allows methods to be used as variable
  procedures.

***************************************)

    Procedure My_Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Down( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Up( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Across( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Forward_Fill_Down( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Forward_Fill_Up( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer ); Far;
      Begin
        With Image_Type( Image^ ) do
          Line_Forward_Fill_Across( X, Y, A, B, Data, Amount );
      End;

{----------------------------------------------------------------------------}
{$EndIf} {SP}
{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Image type - Start.

    This method starts the image type
    structure and allocates the image
    area.

***************************************)

    Constructor Image_Type.Start( Width, Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Image_Type.Start';
      Var
        Size: LongInt;
        Available_Memory: Maximum_Size;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the core object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Image_Area := Nil;
        ZBuffer := Nil;
        X_Area := 0;
        X_Area := 0;
       { Adjust the Image to proper dimensions }
        If Width < 1
          then
            Width := 1
          else
            If Width > Maximum_Width
              then
                Width := Maximum_Width;
        If Height < 1
          then
            Height := 1
          else
            If Height > Maximum_Height
              then
                Height := Maximum_Height;
       { Calculate size of memory block needed }
        Size := Calculate_Size( Width, Height );
       { Get largest block available from system }
        Available_Memory := BlockAvail;
       { Clip block size to largest allowable block }
        If Available_Memory > Memory_Block_Limit
          then
            Available_Memory := Memory_Block_Limit;
       { Attempt memory allocation }
        If Size > Available_Memory
          then
            Image_Area := Nil
          else
            GetMem_Lock( Image_Area, Size );
       { If unsuccessful then exit }
        If Image_Area = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error!' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ' memory allocation error!', My_Result );
             {$EndIf}
              Exit;
            End;
       { Finally initialize the memory block }
        X_Area := Width;
        Y_Area := Height;
        Identity := Image_Identifier;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Constructor:  Image type - Start 2.

    This method starts the image type
    structure without allocating
    anything.

***************************************)

    Constructor Image_Type.Start2( Var My_Result: Integer_Type );
      Const
        Title = 'Image_Type.Start2';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the core object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Image_Area := Nil;
        ZBuffer := Nil;
        X_Area := 0;
        X_Area := 0;
        Identity := Image_Identifier;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Image type - Finish.

    This method deallocates the image
    type structure, it's image area and
    it's Z-buffer if necessary.

***************************************)

    Destructor Image_Type.Finish;
      Const
        Title = 'Image_Type.Finish';
      Var
       {$IfDef FreePascal}
        My_Result,
       {$EndIf}
        Data_Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the core object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Dispose of the memory }
        Identity := Succ( Image_Identifier );
        Data_Size := Calculate_Size( X_Area, Y_Area );
        If Image_Area <> Nil
          then
            Begin
              FreeMem_Lock( Image_Area, Data_Size );
              Image_Area := Nil;
            End;
        If ZBuffer <> Nil
          then
            Begin
              Data_Size := X_Area * Y_Area;
              Data_Size := Data_Size * SizeOf( Zbuffer_Element );
              FreeMem_Lock( ZBuffer, Data_Size );
              ZBuffer := Nil;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Calculate size.

    This function returns the size of
    the area needed to hold an image of
    the given dimensions.  It's size
    returned is in bytes.

***************************************)

    Function Image_Type.Calculate_Size( X_Size, Y_Size: Word ): LongInt;
      Const
        Title = 'Image_Type.Calculate_Size';
      Var
        X_Hold,
        Y_Hold,
        My_Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Needed with Turbo Pascal since it doesn't return a longint for two word values }
        X_Hold := X_Size;
        Y_Hold := Y_Size;
        My_Size := X_Hold * Y_Hold;
       { Set the return value }
        Calculate_Size := My_Size * SizeOf( Image_Element );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Add zbuffer.

    This function attempts to allocate
    the Z-buffer for the image
    structure. It returns false if it
    fails.

***************************************)

    Function Image_Type.Add_ZBuffer: Boolean;
      Const
        Title = 'Image_Type.Add_ZBuffer';
      Var
        Available_Memory: Maximum_Size;
        ZBuffer_Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Allocate the Z_Buffer if possible }
        ZBuffer_Size := X_Area * Y_Area;
        ZBuffer_Size := ZBuffer_Size * SizeOf( ZBuffer_Element );
        Available_Memory := BlockAvail;
        If Available_Memory > Memory_Block_Limit
          then
            Available_Memory := Memory_Block_Limit;
        If ZBuffer_Size > Available_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory check error' );
             {$EndIf}
              Add_ZBuffer := False;
              Exit;
            End;
        GetMem_Lock( ZBuffer, ZBuffer_Size );
       { Set the return code }
        Add_ZBuffer := ZBuffer <> Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, size is ', ZBuffer_Size );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal plot pixel.

    This procedure puts a pixel in the image at
    the specified location.  If out of bounds, it
    does nothing.

*************************************************)

    Procedure Image_Type.Internal_Plot_Pixel( Column, Row, Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_Plot_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Hold := Get_Offset( Column, Row );
        If Hold <> Biggest_Integer
          then
            Image_Area^[ Hold ] := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov EAx, Row
        Mov EBx, Column
        Cmp EAx, 0
        JLE !Done
        Cmp EBx, 0
        Mov EDi, Self
        JLE !Done
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Cx, [ EDi ].Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf}
        Cmp Ax, [ EDi ].Image_Type.Y_Area
        JG !Done
        Dec EAx
        Cmp EBx, ECx
        JG !Done
        Dec EBx
        Mul ECx
        Mov ECx, Color
        Mov EDi, [ EDi ].Image_Type.Image_Area
        Add EBx, EAx
        Mov [ EDi + EBx ], Cl
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push EDx
          Push EDi
          Mov EAx, Row
          Mov EBx, Column
          Test EAx, EAx
          JLE @Done
          Mov EDi, Self
          Test EBx, EBx
          JLE @Done
          MovZX ECx, [ EDi ].Image_Type.X_Area
          Cmp Ax, [ EDi ].Image_Type.Y_Area
          JG @Done
          Dec EAx
          Cmp EBx, ECx
          JG @Done
          Mul ECx
          Mov EDi, [ EDi ].Image_Type.Image_Area
          Mov ECx, Color
          LEA EBx, [ EBx + EAx - 1 ]
          Mov [ EDi + EBx ], Cl
          @Done:
          Pop EDi
          Pop EDx
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Cmp word ptr Row + 2, 0
        JNE @Done
        Cmp word ptr Column + 2, 0
        JNE @Done
        Mov Ax, word ptr Row
        Mov Bx, word ptr Column
        Cmp Ax, 0
        JBE @Done
        Cmp Bx, 0
        JBE @Done
        LEs Di, Self
        Cmp Ax, [ Es:Di ].Image_Type.Y_Area
        JA @Done
        Mov Cx, [ Es:Di ].Image_Type.X_Area
        Dec Ax
        Cmp Bx, Cx
        JA @Done
        Dec Bx
        Mul Cx
        LEs Di, [ Es:Di ].Image_Type.Image_Area
        Add Bx, Ax
        Mov Al, byte ptr Color
        Mov [ Es:Di + Bx ].Image_Element, Al
        @Done:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Internal_Plot_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov EAx, Row
          Mov EBx, Column
          Mov R8, Self
          Test EAx, EAx
          JLE @Done
          Test EBx, EBx
          JLE @Done
          MovZX EDx, [ R8 ].Image_Type.X_Area
          Cmp Ax, [ R8 ].Image_Type.Y_Area
          JG @Done
          Cmp EBx, EDx
          JG @Done
          Dec EAx
          Mov ECx, Color
          Mul EDx
          Mov R8, [ R8 ].Image_Type.Image_Area
          LEA RBx, [ EBx + EAx - 1 ]
          Mov [ R8 + RBx ], Cl
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LOut
          LdR R2, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R3, [ R2, Image_Type.X_Area ]
          LdRH R4, [ R2, Image_Type.Y_Area ]
          Cmp R1, R3
          BGt .LOut
          Cmp R0, R4
          BGt .LOut
          LdR R4, [ R2, Image_Type.Image_Area ]
          Sub R0, R0, #1
          Sub R1, R1, #1
          LdR R2, Color
          MlA R1, R0, R3, R1
          StRB R2, [ R4, R1 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LOut
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W3, [ X2, Image_Type.X_Area ]
          LdRH W4, [ X2, Image_Type.Y_Area ]
          Cmp W1, W3
          B.Gt .LOut
          Cmp W0, W4
          B.Gt .LOut
          LdR X4, [ X2, Image_Type.Image_Area ]! (* Bypass alignment problem *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          LdR W2, Color
          UMAddL X1, W0, W3, X1
          StRB W2, [ X4, X1 ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              Image_Area^[ Hold ] := Color;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal put pixel.

    This procedure puts a pixel in the image at
    the specified location.  If out of bounds, or
    if the new color is clear, it does nothing.

*************************************************)

    Procedure Image_Type.Internal_Put_Pixel( Column, Row, Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_Put_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Color <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  Image_Area^[ Hold ] := Color;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        XOr EDx, EDx
        Cmp Color, Dl
        JE !Done
        Mov EAx, Row
        Mov EBx, Column
        Cmp EAx, EDx
        JLE !Done
        Mov EDi, Self
        Cmp EBx, EDx
        JLE !Done
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Cx, [ EDi ].Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf}
        Cmp Ax, [ EDi ].Image_Type.Y_Area
        JG !Done
        Dec EAx
        Cmp EBx, ECx
        JG !Done
        Dec EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
        Mul ECx
        Mov EDx, Color
        Add EBx, EAx
        Mov [ EDi + EBx ], Dl
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Put_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
          Cmp Color, 0
          JE @Done
          Mov EAx, Row
          Mov EBx, Column
          Test EAx, EAx
          JLE @Done
          Mov EDi, Self
          Test EBx, EBx
          JLE @Done
          MovZX EDx, [ EDi ].Image_Type.X_Area
          Cmp Ax, [ EDi ].Image_Type.Y_Area
          JG @Done
          Dec EAx
          Cmp EBx, EDx
          JG @Done
          Mov EDi, [ EDi ].Image_Type.Image_Area
          Mov ECx, Color
          Mul EDx
          LEA EBx, [ EBx + EAx - 1 ]
          Mov [ EDi + EBx ], Cl
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Put_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Internal_Put_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8d, Color
          Mov EAx, Row
          Mov EBx, Column
          Test R8d, R8d
          JZ @Done
          Test EAx, EAx
          JLE @Done
          Mov R9, Self
          Test EBx, EBx
          JLE @Done
          MovZX EDx, [ R9 ].Image_Type.Y_Area
          MovZX ECx, [ R9 ].Image_Type.X_Area
          Mov R9, [ R9 ].Image_Type.Image_Area
          Cmp EAx, EDx
          JG @Done
          Cmp EBx, ECx
          JG @Done
          Dec EAx
          Mul ECx
          LEA RBx, [ EBx + EAx - 1 ]
          Mov [ R9 + RBx ], R8b
          @Done:
        End [ 'EAx', 'RBx', 'ECx', 'EDx', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R5, Color
          LdR R0, Row
          LdR R1, Column
          Cmp R5, #0
          BEq .LOut
          Cmp R0, #0
          BLE .LOut
          LdR R2, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R3, [ R2, Image_Type.X_Area ]
          LdRH R4, [ R2, Image_Type.Y_Area ]
          Cmp R1, R3
          BGt .LOut
          Cmp R0, R4
          BGt .LOut
          LdR R4, [ R2, Image_Type.Image_Area ]
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R1, R0, R3, R1
          StRB R5, [ R4, R1 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W5, Color
          LdR W0, Row
          LdR W1, Column
          CBZ W5, .LOut
          Cmp W0, WZR
          B.LE .LOut
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W3, [ X2, Image_Type.X_Area ]
          LdRH W4, [ X2, Image_Type.Y_Area ]
          Cmp W1, W3
          B.Gt .LOut
          Cmp W0, W4
          B.Gt .LOut
          LdR X4, [ X2, Image_Type.Image_Area ]! (* Bypass alignment problem *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X1, W0, W3, X1
          StRB W5, [ X4, X1 ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
       {$Else}
        If ( Color <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              Image_Area^[ Hold ] := Color;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal exchange pixel.

    This procedure attempts to exchange the pixel
    at the specified location with the new value.
    If the location is invalid, or either of the
    new pixels is clear, it does nothing.

*************************************************)

    Procedure Image_Type.Internal_Exchange_Pixel( Column, Row: LongInt; Var Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_Exchange_Pixel';
      Var
        Hold: LongInt;
        Stuff: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Color <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  Begin
                    Stuff := Image_Area^[ Hold ];
                    If Stuff <> 0
                      then
                        Begin
                          Image_Area^[ Hold ] := Color;
                          Color := Stuff;
                        End;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
        Mov ESi, Color
        Cmp byte ptr [ ESi ], 0
        Mov EAx, Row
        JE !Done
        Cmp EAx, 0
        Mov EBx, Column
        JLE !Done
        Cmp EBx, 0
        Mov EDi, Self
        JLE !Done
        Cmp Ax, [ EDi ].Image_Type.Y_Area
        JG !Done
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Cx, [ EDi ].Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf} {Ver30}
        Cmp EBx, ECx
        JG !Done
        Dec EAx
        Mul ECx
        Dec EBx
        Add EBx, EAx
        Mov EDi, [ EDi ].Image_Type.Image_Area
        Mov Al, [ ESi ]
        Cmp byte ptr [ EDi + EBx ], 0
        JE !Done
        XChg Al, [ EDi + EBx ]
        Mov [ ESi ], Al
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Exchange_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ESi, Color
          Mov EAx, Row
          Cmp byte ptr [ ESi ], 0
          JE @Done
          Test EAx, EAx
          Mov EBx, Column
          JLE @Done
          Test EBx, EBx
          Mov EDi, Self
          JLE @Done
          Cmp Ax, [ EDi ].Image_Type.Y_Area
          JG @Done
          MovZX ECx, [ EDi ].Image_Type.X_Area
          Dec EAx
          Cmp EBx, ECx
          JG @Done
          Mul ECx
          Mov EDi, [ EDi ].Image_Type.Image_Area
          LEA EBx, [ EBx + EAx - 1 ]
          Mov Al, [ ESi ]
          Cmp byte ptr [ EDi + EBx ], 0
          JE @Done
          XChg Al, [ EDi + EBx ]
          Mov [ ESi ], Al
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Exchange_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        Cmp word ptr Row + 2, 0
        JNE @Done
        Cmp word ptr Column + 2, Dx
        JNE @Done
        LDs Si, Color
        Cmp [ Ds:Si ].Image_Element, 0
        JE @Done
        Mov Ax, word ptr Row
        Mov Bx, word ptr Column
        Cmp Ax, 0
        JBE @Done
        Cmp Bx, 0
        JBE @Done
        LEs Di, Self
        Cmp Ax, [ Es:Di ].Image_Type.Y_Area
        JA @Done
        Mov Cx, [ Es:Di ].Image_Type.X_Area
        Cmp Bx, Cx
        JA @Done
        Dec Ax
        Mul Cx
        Dec Bx
        Add Bx, Ax
        LEs Di, [ Es:Di ].Image_Type.Image_Area
        Mov Al, [ Ds:Si ].Image_Element
        Cmp [ Es:Di + Bx ].Image_Element, 0
        JE @Done
        XChg [ Es:Di + Bx ].Image_Element, Al
        Mov [ Ds:Si ].Image_Element, Al
        @Done:
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'Image_Type.Internal_Exchange_Pixel';
      Var
        Image_Pointer: ^Image_Element;
        Hold: LongInt;
        Stuff: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R6, Color
          LdR R0, Row
          LdR R5, [ R6 ]
          LdR R1, Column
          Cmp R5, #0
          BEq .LOut
          Cmp R0, #0
          BLE .LOut
          LdR R2, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R3, [ R2, Image_Type.X_Area ]
          LdRH R4, [ R2, Image_Type.Y_Area ]
          Cmp R1, R3
          BGt .LOut
          Cmp R0, R4
          BGt .LOut
          LdR R4, [ R2, Image_Type.Image_Area ]
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R1, R0, R3, R1
          LdRB R3, [ R4, R1 ]
          Cmp R3, #0
          BEq .LOut
          StRB R5, [ R4, R1 ]
          StR R3, [ R6 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
{Untested alpha code}
Write( 'ImgBase8-a ' );
        Asm
          LdR X6, Color
          LdR W0, Row
          LdR W5, [ X6 ]
          LdR W1, Column
          CBZ W5, .LOut
          Cmp W0, WZR
          B.LE .LOut
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W3, [ X2, Image_Type.X_Area ]
          LdRH W4, [ X2, Image_Type.Y_Area ]
          Cmp W1, W3
          B.Gt .LOut
          Cmp W0, W4
          B.Gt .LOut
          LdR X4, [ X2, Image_Type.Image_Area ]! (* bypass alignment problem *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X1, W0, W3, X1
          LdRB W3, [ X4, X1 ]
          CBZ W3, .LOut
          StRB W5, [ X4, X1 ]
          StR W3, [ X6 ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6' ];
       {$Else}
        If ( Color <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              Image_Pointer := Addr( Image_Area^[ Hold ] );
              Stuff := Image_Pointer^;
              If Stuff <> 0
                then
                  Begin
                    Image_Pointer^ := Color;
                    Color := Stuff;
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(***********************************************************

  Procedure:  Image type - Internal plot 3-dimensional pixel.

    This procedure attempts to alter the pixel color at the
    given location.  If the current depth at the location is
    less than the new pixels depth, or the location is out
    of the image, it does nothing.

***********************************************************)

    Procedure Image_Type.Internal_Plot_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element; Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_Plot_3D_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              If ZBuffer^[ Hold ] > Depth
                then
                  Begin
                    Image_Area^[ Hold ] := Color;
                    ZBuffer^[ Hold ] := Depth;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { If Row <= 0 then exit }
        Mov EAx, Row
        Mov EDi, Column
        Cmp EAx, 0
        JLE !Done
       { If Column <= 0 then exit }
        Mov ESi, Self
        Cmp EDi, 0
        JLE !Done
       { If Row > Y_Area then exit }
        Cmp Ax, [ ESi ].Image_Type.Y_Area
        JG !Done
       { If Column > X_Area then exit }
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ ESi ].Image_Type.X_Area
       {$Else}
        Mov Cx, [ ESi ].Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf}
        Cmp EDi, ECx
        JG !Done
       { Calculate offset }
        Dec EAx
        Mul ECx
        Dec EDi
       { If Depth > ZBuffer[ Hold ] then exit }
        Mov EBx, [ ESi ].Image_Type.ZBuffer
        Add EDi, EAx
        Mov Ax, Depth
        Cmp Ax, [ EDi * 2 + EBx ]
        JG !Done
       { ZBuffer[ Hold ] := Depth }
        Mov [ EDi * 2 + EBx ], Ax
       { Area[ Hold ] := Color }
        Mov EAx, Color
        Mov EBx, [ ESi ].Image_Type.Image_Area
        Mov [ EDi + EBx ], Al
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_3D_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
         { If Row <= 0 then exit }
          Mov EAx, Row
          Mov EDi, Column
          Test EAx, EAx
          JLE @Done
         { If Column <= 0 then exit }
          Mov ESi, Self
          Test EDi, EDi
          JLE @Done
         { If Column > X_Area then exit }
          MovZX ECx, [ ESi ].Image_Type.X_Area
         { If Row > Y_Area then exit }
          Cmp Ax, [ ESi ].Image_Type.Y_Area
          JG @Done
          Dec EAx
          Cmp EDi, ECx
          JG @Done
         { Calculate offset }
          Mul ECx
         { If Depth > ZBuffer[ Hold ] then exit }
          Mov EBx, [ ESi ].Image_Type.ZBuffer
          Mov Dx, Depth
          LEA EDi, [ EDi + EAx - 1 ]
          Cmp Dx, [ EDi * 2 + EBx ]
          JG @Done
         { ZBuffer[ Hold ] := Depth }
          Mov [ EDi * 2 + EBx ], Dx
         { Area[ Hold ] := Color }
          Mov EAx, Color
          Mov EBx, [ ESi ].Image_Type.Image_Area
          Mov [ EDi + EBx ], Al
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_3D_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
       { With Image_Type( Image^ ) do }
        Push Ds
       { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
        Cmp word ptr Row + 2, 0
        JNE @Skip
        Cmp word ptr Column + 2, 0
        JNE @Skip
        Mov Ax, word ptr Row
        LDs Si, Self
        Cmp Ax, 0
        JBE @Skip
        Mov Bx, word ptr Column
        Cmp Ax, [ Ds:Si ].Image_Type.Y_Area
        JA @Skip
        Cmp Bx, 0
        JBE @Skip
        Cmp Bx, [ Ds:Si ].Image_Type.X_Area
        JA @Skip
       { Begin}
       { Hold := ( Pred( Row ) * X_Area ) + Column }
        Dec Ax
        Mul [ Ds:Si ].Image_Type.X_Area
        Dec Bx
        Add Bx, Ax
       { If ZBuffer^[ Hold ] > Depth then }
        Mov Dx, word ptr Depth
        Mov Cx, Bx
        LEs Di, [ Ds:Si ].Image_Type.ZBuffer
        ShL Bx, 1
        Cmp Dx, [ Es:Di + Bx ].ZBuffer_Element
        JG @Skip
       { Begin }
       { ZBuffer^[ Hold ] := Depth }
        Mov [ Es:Di + Bx ].Zbuffer_Element, Dx
       { Area[ Hold ] := Color }
        Mov Ax, word ptr Color
        LDs Si, [ Ds:Si ].Image_Type.Image_Area
        Mov Bx, Cx
        Mov [ Ds:Si + Bx ].Image_Element, Al
       { End }
        @Skip:
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'Image_Type.Internal_Plot_3D_Pixel';
      Var
        ZValue_Pointer: ^ZBuffer_Element;
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { If Row <= 0 then exit }
          MovSXD RAx, Row
          MovSXD R9, Column
          Mov RSi, Self
          Test RAx, RAx
          JLE @Done
         { If Column <= 0 then exit }
          Test R9, R9
          JLE @Done
         { If Column > X_Area then exit }
          MovZX RCx, [ RSi ].Image_Type.X_Area
         { If Row > Y_Area then exit }
          Cmp Ax, [ RSi ].Image_Type.Y_Area
          JG @Done
          Cmp R9, RCx
          JG @Done
         { Calculate offset }
          Dec RAx
         { Area[ Hold ] := Color }
          Mov R8d, Color
          Mul RCx
         { If Depth > ZBuffer[ Hold ] then exit }
          Mov RBx, [ RSi ].Image_Type.ZBuffer
          Mov Dx, Depth
          LEA R9, [ R9 + RAx - 1 ]
          Cmp Dx, [ R9 * 2 + RBx ]
          JG @Done
         { ZBuffer[ Hold ] := Depth }
          Mov RAx, [ RSi ].Image_Type.Image_Area
          Mov [ R9 * 2 + RBx ], Dx
          Mov [ R9 + RAx ], R8b
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LOut
          LdR R2, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R3, [ R2, Image_Type.X_Area ]
          LdRH R4, [ R2, Image_Type.Y_Area ]
          Cmp R1, R3
          BGt .LOut
          Cmp R0, R4
          BGt .LOut
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R1, R0, R3, R1
         (* ZValue_Pointer := Addr( ZBuffer^[ Hold ] ) *)
          LdR R3, [ R2, Image_Type.ZBuffer ]
         (* If ZValue_Pointer^ > Depth then *)
          Add R5, R3, R1, LSL #1
          LdRSH R0, Depth
          LdRSH R4, [ R5 ]
          Cmp R4, R0
          BLE .LOut
         (* ZValue_Pointer^ := Depth *)
          StRH R0, [ R5 ]
         (* Image_Area^[ Hold ] := Color *)
          LdR R4, [ R2, Image_Type.Image_Area ]
          LdR R3, Color
          StRB R3, [ R4, R1 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LOut
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W3, [ X2, Image_Type.X_Area ]
          LdRH W4, [ X2, Image_Type.Y_Area ]
          Cmp W1, W3
          B.Gt .LOut
          Cmp W0, W4
          B.Gt .LOut
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X1, W0, W3, X1
         (* ZValue_Pointer := Addr( ZBuffer^[ Hold ] ) *)
          LdR X3, [ X2, Image_Type.ZBuffer ]! (* Bypass alignment problem *)
          LdR X2, __Self                      (* Refix pointer *)
         (* If ZValue_Pointer^ > Depth then *)
          Add X5, X3, X1, LSL #1
          LdRSH W0, Depth
          LdRSH W4, [ X5 ]
          Cmp W4, W0
          B.LE .LOut
         (* ZValue_Pointer^ := Depth *)
          StRH W0, [ X5 ]
         (* Image_Area^[ Hold ] := Color *)
          LdR X4, [ X2, Image_Type.Image_Area ]! (* Bypass alignment problem *)
          LdR W3, Color
          StRB W3, [ X4, X1 ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5' ];
       {$Else}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := Pred( Row );
              Hold := ( Hold * X_Area ) + Column;
              ZValue_Pointer := Addr( ZBuffer^[ Hold ] );
              If ZValue_Pointer^ > Depth
                then
                  Begin
                    ZValue_Pointer^ := Depth;
                    Image_Area^[ Hold ] := Color;
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(***********************************************************

  Procedure:  Image type - Internal put 3-dimension pixel.

    This procedure attempts to alter the pixel color at the
    given location.  If the current depth at the location is
    less than the new pixels depth, or the color is clear,
    or the location is out of the image, it does nothing.

***********************************************************)

    Procedure Image_Type.Internal_Put_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element; Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_Put_3D_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Color <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  If ZBuffer^[ Hold ] >= Depth
                    then
                      Begin
                        ZBuffer^[ Hold ] := Depth;
                        Image_Area^[ Hold ] := Color;
                      End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Asm
       { If color = 0 then exit }
        Cmp Color, 0
       { If Row <= 0 then exit }
        Mov EAx, Row
        JE !Done
        Cmp EAx, 0
       { If Column <= 0 then exit }
        Mov EBx, Column
        JLE !Done
        Cmp EBx, 0
       { If Row > Y_Area then exit }
        Mov EDi, Self
        JLE !Done
        Cmp Ax, [ EDi ].Image_Type.Y_Area
        JG !Done
       { If Column > X_Area then exit }
       {$IfNDef Ver30}
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Cx, [ EDi ].Image_Type.X_Area
        MovZX ECx, Cx
       {$EndIf}
        Dec EAx
        Cmp EBx, ECx
        JG !Done
       { Calculate offset }
        Mul ECx
        Dec EBx
        Add EBx, EAx
       { If Depth > ZBuffer[ Hold ] then exit }
        LEA ESi, [ EBx * 2 ]
        Mov Dx, Depth
        Add ESi, [ EDi ].Image_Type.ZBuffer
        Cmp Dx, [ ESi ]
        JG !Done
       { Area[ Hold ] := Color }
        Mov EAx, Color
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { ZBuffer[ Hold ] := Depth }
        Mov [ ESi ], Dx
        Mov [ EDi + EBx ], Al
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Put_3D_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
          XOr ECx, ECx
         { If Color = 0 then exit }
          Cmp Color, ECX
         { If Row <= 0 then exit }
          Mov EAx, Row
          JE @Done
          Cmp EAx, ECx
         { If Column <= 0 then exit }
          Mov EBx, Column
          JLE @Done
          Cmp EBx, ECx
         { If Row > Y_Area then exit }
          Mov EDi, Self
          JLE @Done
          Cmp Ax, [ EDi ].Image_Type.Y_Area
          JG @Done
         { If Column > X_Area then exit }
          MovZX ECx, [ EDi ].Image_Type.X_Area
         { Calculate offset }
          Dec EAx
          Cmp EBx, ECx
          JG @Done
          Mul ECx
          LEA EBx, [ EBx + EAx - 1 ]
         { If Depth > ZBuffer[ Hold ] then exit }
          LEA ESi, [ EBx * 2 ]
          Mov Dx, Depth
          Add ESi, [ EDi ].Image_Type.ZBuffer
          Cmp Dx, [ ESi ]
          JG @Done
         { Area[ Hold ] := Color }
          Mov EAx, Color
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { ZBuffer[ Hold ] := Depth }
          Mov [ ESi ], Dx
          Mov [ EDi + EBx ], Al
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Put_3D_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
       { With Image_Type( Image^ ) do }
        Push Ds
       { If Color <> Clear then }
        Mov Ax, word ptr Color
        Test Ax, Ax
        JZ @Skip
       { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
        Cmp word ptr Row + 2, 0
        JNE @Skip
        Cmp word ptr Column + 2, 0
        JNE @Skip
        Mov Ax, word ptr Row
        LDs Si, Self
        Cmp Ax, 0
        JBE @Skip
        Mov Bx, word ptr Column
        Cmp Ax, [ Ds:Si ].Image_Type.Y_Area
        JA @Skip
        Cmp Bx, 0
        JBE @Skip
        Cmp Bx, [ Ds:Si ].Image_Type.X_Area
        JA @Skip
       { Begin}
       { Hold := ( Pred( Row ) * X_Area ) + Column }
        Dec Ax
        Mul [ Ds:Si ].Image_Type.X_Area
        Dec Bx
        Add Bx, Ax
       { If ZBuffer^[ Hold ] > Depth then }
        Mov Dx, word ptr Depth
        Mov Cx, Bx
        LEs Di, [ Ds:Si ].Image_Type.ZBuffer
        ShL Bx, 1
        Cmp Dx, [ Es:Di + Bx ].Zbuffer_Element
        JG @Skip
       { Begin }
       { ZBuffer^[ Hold ] := Depth }
        Mov [ Es:Di + Bx ].Zbuffer_Element, Dx
       { Area[ Hold ] := Color }
        Mov Ax, word ptr Color
        LDs Si, [ Ds:Si ].Image_Type.Image_Area
        Mov Bx, Cx
        Mov [ Ds:Si + Bx ].Image_Element, Al
       { End }
        @Skip:
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'Image_Type.Internal_Put_3D_Pixel';
      Var
        ZValue_Pointer: ^ZBuffer_Element;
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { If Row <= 0 then exit }
          Mov EAx, Row
         { If Column <= 0 then exit }
          Mov EBx, Column
          Mov R8, Self
          Test EAx, EAx
          JLE @Done
          Test EBx, EBx
          JLE @Done
         { If Color = 0 then exit }
          Cmp Color, 0
          JE @Done
         { If Column > X_Area then exit }
          MovZX ECx, [ R8 ].Image_Type.X_Area
         { If Row > Y_Area then exit }
          MovZX EDx, [ R8 ].Image_Type.Y_Area
          Cmp EAx, EDx
          JG @Done
          Cmp EBx, ECx
          JG @Done
         { Calculate offset }
          Dec EAx
          Mul ECx
          Mov Dx, Depth
         { If Depth > ZBuffer[ Hold ] then exit }
          Mov RSi, [ R8 ].Image_Type.ZBuffer
          LEA RBx, [ EBx + EAx - 1 ]
         { Area[ Hold ] := Color }
          Mov EAx, Color
          LEA RSi, [ RSi + RBx * 2 ]
          Cmp Dx, [ RSi ]
          JG @Done
          Mov R8, [ R8 ].Image_Type.Image_Area
         { ZBuffer[ Hold ] := Depth }
          Mov [ RSi ], Dx
          Mov [ R8 + RBx ], Al
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) and ( Color <> 0 ) *)
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LOut
          LdR R2, __Self
          Cmp R1, #0
          BLE .LOut
          LdRH R3, [ R2, Image_Type.X_Area ]
          LdRH R4, [ R2, Image_Type.Y_Area ]
          Cmp R1, R3
          BGt .LOut
          LdR R5, Color
          Cmp R0, R4
          BGt .LOut
          Cmp R5, #0
          BEq .LOut
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R1, R0, R3, R1
         (* ZValue_Pointer := Addr( ZBuffer^[ Hold ] ) *)
          LdR R3, [ R2, Image_Type.ZBuffer ]
         (* If ZValue_Pointer^ > Depth then *)
          Add R6, R3, R1, LSL #1
          LdRSH R0, Depth
          LdRSH R4, [ R6 ]
          Cmp R4, R0
          BLE .LOut
         (* ZValue_Pointer^ := Depth *)
          StRH R0, [ R6 ]
         (* Image_Area^[ Hold ] := Color *)
          LdR R4, [ R2, Image_Type.Image_Area ]
          StRB R5, [ R4, R1 ]
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) and ( Color <> 0 ) *)
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LOut
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LOut
          LdRH W3, [ X2, Image_Type.X_Area ]
          LdRH W4, [ X2, Image_Type.Y_Area ]
          Cmp W1, W3
          B.Gt .LOut
          LdR W5, Color
          Cmp W0, W4
          B.Gt .LOut
          CBZ W5, .LOut
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X1, W0, W3, X1
         (* ZValue_Pointer := Addr( ZBuffer^[ Hold ] ) *)
          LdR X3, [ X2, Image_Type.ZBuffer ]! (* Bypass alignment problem *)
         (* If ZValue_Pointer^ > Depth then *)
          Add X6, X3, X1, LSL #1
          LdRSH W0, Depth
          LdRSH W4, [ X6 ]
          Cmp W4, W0
          B.LE .LOut
          LdR X2, __Self (* Reload register *)
         (* ZValue_Pointer^ := Depth *)
          StRH W0, [ X6 ]
         (* Image_Area^[ Hold ] := Color *)
          LdR X4, [ X2, Image_Type.Image_Area ]! (* bypass alignment problem *)
          StRB W5, [ X4, X1 ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6' ];
       {$Else}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) and ( Color <> 0 )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              ZValue_Pointer := Addr( ZBuffer^[ Hold ] );
              If ZValue_Pointer^ > Depth
                then
                  Begin
                    ZValue_Pointer^ := Depth;
                    Image_Area^[ Hold ] := Color;
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal clear z-buffer.

    This procedure clears the entire z-buffer.

*************************************************)

    Procedure Image_Type.Internal_Clear_ZBuffer;
      Const
        Title = 'Image_Type.Internal_Clear_ZBuffer';
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        For Indexer := 1 to Succ( Y_Area * X_Area ) do
          ZBuffer^[ Indexer ] := 32767;
       {$Else}
        Indexer := ( Y_Area * X_Area );
        FillWord2( ZBuffer^, Indexer, 32767 );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward down.

    This procedure attempts to draw a line in the
    forward downward direction across the image
    from one of the specified points to the other.

*************************************************)

    Procedure Image_Type.Line_Forward_Down( X, Y, A, B, Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Line_Forward_Down';
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( X );
                  If X > X_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        Inc( Y );
                        If Y > Y_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
            End
          else
            Begin
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( Y );
                  If Y > Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        Inc( X );
                        If X > X_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Var
        T,
        X_Limit,
        Y_Limit: LongInt;
      Asm
        ClD
       { Assign needed values to local variables }
        Mov EDi, Self
       {$IfNDef Ver30}
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Ax, [ EDi ].Image_Type.Y_Area
        Mov Bx, [ EDi ].Image_Type.X_Area
        MovZX EAx, Ax
        MovZX EBx, Bx
       {$EndIf}
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul EBx
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Start the loop }
        !Big_Loop1:
       { Skip if pixel location out of bounds }
        Mov EAx, X
        Cmp EAx, 0
        JLE !Skip1
        Cmp EAx, X_Limit
        JG !Out
        Mov EAx, Y
        Cmp EAx, 0
        JLE !Skip1
        Cmp EAx, Y_Limit
        JG !Out
       { Draw the pixel }
        Mov EAx, Color
        Mov [ EDi ], Al
        !Skip1:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Adjust D }
        Add EDx, T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Start the loop }
        !Big_Loop2:
       { Skip if the pixel is out of bounds }
        Mov EAx, X
        Cmp EAx, 0
        JLE !Skip3
        Cmp EAx, X_Limit
        JG !Out
        Mov EAx, Y
        Cmp EAx, 0
        JLE !Skip3
        Cmp EAx, Y_Limit
        JG !Out
       { Draw the pixel }
        Mov EAx, Color
        Mov [ EDi ], Al
        !Skip3:
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { Adjust D }
        Add EDx, T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        T,
        X_Limit,
        Y_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Down starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
         { Assign needed values to local variables }
          Mov ESi, Self
          MovZX EAx, [ ESi ].Image_Type.Y_Area
          MovZX EBx, [ ESi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ ESi ].Image_Type.Image_Area
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul EBx
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov EDx, B
          SAR EAx, 1
          Mov T, EBx
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Start the loop }
          @Big_Loop1:
         { Skip if pixel location out of bounds }
          Mov EAx, X
          Test EAx, EAx
          JLE @Skip1
          Cmp EAx, X_Limit
          JG @Out
          Mov EAx, Y
          Test EAx, EAx
          JLE @Skip1
          Cmp EAx, Y_Limit
          JG @Out
         { Draw the pixel }
          Mov EAx, Color
          Mov [ EDi ], Al
          @Skip1:
         { Adjust X }
          Inc X
          Inc EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Adjust D }
          Add EDx, T
         { Repeat the loop }
          Loop @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov EDx, A
          SAR EBx, 1
          Mov T, EAx
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Start the loop }
          @Big_Loop2:
         { Skip if the pixel is out of bounds }
          Mov EAx, X
          Test EAx, EAx
          JLE @Skip3
          Cmp EAx, X_Limit
          JG @Out
          Mov EAx, Y
          Test EAx, EAx
          JLE @Skip3
          Cmp EAx, Y_Limit
          JG @Out
         { Draw the pixel }
          Mov EAx, Color
          Mov [ EDi ], Al
          @Skip3:
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { Adjust X }
          Inc X
          Inc EDi
         { Adjust D }
          Add EDx, T
         { Repeat the loop }
          Loop @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Down finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Down starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              Asm
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @My_Loop:
                Mov Ax, word ptr I + 2
                Cmp Ax, word ptr A + 2
                JG @All_Done
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr I
                Cmp Ax, word ptr A
                JA @All_Done
                @Skip_Rest_Of_Test:
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip
                Cmp word ptr Y + 2, 0
                JNE @Skip
                Mov Ax, word ptr X
                Cmp Ax, 0
                JBE @Skip
                Cmp Ax, X_Amount
                JA @Skip
                Mov Bx, word ptr Y
                Cmp Bx, 0
                JBE @Skip
                Cmp Bx, Y_Amount
                JA @Skip
               { My_Area^[ My_Offset ] := Color }
                Mov Bx, word ptr My_Offset
                Mov Ax, word ptr Color
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip:
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { If X > X_Amount then Exit }
                JG @All_Done
                JL @Skip_Test1
                Mov Ax, word ptr X
                Cmp Ax, X_Amount
                JA @All_Done
                @Skip_Test1:
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Skip2
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Skip2:
                { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y + 2, 0
               { If Y > Y_Amount then Exit }
                JG @All_Done
                JL @Skip_Test2
                Mov Ax, word ptr Y
                Cmp Ax, Y_Amount
                JA @All_Done
                @Skip_Test2:
               { Inc( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @My_Loop
                @All_Done:
              End;
            End
          else
            Begin
              Prepare_For_Line( T, D, B, A );
              Asm
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @My_Loop:
                Mov Ax, word ptr I + 2
                Cmp Ax, word ptr B + 2
                JG @All_Done
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr I
                Cmp Ax, word ptr B
                JA @All_Done
                @Skip_Rest_Of_Test:
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip
                Cmp word ptr Y + 2, 0
                JNE @Skip
                Mov Ax, word ptr X
                Cmp Ax, 0
                JBE @Skip
                Cmp Ax, X_Amount
                JA @Skip
                Mov Bx, word ptr Y
                Cmp Bx, 0
                JBE @Skip
                Cmp Bx, Y_Amount
                JA @Skip
               { My_Area^[ My_Offset ] := Color }
                Mov Bx, word ptr My_Offset
                Mov Ax, word ptr Color
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip:
               { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y + 2, 0
               { If Y > Y_Amount then Exit }
                JG @All_Done
                JL @Skip_Test1
                Mov Ax, word ptr Y
                Cmp Ax, Y_Amount
                JA @All_Done
                @Skip_Test1:
               { Inc( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Skip2
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Skip2:
                { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
                JG @All_Done
                JL @Skip_Test2
                Mov Ax, word ptr X
                Cmp Ax, X_Amount
                JA @All_Done
                @Skip_Test2:
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @My_Loop
                @All_Done:
              End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Down finished' );
       {$EndIf}
      End;
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Down';
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
         { Assign needed values to local variables }
          Mov RDi, Self
          XOr R8, R8
          MovZX R15, [ RDi ].Image_Type.Y_Area
          MovZX R14, [ RDi ].Image_Type.X_Area
          MovSXD R13, Y
          MovSXD R12, X
          MovSXD R11, A
          MovSXD R10, B
          Mov RAx, R13
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Precalculate the source offset }
          Dec RAx
          IMul R14
          Add RAx, R12
          LEA RDi, [ RDi + RAx - 1 ]
         { Compare A and B }
          Mov RAx, R11
          Mov RBx, R10
          Cmp RAx, RBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov RDx, R10
          SAR RAx, 1
          Mov R9, RBx
          Sub RDx, RAx
         { Get ready for the loop }
          Mov RCx, R11
          Inc RCx
          JLE @Out
         { Start the loop }
          @Big_Loop1:
         { Skip if pixel location out of bounds }
          Cmp R12, R8
          JLE @Skip1
          Cmp R12, R14
          JG @Out
          Cmp R13, R8
          JLE @Skip1
          Cmp R13, R15
          JG @Out
         { Draw the pixel }
          Mov EAx, Color
          Mov [ RDi ], Al
          @Skip1:
         { Adjust X }
          Inc R12
          Inc RDi
         { If D < 0 then do add }
          Cmp RDx, R8
          JGE @Over1
          Add RDx, R10
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { Adjust Y }
          Inc R13
          Add RDi, R14
         { Adjust D }
          Add RDx, R9
         { Repeat the loop }
          Loop @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          Mov RDx, R11
          SAR RBx, 1
          Mov R9, RAx
          Sub RDx, RBx
         { Set up things for the loop }
          Mov RCx, R10
          Inc RCx
          JLE @Out
         { Start the loop }
          @Big_Loop2:
         { Skip if the pixel is out of bounds }
          Cmp R12, R8
          JLE @Skip3
          Cmp R12, R14
          JG @Out
          Cmp R13, R8
          JLE @Skip3
          Cmp R13, R15
          JG @Out
         { Draw the pixel }
          Mov EAx, Color
          Mov [ RDi ], Al
          @Skip3:
         { Adjust Y }
          Inc R13
          Add RDi, R14
         { Skip if D is positive }
          Cmp RDx, R8
          JGE @Over2
         { Adjust D and repeat loop }
          Add RDx, R11
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { Adjust X }
          Inc R12
          Inc RDi
         { Adjust D }
          Add RDx, R9
         { Repeat the loop }
          Loop @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( X );
                  If X > X_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        Inc( Y );
                        If Y > Y_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
            End
          else
            Begin
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( Y );
                  If Y > Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        Inc( X );
                        If X > X_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
               End;
            End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward up.

    This procedure attempts to draw a line in the
    forward upward direction across the image from
    one of the specified points to the other.

*************************************************)

    Procedure Image_Type.Line_Forward_Up( X, Y, A, B, Color: LongInt );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Line_Forward_Up';
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( X );
                  If X > X_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        Dec( Y );
                        If Y < 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Dec( My_Offset, X_Amount );
                        D := D + T
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Dec( Y );
                  If Y < 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        Inc( X );
                        If X > X_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset );
                        D := D + T
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
     {$IfNDef Ver30}
      Assembler;
     {$EndIf}
      Var
        T,
        X_Limit,
        Y_Limit: LongInt;
      Asm
        ClD
       { Assign needed values to local variables }
        Mov EDi, Self
       {$IfNDef Ver30}
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
       {$Else}
        Mov Ax, [ EDi ].Image_Type.Y_Area
        Mov Bx, [ EDi ].Image_Type.X_Area
        MovZX EAx, Ax
        MovZX EBx, Bx
       {$EndIf}
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul EBx
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Start the loop }
        !Big_Loop1:
       { Skip if pixel location out of bounds }
        Mov EAx, X
        Cmp EAx, 0
        JLE !Skip1
        Cmp EAx, X_Limit
        JG !Out
        Mov EAx, Y
        Cmp EAx, 0
        JLE !Out
        Cmp EAx, Y_Limit
        JG !Skip1
       { Draw the pixel }
        Mov EAx, Color
        Mov [ EDi ], Al
        !Skip1:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Adjust D }
        Add EDx, T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Start the loop }
        !Big_Loop2:
       { Skip if the pixel is out of bounds }
        Mov EAx, X
        Cmp EAx, 0
        JLE !Skip3
        Cmp EAx, X_Limit
        JG !Out
        Mov EAx, Y
        Cmp EAx, 0
        JLE !Out
        Cmp EAx, Y_Limit
        JG !Skip3
       { Draw the pixel }
        Mov EAx, Color
        Mov [ EDi ], Al
        !Skip3:
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { Adjust D }
        Add EDx, T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        T,
        X_Limit,
        Y_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Up starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
         { Assign needed values to local variables }
          Mov ESi, Self
          MovZX EAx, [ ESi ].Image_Type.Y_Area
          MovZX EBx, [ ESi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ ESi ].Image_Type.Image_Area
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul EBx
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov EDx, B
          SAR EAx, 1
          Mov T, EBx
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Start the loop }
          @Big_Loop1:
         { Skip if pixel location out of bounds }
          Mov EAx, X
          Test EAx, EAx
          JLE @Skip1
          Cmp EAx, X_Limit
          JG @Out
          Mov EAx, Y
          Test EAx, EAx
          JLE @Out
          Cmp EAx, Y_Limit
          JG @Skip1
         { Draw the pixel }
          Mov EAx, Color
          Mov [ EDi ], Al
          @Skip1:
         { Adjust X }
          Inc X
          Inc EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Adjust D }
          Add EDx, T
         { Repeat the loop }
          Loop @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov EDx, A
          SAR EBx, 1
          Mov T, EAx
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Start the loop }
          @Big_Loop2:
         { Skip if the pixel is out of bounds }
          Mov EAx, X
          Test EAx, EAx
          JLE @Skip3
          Cmp EAx, X_Limit
          JG @Out
          Mov EAx, Y
          Test EAx, EAx
          JLE @Out
          Cmp EAx, Y_Limit
          JG @Skip3
         { Draw the pixel }
          Mov EAx, Color
          Mov [ EDi ], Al
          @Skip3:
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { Adjust X }
          Inc X
          Inc EDi
         { Adjust D }
          Add EDx, T
         { Repeat the loop }
          Loop @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Up finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Const
        Title = 'Image_Type.Line_Forward_Up';
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, A, B );
              Asm
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @My_Loop:
                Mov Ax, word ptr I + 2
                Cmp Ax, word ptr A + 2
                JG @All_Done
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr I
                Cmp Ax, word ptr A
                JA @All_Done
                @Skip_Rest_Of_Test:
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip
                Cmp word ptr Y + 2, 0
                JNE @Skip
                Mov Ax, word ptr X
                Cmp Ax, 0
                JBE @Skip
                Cmp Ax, X_Amount
                JA @Skip
                Mov Bx, word ptr Y
                Cmp Bx, 0
                JBE @Skip
                Cmp Bx, Y_Amount
                JA @Skip
               { My_Area^[ My_Offset ] := Color }
                Mov Bx, word ptr My_Offset
                Mov Ax, word ptr Color
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip:
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { If X > X_Amount then Exit }
                JG @All_Done
                JL @Skip_Test1
                Mov Ax, word ptr X
                Cmp Ax, X_Amount
                JA @All_Done
                @Skip_Test1:
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Skip2
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Skip2:
                { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y + 2, 0
               { If Y < 0 then Exit }
                JL @All_Done
                JG @Skip_Test2
                Cmp word ptr Y, 0
                JB @All_Done
                @Skip_Test2:
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @My_Loop
                @All_Done:
              End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, B, A );
              Asm
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @My_Loop:
                Mov Ax, word ptr I + 2
                Cmp Ax, word ptr B + 2
                JG @All_Done
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr I
                Cmp Ax, word ptr B
                JA @All_Done
                @Skip_Rest_Of_Test:
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip
                Cmp word ptr Y + 2, 0
                JNE @Skip
                Mov Ax, word ptr X
                Cmp Ax, 0
                JBE @Skip
                Cmp Ax, X_Amount
                JA @Skip
                Mov Bx, word ptr Y
                Cmp Bx, 0
                JBE @Skip
                Cmp Bx, Y_Amount
                JA @Skip
               { My_Area^[ My_Offset ] := Color }
                Mov Bx, word ptr My_Offset
                Mov Ax, word ptr Color
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip:
               { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y + 2, 0
               { If Y < 0 then Exit }
                JL @All_Done
                JG @Skip_Test1
                Cmp word ptr Y, 0
                JB @All_Done
                @Skip_Test1:
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Skip2
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Skip2:
                { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { If X > X_Amount then Exit }
                JG @All_Done
                JL @Skip_Test2
                Mov Ax, word ptr X
                Cmp Ax, X_Amount
                JA @All_Done
                @Skip_Test2:
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @My_Loop
                @All_Done:
              End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Up';
      Var
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
         { Assign needed values to local variables }
          Mov RDi, Self
          XOr R8, R8
          MovZX R15, [ RDi ].Image_Type.Y_Area
          MovZX R14, [ RDi ].Image_Type.X_Area
          MovSXD R13, Y
          MovSXD R12, X
          MovSXD R11, A
          MovSXD R10, B
          Mov RAx, R13
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Precalculate the source offset }
          Dec RAx
          IMul R14
          Add RAx, R12
          LEA RDi, [ RDi + RAx - 1 ]
         { Compare A and B }
          Mov RAx, R11
          Mov RBx, R10
          Cmp RAx, RBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov RDx, R10
          SAR RAx, 1
          Mov R9, RBx
          Sub RDx, RAx
         { Get ready for the loop }
          Mov RCx, R11
          Inc RCx
          JLE @Out
         { Start the loop }
          @Big_Loop1:
         { Skip if pixel location out of bounds }
          Cmp R12, R8
          JLE @Skip1
          Cmp R12, R14
          JG @Out
          Cmp R13, R8
          JLE @Out
          Cmp R13, R15
          JG @Skip1
         { Draw the pixel }
          Mov EAx, Color
          Mov [ RDi ], Al
          @Skip1:
         { Adjust X }
          Inc R12
          Inc RDi
         { If D < 0 then do add }
          Cmp RDx, R8
          JGE @Over1
          Add RDx, R10
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { Adjust Y }
          Dec R13
          Sub RDi, R14
         { Adjust D }
          Add RDx, R9
         { Repeat the loop }
          Loop @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          Mov RDx, R11
          SAR RBx, 1
          Mov R9, RAx
          Sub RDx, RBx
         { Set up things for the loop }
          Mov RCx, R10
          Inc RCx
          JLE @Out
         { Start the loop }
          @Big_Loop2:
         { Skip if the pixel is out of bounds }
          Cmp R12, R8
          JLE @Skip3
          Cmp R12, R14
          JG @Out
          Cmp R13, R8
          JLE @Out
          Cmp R13, R15
          JG @Skip3
         { Draw the pixel }
          Mov EAx, Color
          Mov [ RDi ], Al
          @Skip3:
         { Adjust Y }
          Dec R13
          Sub RDi, R14
         { Skip if D is positive }
          Cmp RDx, R8
          JGE @Over2
         { Adjust D and repeat loop }
          Add RDx, R11
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { Adjust X }
          Inc R12
          Inc RDi
         { Adjust D }
          Add RDx, R9
         { Repeat the loop }
          Loop @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14', 'R15' ];
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Inc( X );
                  If X > X_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        Dec( Y );
                        If Y < 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Dec( My_Offset, X_Amount );
                        D := D + T
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      My_Area^[ My_Offset ] := Color;
                  Dec( Y );
                  If Y < 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Y range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        Inc( X );
                        If X > X_Amount
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, X range check error' );
                             {$EndIf}
                              Exit;
                            End;
                        Inc( My_Offset );
                        D := D + T
                      End;
               End;
            End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal draw line.

    This procedure draws a line across the image
    of the specified color from one of the defined
    points to the other.

*************************************************)

    Procedure Image_Type.Internal_Draw_Line( X1, Y1, X2, Y2, Color: LongInt );
      Const
        Title = 'Image_Type.Internal_Draw_Line';
      Var
        A,
        B: Integer_Type;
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
                Line_Forward_Down( X1, Y1, A, B, Color )
              else
                Line_Forward_Up( X1, Y1, A, -B, Color )
          else
            If B > 0
              then
                Line_Forward_Up( X2, Y2, -A, B, Color )
              else
                Line_Forward_Down( X2, Y2, -A, -B, Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-dimensional line.

    This procedure draws a line across the 3-dimensional
    image from one specified point to the other, while
    taking into account the z-buffer values.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Line( X1, Y1, Z1, X2, Y2, Z2, Color: LongInt );
      Const
        Title = 'Image_Type.Internal_Draw_3D_Line';
      Var
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        ZValue_Pointer: ^ZBuffer_Element;
        My_X,
        My_Y,
        My_Z,
        Delta_X,
        Delta_Y,
        Delta_Z: Double;
        Max,
        Hold,
        Indexer,
        Integer_X,
        Integer_Y,
        Integer_Z,
        Hold_X_Area,
        Hold_Y_Area: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Z1 <= 0 ) or ( Z2 <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Z out of range' );
             {$EndIf}
              Exit;
            End;
        Max := Abs( X2 - X1 );
        If Abs( Y2 - Y1 ) > Max
          then
            Max := Abs( Y2 - Y1 );
       {$IfNDef Optimize}
        If Max <> 0
          then
            Begin
             { Set up my internal starting point }
              My_X := X1;
              My_Y := Y1;
              My_Z := 1.0 / Z1;
             { Set up my internal deltas }
              Delta_X := ( X2 - X1 ) / Max;
              Delta_Y := ( Y2 - Y1 ) / Max;
              Delta_Z := ( ( 1.0 / Z2 ) - My_Z ) / Max;
             { do the loop }
              Hold_X_Area := X_Area;
              Hold_Y_Area := Y_Area;
              Area_Pointer := Image_Area;
              ZBuffer_Pointer := ZBuffer;
              For Indexer := 0 to Max do
                Begin
                  Integer_X := Trunc( My_X );
                  Integer_Y := Trunc( My_Y );
                  If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area )
                    then
                      Begin
                        Integer_Z := Trunc( 1.0 / My_Z );
                        Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                        If ZBuffer_Pointer^[ Hold ] >= Integer_Z
                          then
                            Begin
                              ZBuffer_Pointer^[ Hold ] := Integer_Z;
                              Area_Pointer^[ Hold ] := Color;
                            End;
                      End;
                  My_X := My_X + Delta_X;
                  My_Y := My_Y + Delta_Y;
                  My_Z := My_Z + Delta_Z
                End;
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { If Max <> 0 then }
          Cmp Max, 0
          FInit
          JE !Done
         { My_X := X1 }
         { Integer_X := X1 }
         { Delta_X := ( X2 - X1 ) / Max }
          FILd X2
          FILd X1
          FSt My_X
          FISt Integer_X
          FSub
          FIDiv Max
          FStP Delta_X
         { My_Y := Y1 }
         { Integer_Y := Y1 }
         { Delta_Y := ( Y2 - Y1 ) / Max }
          FILd Y2
          FILd Y1
          FSt My_Y
          FISt Integer_Y
          FSub
          FIDiv Max
          FStP Delta_Y
         { My_Z := 1 / Z1 }
         { Delta_Z := ( ( 1 / Z2 ) - My_Z ) / Max }
          FLd1
          FIDiv Z2
          FLd1
          FIDiv Z1
          FSt My_Z
          FSub
          FIDiv Max
         { Hold_X_Area := Image_Type( Image^ ).X_Area }
          Mov ESi, Self
          FStP Delta_Z
          MovZX EAx, word ptr [ ESi ].Image_Type.X_Area
         { Hold_Y_Area := Image_Type( Image^ ).Y_Area }
          MovZX EBx, word ptr [ ESi ].Image_Type.Y_Area
          Mov Hold_X_Area, EAx
         { ZBuffer_Pointer := Image_Type( Image^ ).ZBuffer }
          Mov EAx, [ ESi ].Image_Type.ZBuffer
          Mov Hold_Y_Area, EBx
         { Area_Pointer := Addr( Image_Type( Image^ ).Area ) }
          Mov EBx, [ ESi ].Image_Type.Image_Area
          Mov ZBuffer_Pointer, EAx
         { For Indexer := 0 to Max do }
          Mov ECx, Max
          Cmp ECx, 0
          Mov Area_Pointer, EBx
          JLE !Done
          !BigLoop:
         { If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area ) then }
          FWait
          Mov EAx, Integer_Y
          Cmp EAx, 0
          JLE !OverIt
          Cmp EAx, Hold_Y_Area
          JG !OverIt
          Mov ESi, Integer_X
          Cmp ESi, 0
          JLE !OverIt
          Cmp ESi, Hold_X_Area
          JG !OverIt
         { Integer_Z := Trunc( 1 / My_Z ) }
          FLd1
         { Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X }
          Dec EAx
          FLd My_Z
          FDiv
          Dec ESi
          FIStP Integer_Z
          Mul dword ptr Hold_X_Area
          Add ESi, EAx
         { If ZBuffer_Pointer^[ Hold ] >= Integer_Z then }
          FWait
          Mov EDx, Integer_Z
          Mov EBx, ZBuffer_Pointer
          Cmp [ ESi * 2 + EBx ], Dx
          JL !OverIt
         { ZBuffer_Pointer^[ Hold ] := Integer_Z }
          Mov [ ESi * 2 + EBx ], Dx
         { Area_Pointer^[ Hold ] := Color }
          Mov EBx, Area_Pointer
          Mov EAx, Color
          Mov [ ESi + EBx ], Al
          !OverIt:
         { My_X := My_X + Delta_X }
          FLd My_X
          FLd Delta_X
          FAdd
         { Integer_X := Trunc( My_X ) }
          FISt Integer_X
          FStP My_X
         { My_Y := My_Y + Delta_Y }
          FLd My_Y
          FLd Delta_Y
          FAdd
         { Integer_Y := Trunc( My_Y ) }
          FISt Integer_Y
          FStP My_Y
         { My_Z := My_Z + Delta_Z }
          FLd My_Z
          FLd Delta_Z
          FAdd
          Dec ECx
          FStP My_Z
          JG !BigLoop
          !Done:
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push EDx
          Push ESi
         { If Max <> 0 then }
          Cmp Max, 0
          FInit
          JE @Done
         { My_X := X1 }
         { Integer_X := X1 }
         { Delta_X := ( X2 - X1 ) / Max }
          FILd X2
          FILd X1
          FSt My_X
          FISt Integer_X
          FSub
          FIDiv Max
          FStP Delta_X
         { My_Y := Y1 }
         { Integer_Y := Y1 }
         { Delta_Y := ( Y2 - Y1 ) / Max }
          FILd Y2
          FILd Y1
          FSt My_Y
          FISt Integer_Y
          FSub
          FIDiv Max
          FStP Delta_Y
         { My_Z := 1 / Z1 }
         { Delta_Z := ( ( 1 / Z2 ) - My_Z ) / Max }
          FLd1
          FIDiv Z2
          FLd1
          FIDiv Z1
          FSt My_Z
          FSub
          FIDiv Max
         { Hold_X_Area := Image_Type( Image^ ).X_Area }
          Mov ESi, Self
          FStP Delta_Z
          MovZX EAx, word ptr [ ESi ].Image_Type.X_Area
         { Hold_Y_Area := Image_Type( Image^ ).Y_Area }
          MovZX EBx, word ptr [ ESi ].Image_Type.Y_Area
          Mov Hold_X_Area, EAx
         { ZBuffer_Pointer := Image_Type( Image^ ).ZBuffer }
          Mov EAx, [ ESi ].Image_Type.ZBuffer
          Mov Hold_Y_Area, EBx
         { Area_Pointer := Addr( Image_Type( Image^ ).Area ) }
          Mov EBx, [ ESi ].Image_Type.Image_Area
          Mov ZBuffer_Pointer, EAx
         { For Indexer := 0 to Max do }
          Mov ECx, Max
          Test ECx, ECx
          Mov Area_Pointer, EBx
          JLE @Done
          @BigLoop:
         { If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area ) then }
          FWait
          Mov EAx, Integer_Y
          Test EAx, EAx
          JLE @OverIt
          Cmp EAx, Hold_Y_Area
          JG @OverIt
          Mov ESi, Integer_X
          Test ESi, ESi
          JLE @OverIt
          Cmp ESi, Hold_X_Area
          JG @OverIt
         { Integer_Z := Trunc( 1 / My_Z ) }
          FLd1
         { Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X }
          Dec EAx
          FDiv My_Z
          FIStP Integer_Z
          Mul dword ptr Hold_X_Area
          LEA ESi, [ ESi + EAx - 1 ]
         { If ZBuffer_Pointer^[ Hold ] >= Integer_Z then }
          FWait
          Mov EDx, Integer_Z
          Mov EBx, ZBuffer_Pointer
          Cmp [ ESi * 2 + EBx ], Dx
          JL @OverIt
         { ZBuffer_Pointer^[ Hold ] := Integer_Z }
          Mov [ ESi * 2 + EBx ], Dx
         { Area_Pointer^[ Hold ] := Color }
          Mov EBx, Area_Pointer
          Mov EAx, Color
          Mov [ ESi + EBx ], Al
          @OverIt:
         { My_X := My_X + Delta_X }
          FLd My_X
          FAdd Delta_X
         { Integer_X := Trunc( My_X ) }
          FISt Integer_X
          FStP My_X
         { My_Y := My_Y + Delta_Y }
          FLd My_Y
          FAdd Delta_Y
         { Integer_Y := Trunc( My_Y ) }
          FISt Integer_Y
          FStP My_Y
         { My_Z := My_Z + Delta_Z }
          FLd My_Z
          FAdd Delta_Z
          Dec ECx
          FStP My_Z
          JG @BigLoop
          @Done:
          Pop ESi
          Pop EDx
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
         { If Max <> 0 then }
          Cmp word ptr Max + 2, 0
          FInit
          JNE @DoIt
          Cmp word ptr Max, 0
          JE @Quit
          @DoIt:
         { My_X := X1 }
         { Integer_X := X1 }
         { Delta_X := ( X2 - X1 ) / Max }
          FILd X2
          FILd X1
          FSt My_X
          FISt Integer_X
          FSub
          FIDiv Max
          FStP Delta_X
         { My_Y := Y1 }
         { Integer_Y := Y1 }
         { Delta_Y := ( Y2 - Y1 ) / Max }
          FILd Y2
          FILd Y1
          FSt My_Y
          FISt Integer_Y
          FSub
          FIDiv Max
          FStP Delta_Y
         { My_Z := 1 / Z1 }
         { Delta_Z := ( ( 1 / Z2 ) - My_Z ) / Max }
          FLd1
          FIDiv Z2
          FLd1
          FIDiv Z1
          Push Ds
          FSt My_Z
          FSub
          FIDiv Max
          LDs Si, Self
          FStP Delta_Z
         { Hold_X_Area := X_Area }
          Mov Ax, [ Ds:Si ].Image_Type.X_Area
          Mov word ptr Hold_X_Area + 2, 0
          Mov word ptr Hold_X_Area, Ax
         { Hold_Y_Area := Y_Area }
          Mov Bx, [ Ds:Si ].Image_Type.Y_Area
          Mov word ptr Hold_Y_Area + 2, 0
          Mov word ptr Hold_Y_Area, Bx
         { Area_Pointer := Image_Area }
          LEs Di, [ Ds:Si ].Image_Type.Image_Area
         { ZBuffer_Pointer := ZBuffer }
          LDs Si, [ Ds:Si ].Image_Type.Zbuffer
         { For Indexer := 0 to Pred( Max ) do }
          Sub word ptr Max, 1
          SbB word ptr Max + 2, 0
          JL @Done
          @BigLoop:
         { If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area ) }
          Cmp word ptr Integer_Y + 2, 0
          JNE @OverIt
          Cmp word ptr Integer_X + 2, 0
          JNE @OverIt
          Mov Ax, word ptr Integer_Y
          Cmp Ax, 0
          JBE @OverIt
          Cmp Ax, word ptr Hold_Y_Area
          JA @OverIt
          Mov Bx, word ptr Integer_X
          Cmp Bx, 0
          JBE @OverIt
          Cmp Bx, word ptr Hold_X_Area
          JA @OverIt
         { Integer_Z := Trunc( 1 / My_Z ) }
          FLd1
         { Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X }
          Dec Ax
          FDiv My_Z
          Mul word ptr Hold_X_Area
          Dec Bx
          FIStP Integer_Z
          Add Ax, Bx
          Mov Bx, Ax
         { If ZBuffer_Pointer^[ Hold ] >= Integer_Z }
          FWait
          Mov Dx, word ptr Integer_Z
          SAL Bx, 1
          Cmp [ Ds:Si + Bx ].Zbuffer_Element, Dx
         { then }
          JL @OverIt
         { ZBuffer_Pointer^[ Hold ] := Integer_Z }
          Mov [ Ds:Si + Bx ].Zbuffer_Element, Dx
         { Area_Pointer^[ Hold ] := Color }
          Mov Dl, byte ptr Color
          Mov Bx, Ax
          Mov [ Es:Di + Bx ].Image_Element, Dl
          @OverIt:
         { My_X := My_X + Delta_X }
          FLd My_X
          FAdd Delta_X
         { Integer_X := Trunc( My_X ) }
          FISt Integer_X
          FStP My_X
         { My_Y := My_Y + Delta_Y }
          FLd My_Y
          FAdd Delta_Y
         { Integer_Y := Trunc( My_Y ) }
          FISt Integer_Y
          FStP My_Y
         { My_Z := My_Z + Delta_Z }
          FLd My_Z
          Sub word ptr Max, 1
          FAdd Delta_Z
          SbB word ptr Max + 2, 0
          FStP My_Z
          JL @Done
          Cmp word ptr Max, 0
          JA @BigLoop
          @Done:
          Pop Ds
          @Quit:
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov EAx, 1
         { If Max <> 0 then }
          Mov EBx, Max
          CvtSI2SD Xmm7, EAx
          Test EBx, EBx
          JZ @Done
         { Integer_X := X1 }
          Mov EAx, X1
          CvtSI2SD Xmm0, EBx
          Mov Integer_X, EAx
         { My_X := X1 }
          CvtSI2SD Xmm1, EAx
         { Delta_X := ( X2 - X1 ) / Max }
          CvtSI2SD Xmm2, X2
          MovSD My_X, Xmm1
          SubSD Xmm2, Xmm1
          DivSD Xmm2, Xmm0
          MovSD Delta_X, Xmm2
         { Integer_Y := Y1 }
          Mov EAx, Y1
          Mov Integer_Y, EAx
         { My_Y := Y1 }
          CvtSI2SD Xmm1, EAx
         { Delta_Y := ( Y2 - Y1 ) / Max }
          CvtSI2SD Xmm2, Y2
          MovSD My_Y, Xmm1
          SubSD Xmm2, Xmm1
          DivSD Xmm2, Xmm0
          MovSD Delta_Y, Xmm2
         { My_Z := 1 / Z1 }
          MovSD Xmm1, Xmm7
          CvtSI2SD Xmm2, Z1
          DivSD Xmm1, Xmm2
          MovSD My_Z, Xmm1
         { Delta_Z := ( ( 1 / Z2 ) - My_Z ) / Max }
          MovSD Xmm3, Xmm7
          CvtSI2SD Xmm2, Z2
          DivSD Xmm3, Xmm2
          SubSD Xmm3, Xmm1
          DivSD Xmm3, Xmm0
          MovSD Delta_Z, Xmm3
         { Hold_X_Area := Image_Type( Image^ ).X_Area }
         { Hold_Y_Area := Image_Type( Image^ ).Y_Area }
          Mov RSi, Self
          XOr R8, R8
          MovZX R9, [ RSi ].Image_Type.X_Area
          MovZX R10, [ RSi ].Image_Type.Y_Area
         { ZBuffer_Pointer := Image_Type( Image^ ).ZBuffer }
          Mov R11, [ RSi ].Image_Type.ZBuffer
         { Area_Pointer := Addr( Image_Type( Image^ ).Area ) }
          Mov R12, [ RSi ].Image_Type.Image_Area
         { For Indexer := 0 to Max do }
          MovSXD RCx, Max
          Cmp RCx, R8
          JLE @Done
          Mov R13d, Color
          @BigLoop:
         { If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area ) then }
          MovSXD RAx, Integer_Y
          Cmp RAx, R8
          JLE @OverIt
          Cmp RAx, R10
          JG @OverIt
          MovSXD RSi, Integer_X
          Cmp RSi, R8
          JLE @OverIt
          Cmp RSi, R9
          JG @OverIt
         { Integer_Z := Trunc( 1 / My_Z ) }
          MovSD Xmm1, Xmm7
         { Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X }
          Dec RAx
          DivSD Xmm1, My_Z
          Mul R9
          CvtSD2SI EBx, Xmm1
          LEA RSi, [ RSi + RAx - 1 ]
         { If ZBuffer_Pointer^[ Hold ] >= Integer_Z then }
          Cmp [ RSi * 2 + R11 ], Bx
          JL @OverIt
         { ZBuffer_Pointer^[ Hold ] := Integer_Z }
          Mov [ RSi * 2 + R11 ], Bx
         { Area_Pointer^[ Hold ] := Color }
          Mov [ RSi + R12 ], R13B
          @OverIt:
         { My_X := My_X + Delta_X }
          MovSD Xmm0, My_X
         { My_Y := My_Y + Delta_Y }
          MovSD Xmm1, My_Y
         { My_Z := My_Z + Delta_Z }
          MovSD Xmm2, My_Z
          AddSD Xmm0, Delta_X
          AddSD Xmm1, Delta_Y
          AddSD Xmm2, Delta_Z
          MovSD My_X, Xmm0
          MovSD My_Y, Xmm1
          MovSD My_Z, Xmm2
         { Integer_X := Trunc( My_X ) }
          CvtSD2SI EAx, Xmm0
         { Integer_Y := Trunc( My_Y ) }
          CvtSD2SI EBx, Xmm1
          Mov Integer_X, EAx
          Mov Integer_Y, EBx
          Dec RCx
          JG @BigLoop
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9', 'R10', 'R11',
              'R12', 'R13', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm7' ];
       {$Else}
        If Max <> 0
          then
            Begin
             { Set up my internal starting point }
              My_X := X1;
              Integer_X := X1;
              My_Y := Y1;
              Integer_Y := Y1;
              My_Z := 1.0 / Z1;
             { Set up my internal deltas }
              Delta_X := ( X2 - X1 ) / Max;
              Delta_Y := ( Y2 - Y1 ) / Max;
              Delta_Z := ( ( 1.0 / Z2 ) - My_Z ) / Max;
             { do the loop }
              Hold_X_Area := X_Area;
              Hold_Y_Area := Y_Area;
              Area_Pointer := Image_Area;
              ZBuffer_Pointer := ZBuffer;
              For Indexer := 0 to Max do
                Begin
                  If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area )
                    then
                      Begin
                        Integer_Z := Trunc( 1.0 / My_Z );
                        Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                        ZValue_Pointer := Addr( ZBuffer_Pointer^[ Hold ] );
                        If ZValue_Pointer^ >= Integer_Z
                          then
                            Begin
                              ZValue_Pointer^ := Integer_Z;
                              Area_Pointer^[ Hold ] := Color;
                            End;
                      End;
                  My_X := My_X + Delta_X;
                  Integer_X := Trunc( My_X );
                  My_Y := My_Y + Delta_Y;
                  Integer_Y := Trunc( My_Y );
                  My_Z := My_Z + Delta_Z;
                End;
            End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal 3-dimensional horizontal fill line.

    This procedure draws a horizontal line of pixels across
    the face of the image area taking into account the image
    z-buffer depth values and using the colors in the array
    as it goes along.

***********************************************************)

    Procedure Image_Type.Internal_3D_Horizontal_Fill_Line( X, Y, Z, Amount: LongInt; Var Data );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Internal_3D_Horizontal_Fill_Line';
      Var
        Source: BImage_Type absolute Data;
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Amount > 0
          then
            For Indexer := 1 to Amount do
              Begin
                Internal_Plot_3D_Pixel( X, Y, Z, Source[ Indexer ] );
                Inc( X );
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EAx, Y
        Cmp EAx, 0
        JLE !Done
        Mov EDi, Self
        Cmp Ax, [ EDi ].Image_Type.Y_Area
        JG !Done
       { If Amount > 0 then }
        Mov ECx, Amount
        Cmp ECx, 0
        JLE !Done
       { For Indexer := 1 to Max do }
        Mov ESi, Data
        ClD
        !My_Loop:
        Push ECx
       { If Column <= 0 then exit }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Out_Of_Here
       { If Column > X_Area then exit }
        Mov EDi, Self
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
        Cmp EBx, ECx
        JG !Out_Of_Here
       { Calculate offset }
        Mov EAx, Y
        Dec EAx
        IMul ECx
        Dec EBx
        Add EBx, EAx
       { If Depth > ZBuffer[ Hold ] then exit }
        Push ESi
        LEA ESi, [ EBx * 2 ]
        Add ESi, [ EDi ].Image_Type.ZBuffer
        Mov EAx, Z
        Cmp Ax, [ ESi ]
        JG !IOut_Of_Here
       { ZBuffer[ Hold ] := Depth }
        Mov [ ESi ], Ax
       { Area[ Hold ] := Data[ Indexer ] }
        Pop ESi
        Mov Al, [ ESi ]
        Mov EDi, [ EDi ].Image_Type.Image_Area
        Mov [ EDi + EBx ], Al
        Jmp !Out_Of_Here
        !IOut_Of_Here:
        Pop ESi
        !Out_Of_Here:
       { Inc( X ) }
        Inc dword ptr X
       { Repeat the loop }
        Pop ECx
        Inc ESi
        Loop !My_Loop
        !Done:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Internal_3D_Horizontal_Fill_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EAx, Y
          Mov EDi, Self
          Test EAx, EAx
          JLE @Done
          Cmp Ax, [ EDi ].Image_Type.Y_Area
          JG @Done
         { If Amount > 0 then }
          Mov ECx, Amount
         { For Indexer := 1 to Max do }
          Mov ESi, Data
          Test ECx, ECx
          JLE @Done
          ClD
          @My_Loop:
          Push ECx
         { If Column <= 0 then exit }
          Mov EBx, X
         { If Column > X_Area then exit }
          Mov EDi, Self
          Test EBx, EBx
          JLE @Out_Of_Here
          MovZX ECx, [ EDi ].Image_Type.X_Area
          Cmp EBx, ECx
          JG @Out_Of_Here
         { Calculate offset }
          Mov EAx, Y
          Dec EAx
          IMul ECx
          LEA EBx, [ EAx + EBx - 1 ]
         { If Depth > ZBuffer[ Hold ] then exit }
          Push ESi
          LEA ESi, [ EBx * 2 ]
          Add ESi, [ EDi ].Image_Type.ZBuffer
          Mov EAx, Z
          Cmp Ax, [ ESi ]
          JG @IOut_Of_Here
         { ZBuffer[ Hold ] := Depth }
          Mov [ ESi ], Ax
         { Area[ Hold ] := Data[ Indexer ] }
          Pop ESi
          Mov Al, [ ESi ]
          Mov EDi, [ EDi ].Image_Type.Image_Area
          Mov [ EDi + EBx ], Al
          Jmp @Out_Of_Here
          @IOut_Of_Here:
          Pop ESi
          @Out_Of_Here:
         { Inc( X ) }
          Inc X
         { Repeat the loop }
          Pop ECx
          Inc ESi
          Loop @My_Loop
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Internal_3D_Horizontal_Fill_Line';
      Var
        Source: BImage_Type absolute Data;
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        ZValue_Pointer: ^ZBuffer_Element;
        Hold,
        Indexer,
        Local_X_Area,
        Local_Y_Area: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Amount > 0
          then
            Begin
              Local_X_Area := X_Area;
              Local_Y_Area := Y_Area;
              Area_Pointer := Image_Area;
              ZBuffer_Pointer := ZBuffer;
              Hold := ( Pred( Y ) * Local_X_Area ) + X;
              For Indexer := 1 to Amount do
                Begin
                  ZValue_Pointer := Addr( ZBuffer_Pointer^[ Hold ] );
                  If ( Y > 0 ) and ( X > 0 ) and ( Y <= Local_Y_Area ) and
                     ( X <= Local_X_Area ) and ( ZValue_Pointer^ > Z )
                    then
                      Begin
                        ZValue_Pointer^ := Z;
                        Area_Pointer^[ Hold ] := Source[ Indexer ];
                      End;
                  Inc( X );
                  Inc( Hold );
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward fill across.

    This procedure draws a line of the pixel
    array across the image face

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 1 shl 16;
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        Change := ( LongInt( Amount ) shl 16 ) div A;
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ] <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    My_Area^[ My_Offset ] := Colors[ Where ];
            Inc( My_Index, Change );
            Inc( X );
            Inc( My_Offset );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        Change,
        X_Limit,
        Y_Limit: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
       { EDx will hold My_Index }
        Mov EDx, 0
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EBx, EDx
        SAR EBx, 16
        Cmp EBx, Amount
        JGE !Out
        Mov ESi, Data
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi + EBx ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
        Inc EDi
       { Adjust the source }
        Add EDx, Change
       { Adjust X }
        Inc dword ptr X
        Loop !Big_Loop1
       { Leave }
        !Out:
      End;
     {$Else}
      Var
        Image_Limit: Pointer;
        Change,
        X_Limit,
        Y_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Across starting' );
       {$EndIf}
        Asm
          PushAD
         { Assign needed values to local variables }
          Mov EDi, Self
          MovZX EAx, [ EDi ].Image_Type.Y_Area
          MovZX EBx, [ EDi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mul EBx
          Add EAx, EDi
          Mov Image_Limit, EAx
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul X_Limit
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Calculate the change for the source }
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
         { EDx will hold My_Index }
          XOr EDx, EDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov EBx, EDx
          SAR EBx, 16
          Cmp EBx, Amount
          JGE @Out
          Mov ESi, Data
         { If the source byte is clear, skip the draw }
          Mov Al, [ ESi + EBx ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, X_Limit
          JG @Skip1
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, Y_Limit
          JG @Skip1
          Cmp EDi, Image_Limit
          JGE @Skip1
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip1:
          Inc EDi
         { Adjust the source }
          Add EDx, Change
         { Adjust X }
          Inc X
          Loop @Big_Loop1
         { Leave }
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Across finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        My_Index := 1 shl 16;
        Change := ( LongInt( Amount ) shl 16 ) div A;
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            Asm
             { If Colors[ Where ] <> 0 then }
              LEs Di, Colors
              Add Di, word ptr Where
              Dec Di
              Mov Al, [ Es:Di ].Image_Element
              Cmp Al, 0
              JE @Skip
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Cmp word ptr X + 2, 0
              JNE @Skip
              Cmp word ptr Y + 2, 0
              JNE @Skip
              Mov Cx, word ptr X
              Mov Bx, word ptr Y
              Cmp Cx, 0
              JBE @Skip
              Cmp Cx, X_Amount
              JA @Skip
              Cmp Bx, 0
              JBE @Skip
              Cmp Bx, Y_Amount
              JA @Skip
             { My_Area^[ My_Offset ] := Colors[ Where ] }
              LEs Di, My_Area
              Add Di, word ptr My_Offset
              Dec Di
              Mov [ Es:Di ].Image_Element, Al
              @Skip:
            End;
            Inc( My_Index, Change );
            Inc( X );
            Inc( My_Offset );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Assign needed values to local variables }
          Mov RDi, Self
          MovZX R9, [ RDi ].Image_Type.Y_Area
          MovZX R8, [ RDi ].Image_Type.X_Area
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mov RAx, R8
          Mul R9
          LEA R11, [ RAx + RDi ]
         { Precalculate the source offset }
          MovSXD RAx, Y
          Dec RAx
          IMul R8
          MovSXD RCx, X
          Add RAx, RCx
          LEA RDi, [ RDi + RAx - 1 ]
         { Get ready for the loop }
          MovSXD RCx, A
          Inc RCx
          JLE @Out
         { Calculate the change for the source }
          MovSXD RAx, Amount
          SAL RAx, 16
          CQO
          Div ECx
          Mov R10, RAx
         { RDx will hold My_Index }
          XOr RDx, RDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov RBx, RDx
          SAR RBx, 16
          Cmp EBx, Amount
          JGE @Out
          Mov RSi, Data
         { If the source byte is clear, skip the draw }
          Mov Al, [ RSi + RBx ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          MovSXD RBx, X
          Test RBx, RBx
          JLE @Skip1
          Cmp RBx, R8
          JG @Skip1
          MovSXD RBx, Y
          Test RBx, RBx
          JLE @Skip1
          Cmp RBx, R9
          JG @Skip1
          Cmp RDi, R11
          JGE @Skip1
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip1:
          Inc RDi
         { Adjust the source }
          Add RDx, R10
         { Adjust X }
          Inc X
          Loop @Big_Loop1
         { Leave }
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
        My_Index := 1 shl 16;
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        Change := ( LongInt( Amount ) shl 16 ) div A;
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ] <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    My_Area^[ My_Offset ] := Colors[ Where ];
            Inc( My_Index, Change );
            Inc( X );
            Inc( My_Offset );
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward fill down.

    This procedure draws a line of the pixel array
    on the image face in the forward downward
    direction.

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfDef Optimize}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov My_T, EBx
        SAR EAx, 1
        Mov EDx, B
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
       { Adjust the source }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { If source byte is zero, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip2
       { If pixel out of bounds, then skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, X_Limit
        JG !Skip2
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, Y_Limit
        JG !Skip2
        Cmp EDi, Image_Limit
        JGE !Skip2
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip2:
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov My_T, EAx
        SAR EBx, 1
        Mov EDx, A
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is zero, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip3
       { Skip if the pixel is out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, X_Limit
        JG !Skip3
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, Y_Limit
        JG !Skip3
        Cmp EDi, Image_Limit
        JGE !Skip3
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip3:
       { Adjust the change }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { If source location is clear, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip4
       { If pixel out of bounds, skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, X_Limit
        JG !Skip4
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, Y_Limit
        JG !Skip4
        Cmp EDi, Image_Limit
        JGE !Skip4
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip4:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Down starting' );
       {$EndIf}
        Asm
          PushAD
         { Assign needed values to local variables }
          Mov EDi, Self
          MovZX EAx, [ EDi ].Image_Type.Y_Area
          MovZX EBx, [ EDi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mul EBx
          Add EAx, EDi
          Mov Image_Limit, EAx
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul X_Limit
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Set My_Index }
          Mov My_Index, 0
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov My_T, EBx
          SAR EAx, 1
          Mov EDx, B
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Calculate the change for the source }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, X_Limit
          JG @Skip1
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, Y_Limit
          JG @Skip1
          Cmp EDi, Image_Limit
          JGE @Skip1
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip1:
         { Adjust the source }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust X }
          Inc X
          Inc EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, X_Limit
          JG @Skip2
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, Y_Limit
          JG @Skip2
          Cmp EDi, Image_Limit
          JGE @Skip2
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip2:
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov My_T, EAx
          SAR EBx, 1
          Mov EDx, A
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Precalculate the change information }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, X_Limit
          JG @Skip3
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, Y_Limit
          JG @Skip3
          Cmp EDi, Image_Limit
          JGE @Skip3
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip3:
         { Adjust the change }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, X_Limit
          JG @Skip4
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, Y_Limit
          JG @Skip4
          Cmp EDi, Image_Limit
          JGE @Skip4
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip4:
         { Adjust X }
          Inc X
          Inc EDi
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Down finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Down';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Intel16}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr A + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr A
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y + 2, 0
               { Inc( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop2:
                Mov Dx, word ptr B + 2
                Cmp word ptr I + 2, Dx
                JG @Done2
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr B
                Cmp word ptr I, Ax
                JA @Done2
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done2
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip3
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip3
                Cmp word ptr Y + 2, 0
                JNE @Skip3
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip3
                Cmp Cx, X_Amount
                JA @Skip3
                Cmp Bx, 0
                JBE @Skip3
                Cmp Bx, Y_Amount
                JA @Skip3
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip3:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y, 0
               { Inc( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over3
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over4
               { else }
                @Over3:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip4
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip4
                Cmp word ptr Y + 2, 0
                JNE @Skip4
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip4
                Cmp Cx, X_Amount
                JA @Skip4
                Cmp Bx, 0
                JBE @Skip4
                Cmp Bx, Y_Amount
                JA @Skip4
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip4:
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over4:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop2
                @Done2:
                Pop Ds
              End;
            End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { Assign needed values to local variables }
          Mov RDi, Self
          MovZX R8, [ RDi ].Image_Type.Y_Area
          MovZX R9, [ RDi ].Image_Type.X_Area
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mov RAx, R8
          Mov R14, RDi
          Mul R9
          XOr R13, R13
          Add R14, RAx
         { Precalculate the source offset }
          MovSXD RAx, Y
          MovSXD RBx, X
          Dec RAx
          IMul R9
          Add RAx, RBx
          LEA RDi, [ RDi + RAx - 1 ]
         { Set My_Index }
          XOr R12, R12
         { Compare A and B }
          MovSXD RAx, A
          MovSXD RBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov R10, RBx
          SAR RAx, 1
          MovSXD RDx, B
          Sub RDx, RAx
         { Get ready for the loop }
          MovSXD RCx, A
          Inc RCx
          JLE @Out
         { Calculate the change for the source }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R9
          JG @Skip1
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R8
          JG @Skip1
          Cmp RDi, R14
          JGE @Skip1
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip1:
         { Adjust the source }
          Add R12, R11
         { Adjust X }
          Inc X
          Inc RDi
         { If D < 0 then do add }
          Cmp RDx, R13
          JGE @Over1
          MovSXD RAx, B
          Add RDx, RAx
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R9
          JG @Skip2
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R8
          JG @Skip2
          Cmp RDi, R14
          JGE @Skip2
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip2:
         { Adjust Y }
          Inc Y
          Add RDi, R9
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          Mov R10, RAx
          SAR RBx, 1
          MovSXD RDx, A
          Sub RDx, RBx
         { Set up things for the loop }
          MovSXD RCx, B
          Inc RCx
          JLE @Out
         { Precalculate the change information }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R9
          JG @Skip3
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R8
          JG @Skip3
          Cmp RDi, R14
          JGE @Skip3
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip3:
         { Adjust the change }
          Add R12, R11
         { Adjust Y }
          Inc Y
          Add RDi, R9
         { Skip if D is positive }
          Cmp RDx, R13
          JGE @Over2
         { Adjust D and repeat loop }
          MovSXD RAx, A
          Add RDx, RAx
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R9
          JG @Skip4
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R8
          JG @Skip4
          Cmp RDi, R14
          JGE @Skip4
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip4:
         { Adjust X }
          Inc X
          Inc RDi
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14' ];
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                       then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        D := D + T
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( X );
                        Inc( My_Offset );
                        D := D + T
                      End;
               End;
            End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Down';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        D := D + T
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( X );
                        Inc( My_Offset );
                        D := D + T
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward fill up.

    This procedure draws a line of the pixel
    array on the image face in the forward -
    upwards direction.

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfDef Optimize}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov My_T, EBx
        SAR EAx, 1
        Mov EDx, B
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
       { Adjust the source }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { If source byte is zero, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip2
       { If pixel out of bounds, then skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, X_Limit
        JG !Skip2
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, Y_Limit
        JG !Skip2
        Cmp EDi, Image_Limit
        JGE !Skip2
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip2:
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov My_T, EAx
        SAR EBx, 1
        Mov EDx, A
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is zero, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip3
       { Skip if the pixel is out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, X_Limit
        JG !Skip3
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, Y_Limit
        JG !Skip3
        Cmp EDi, Image_Limit
        JGE !Skip3
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip3:
       { Adjust the change }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { If source location is clear, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip4
       { If pixel out of bounds, skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, X_Limit
        JG !Skip4
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, Y_Limit
        JG !Skip4
        Cmp EDi, Image_Limit
        JGE !Skip4
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip4:
       { Adjust X }
        Inc dword ptr X
        Inc EDi
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Up starting' );
       {$EndIf}
        Asm
          PushAD
         { Assign needed values to local variables }
          Mov EDi, Self
          MovZX EAx, [ EDi ].Image_Type.Y_Area
          MovZX EBx, [ EDi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mul EBx
          Add EAx, EDi
          Mov Image_Limit, EAx
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul X_Limit
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Set My_Index }
          Mov My_Index, 0
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov My_T, EBx
          SAR EAx, 1
          Mov EDx, B
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Calculate the change for the source }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, X_Limit
          JG @Skip1
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, Y_Limit
          JG @Skip1
          Cmp EDi, Image_Limit
          JGE @Skip1
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip1:
         { Adjust the source }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust X }
          Inc X
          Inc EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, X_Limit
          JG @Skip2
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, Y_Limit
          JG @Skip2
          Cmp EDi, Image_Limit
          JGE @Skip2
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip2:
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov My_T, EAx
          SAR EBx, 1
          Mov EDx, A
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Precalculate the change information }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, X_Limit
          JG @Skip3
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, Y_Limit
          JG @Skip3
          Cmp EDi, Image_Limit
          JGE @Skip3
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip3:
         { Adjust the change }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, X_Limit
          JG @Skip4
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, Y_Limit
          JG @Skip4
          Cmp EDi, Image_Limit
          JGE @Skip4
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip4:
         { Adjust X }
          Inc X
          Inc EDi
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Forward_Fill_Up finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Up';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Intel16}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr A + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr A
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y + 2, 0
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop2:
                Mov Dx, word ptr B + 2
                Cmp word ptr I + 2, Dx
                JG @Done2
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr B
                Cmp word ptr I, Ax
                JA @Done2
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done2
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip3
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip3
                Cmp word ptr Y + 2, 0
                JNE @Skip3
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip3
                Cmp Cx, X_Amount
                JA @Skip3
                Cmp Bx, 0
                JBE @Skip3
                Cmp Bx, Y_Amount
                JA @Skip3
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip3:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y, 0
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over3
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over4
               { else }
                @Over3:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip4
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip4
                Cmp word ptr Y + 2, 0
                JNE @Skip4
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip4
                Cmp Cx, X_Amount
                JA @Skip4
                Cmp Bx, 0
                JBE @Skip4
                Cmp Bx, Y_Amount
                JA @Skip4
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip4:
               { Inc( X ) }
                Add word ptr X, 1
                AdC word ptr X + 2, 0
               { Inc( My_Offset ) }
                Add word ptr My_Offset, 1
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over4:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop2
                @Done2:
                Pop Ds
              End;
            End;
       {$Else}
       {$IfDef AMD64}
        Asm
         { Assign needed values to local variables }
          Mov RDi, Self
          MovZX R9, [ RDi ].Image_Type.Y_Area
          MovZX R8, [ RDi ].Image_Type.X_Area
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mov RAx, R8
          Mov R14, RDi
          Mul R9
          XOr R13, R13
          Add R14, RAx
         { Precalculate the source offset }
          MovSXD RAx, Y
          Dec RAx
          IMul R8
          MovSXD RBx, X
          Add RAx, RBx
          LEA RDi, [ RDi + RAx - 1 ]
         { Set My_Index }
          XOr R12, R12
         { Compare A and B }
          MovSXD RAx, A
          MovSXD RBx, B
          Cmp RAx, RBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov R10, RBx
          SAR RAx, 1
          MovSXD RDx, B
          Sub RDx, RAx
         { Get ready for the loop }
          MovSXD RCx, A
          Inc RCx
          JLE @Out
         { Calculate the change for the source }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R8
          JG @Skip1
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R9
          JG @Skip1
          Cmp RDi, R14
          JGE @Skip1
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip1:
         { Adjust the source }
          Add R12, R11
         { Adjust X }
          Inc X
          Inc RDi
         { If D < 0 then do add }
          Cmp EDx, R13d
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R8
          JG @Skip2
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R9
          JG @Skip2
          Cmp RDi, R14
          JGE @Skip2
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip2:
         { Adjust Y }
          Dec Y
          Sub RDi, R8
         { Adjust D }
          Add EDx, R10d
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          Mov R10, RAx
          SAR RBx, 1
          MovSXD RDx, A
          Sub RDx, RBx
         { Set up things for the loop }
          MovSXD RCx, B
          Inc RCx
          JLE @Out
         { Precalculate the change information }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R8
          JG @Skip3
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R9
          JG @Skip3
          Cmp RDi, R14
          JGE @Skip3
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip3:
         { Adjust the change }
          Add R12, R11
         { Adjust Y }
          Dec Y
          Sub RDi, R8
         { Skip if D is positive }
          Cmp EDx, R13d
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R8
          JG @Skip4
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R9
          JG @Skip4
          Cmp RDi, R14
          JGE @Skip4
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip4:
         { Adjust X }
          Inc X
          Inc RDi
         { Adjust D }
          Add EDx, R10d
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14' ];
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( X );
                        Inc( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$Else}
      Const
        Title = 'Image_Type.Line_Forward_Fill_Up';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( X );
                        Inc( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line backward fill across.

    This procedure draws a line of the pixel array
    on the image face in the backward direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfDef Optimize}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        Change,
        X_Limit,
        Y_Limit: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
       { EDx is My_Index }
        Mov EDx, 0
       { Start the loop }
        StD
        !Big_Loop1:
       { Calculate source offset }
        Mov EBx, EDx
        SAR EBx, 16
        Cmp EBx, Amount
        JGE !Out
        Mov ESi, Data
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi + EBx ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
        Dec EDi
       { Adjust the source }
        Add EDx, Change
       { Adjust X }
        Dec dword ptr X
        Loop !Big_Loop1
       { Leave }
        !Out:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Limit,
        Y_Limit: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 1 shl 16;
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        Change := ( LongInt( Amount ) shl 16 ) div A;
        X_Limit := X_Area;
        Y_Limit := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Limit ) + X;
        For I := 0 to A do
          Begin
            Asm
              Push EAx
             { Where := My_Index shr 16 }
              Mov EAx, My_Index
              SAR EAx, 16
              Mov Where, EAx
              Pop EAx
            End;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            Asm
              Push EAx
              Push EBx
              Push ESi
              Push EDi
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Limit ) and ( Y <= Y_Limit ) then }
              Mov EAx, X
              Test EAx, EAx
              JLE @Skip
              Cmp EAx, X_Limit
              JG @Skip
              Mov EAx, Y
              Test EAx, EAx
              JLE @Skip
              Cmp EAx, Y_Limit
              JG @Skip
             { If Colors[ Where ] <> 0 then }
              Mov ESi, Data
              Mov EBx, Where
              Mov Al, [ ESi + EBx - 1 ]
              Test Al, Al
              JZ @Skip
             { My_Area^[ My_Offset ] := Colors[ Where ] }
              Mov EDi, My_Area
              Mov EBx, My_Offset
              Mov [ EDi + EBx - 1 ], Al
              @Skip:
             { Inc( My_Index, Change ) }
              Mov EAx, Change
              Add My_Index, EAx
             { Dec( X ) }
              Dec X
             { Dec( My_Offset ) }
              Dec My_Offset
              Pop EDi
              Pop ESi
              Pop EBx
              Pop EAx
            End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        My_Index := 1 shl 16;
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
       {$IfDef Intel16}
        Change := ( LongInt( Amount ) shl 16 ) div A;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            Asm
             { If Colors[ Where ] <> 0 then }
              LEs Di, Colors
              Add Di, word ptr Where
              Dec Di
              Mov Al, [ Es:Di ].Image_Element
              Cmp Al, 0
              JE @Skip
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Cmp word ptr X + 2, 0
              JNE @Skip
              Cmp word ptr Y + 2, 0
              JNE @Skip
              Mov Cx, word ptr X
              Mov Bx, word ptr Y
              Cmp Cx, 0
              JBE @Skip
              Cmp Cx, X_Amount
              JA @Skip
              Cmp Bx, 0
              JBE @Skip
              Cmp Bx, Y_Amount
              JA @Skip
             { My_Area^[ My_Offset ] := Colors[ Where ] }
              LEs Di, My_Area
              Add Di, word ptr My_Offset
              Dec Di
              Mov [ Es:Di ].Image_Element, Al
              @Skip:
            End;
            Inc( My_Index, Change );
            Dec( X );
            Dec( My_Offset );
          End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov R9d, My_Index
         { Change := ( LongInt( Amount ) shl 16 ) div A; }
          MovSXD RCx, A
          LEA R9, [ R9d ]
          MovSXD RAx, Amount
          SAL RAx, 16
          CQO
          Div RCx
          Mov R8, RAx
         { For I := 0 to A do }
          Inc RCx
          JLE @Out_Loop
          Mov R11d, My_Offset
          Mov RSi, Data
          Mov RDi, My_Area
          LEA R11, [ R11d ]
          @Big_Loop:
         { Where := My_Index shr 16 }
          Mov EAx, R9d
          ShR RAx, 16
          Mov R10, RAx
         { If Where > Amount then Exit }
          Cmp EAx, Amount
          JG @Out_Loop
         { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
          MovSXD RBx, X
          Test RBx, RBx
          JLE @Skip
          Cmp EBx, X_Amount
          JG @Skip
          MovSXD RBx, Y
          Test RBx, RBx
          JLE @Skip
          Cmp EBx, Y_Amount
          JG @Skip
         { If Colors[ Where ] <> 0 then }
          Mov Al, [ RSi + R10 - 1 ]
          Test Al, Al
          JZ @Skip
         { My_Area^[ My_Offset ] := Colors[ Where ] }
          Mov [ RDi + R11 - 1 ], Al
          @Skip:
         { Inc( My_Index, Change ) }
          Add R9, R8
         { Dec( X ) }
          Dec X
         { Dec( My_Offset ) }
          Dec R11
          Loop @Big_Loop
          @Out_Loop:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
        Change := ( LongInt( Amount ) shl 16 ) div A;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ] <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    My_Area^[ My_Offset ] := Colors[ Where ];
            Inc( My_Index, Change );
            Dec( X );
            Dec( My_Offset );
          End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$Else}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Across';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 1 shl 16;
        If A = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, A range check error' );
             {$EndIf}
              Exit;
            End;
        Change := ( LongInt( Amount ) shl 16 ) div A;
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        For I := 0 to A do
          Begin
            Where := My_Index shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ] <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    My_Area^[ My_Offset ] := Colors[ Where ];
            Inc( My_Index, Change );
            Dec( X );
            Dec( My_Offset );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line backward fill down.

    This procedure draws a line of the pixel array
    on the image face in the backward-downwards
    direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Down';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( X );
                        Dec( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov My_T, EBx
        SAR EAx, 1
        Mov EDx, B
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
       { Adjust the source }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust X }
        Dec dword ptr X
        Dec EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { If source byte is zero, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip2
       { If pixel out of bounds, then skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, X_Limit
        JG !Skip2
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, Y_Limit
        JG !Skip2
        Cmp EDi, Image_Limit
        JGE !Skip2
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip2:
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov My_T, EAx
        SAR EBx, 1
        Mov EDx, A
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is zero, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip3
       { Skip if the pixel is out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, X_Limit
        JG !Skip3
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, Y_Limit
        JG !Skip3
        Cmp EDi, Image_Limit
        JGE !Skip3
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip3:
       { Adjust the change }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust Y }
        Inc dword ptr Y
        Add EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { If source location is clear, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip4
       { If pixel out of bounds, skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, X_Limit
        JG !Skip4
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, Y_Limit
        JG !Skip4
        Cmp EDi, Image_Limit
        JGE !Skip4
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip4:
       { Adjust X }
        Dec dword ptr X
        Dec EDi
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Backward_Fill_Down starting' );
       {$EndIf}
        Asm
          PushAD
         { Assign needed values to local variables }
          Mov EDi, Self
          MovZX EAx, [ EDi ].Image_Type.Y_Area
          MovZX EBx, [ EDi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mul EBx
          Add EAx, EDi
          Mov Image_Limit, EAx
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul X_Limit
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Set My_Index }
          Mov My_Index, 0
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov My_T, EBx
          SAR EAx, 1
          Mov EDx, B
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Calculate the change for the source }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, X_Limit
          JG @Skip1
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, Y_Limit
          JG @Skip1
          Cmp EDi, Image_Limit
          JGE @Skip1
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip1:
         { Adjust the source }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust X }
          Dec X
          Dec EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, X_Limit
          JG @Skip2
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, Y_Limit
          JG @Skip2
          Cmp EDi, Image_Limit
          JGE @Skip2
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip2:
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov My_T, EAx
          SAR EBx, 1
          Mov EDx, A
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Precalculate the change information }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, X_Limit
          JG @Skip3
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, Y_Limit
          JG @Skip3
          Cmp EDi, Image_Limit
          JGE @Skip3
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip3:
         { Adjust the change }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust Y }
          Inc Y
          Add EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, X_Limit
          JG @Skip4
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, Y_Limit
          JG @Skip4
          Cmp EDi, Image_Limit
          JGE @Skip4
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip4:
         { Adjust X }
          Dec X
          Dec EDi
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Backward_Fill_Down starting' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Down';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Assign needed values to local variables }
          Mov RDi, Self
          MovZX R9, [ RDi ].Image_Type.Y_Area
          MovZX R8, [ RDi ].Image_Type.X_Area
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mov RAx, R8
          Mov R14, RDi
          Mul R9
          XOr R13, R13
          Add R14, RAx
         { Precalculate the source offset }
          MovSXD RAx, Y
          MovSXD RBx, X
          Dec RAx
          IMul R8
          Add RAx, RBx
          LEA RDi, [ RDi + RAx - 1 ]
         { Set My_Index }
          XOr R12, R12
         { Compare A and B }
          MovSXD RAx, A
          MovSXD RBx, B
          Cmp RAx, RBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov R10, RBx
          SAR RAx, 1
          MovSXD RDx, B
          Sub RDx, RAx
         { Get ready for the loop }
          MovSXD RCx, A
          Inc RCx
          JLE @Out
         { Calculate the change for the source }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R8
          JG @Skip1
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R9
          JG @Skip1
          Cmp RDi, R14
          JGE @Skip1
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip1:
         { Adjust the source }
          Add R12, R11
         { Adjust X }
          Dec X
          Dec RDi
         { If D < 0 then do add }
          Cmp RDx, R13
          JGE @Over1
          MovSXD RAx, B
          Add RDx, RAx
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R8
          JG @Skip2
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R8
          JG @Skip2
          Cmp RDi, R14
          JGE @Skip2
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip2:
         { Adjust Y }
          Inc Y
          Add RDi, R8
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          Mov R10, RAx
          SAR RBx, 1
          MovSXD RDx, A
          Sub RDx, RBx
         { Set up things for the loop }
          MovSXD RCx, B
          Inc RCx
          JLE @Out
         { Precalculate the change information }
          Push RDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov R11, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          Mov RAx, R12
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R8
          JG @Skip3
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R9
          JG @Skip3
          Cmp RDi, R14
          JGE @Skip3
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip3:
         { Adjust the change }
          Add R12, R11
         { Adjust Y }
          Inc Y
          Add RDi, R8
         { Skip if D is positive }
          Cmp RDx, R13
          JGE @Over2
         { Adjust D and repeat loop }
          MovSXD RAx, A
          Add RDx, RAx
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R8
          JG @Skip4
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R9
          JG @Skip4
          Cmp RDi, R14
          JGE @Skip4
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip4:
         { Adjust X }
          Dec X
          Dec RDi
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14' ];
       {$Else}
       {$IfDef Intel16}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr A + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr A
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Dec( X ) }
                Sub word ptr X, 1
                SbB word ptr X + 2, 0
               { Dec( My_Offset ) }
                Sub word ptr My_Offset, 1
                SbB word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y + 2, 0
               { Inc( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr B + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr B
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Inc( Y ) }
                Add word ptr Y, 1
                AdC word ptr Y + 2, 0
               { Add( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Add word ptr My_Offset, Ax
                AdC word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Dec( X ) }
                Sub word ptr X, 1
                SbB word ptr X + 2, 0
               { Dec( My_Offset ) }
                Sub word ptr My_Offset, 1
                SbB word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End;
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( X );
                        Dec( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$EndIf} {Intel16}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line backward fill up.

    This procedure draws a line of the pixel array
    on the image face in the backward - upwards
    direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Up';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( X );
                        Dec( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Asm
       { Assign needed values to local variables }
        Mov EDi, Self
        MovZX EAx, word ptr [ EDi ].Image_Type.Y_Area
        MovZX EBx, word ptr [ EDi ].Image_Type.X_Area
        Mov Y_Limit, EAx
        Mov X_Limit, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
       { Calculate Image_Area limit }
        Mul EBx
        Add EAx, EDi
        Mov Image_Limit, EAx
       { Precalculate the source offset }
        Mov EAx, Y
        Dec EAx
        IMul dword ptr X_Limit
        Add EAx, X
        Dec EAx
        Add EDi, EAx
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov My_T, EBx
        SAR EAx, 1
        Mov EDx, B
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is clear, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip1
       { Skip if pixel location out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, X_Limit
        JG !Skip1
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip1
        Cmp EBx, Y_Limit
        JG !Skip1
        Cmp EDi, Image_Limit
        JGE !Skip1
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip1:
       { Adjust the source }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust X }
        Dec dword ptr X
        Dec EDi
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { If source byte is zero, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip2
       { If pixel out of bounds, then skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, X_Limit
        JG !Skip2
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip2
        Cmp EBx, Y_Limit
        JG !Skip2
        Cmp EDi, Image_Limit
        JGE !Skip2
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip2:
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov My_T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Push EDx
        Mov EAx, Amount
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        SAR EAx, 16
        Cmp EAx, Amount
        JGE !Out
        Mov ESi, Data
        Add ESi, EAx
       { If the source byte is zero, skip the draw }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip3
       { Skip if the pixel is out of bounds }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, X_Limit
        JG !Skip3
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip3
        Cmp EBx, Y_Limit
        JG !Skip3
        Cmp EDi, Image_Limit
        JGE !Skip3
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip3:
       { Adjust the change }
        Mov EAx, Change
        Add My_Index, EAx
       { Adjust Y }
        Dec dword ptr Y
        Sub EDi, X_Limit
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { If source location is clear, then skip }
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Skip4
       { If pixel out of bounds, skip }
        Mov EBx, X
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, X_Limit
        JG !Skip4
        Mov EBx, Y
        Cmp EBx, 0
        JLE !Skip4
        Cmp EBx, Y_Limit
        JG !Skip4
        Cmp EDi, Image_Limit
        JGE !Skip4
       { Draw the pixel }
        Mov [ EDi ], Al
        !Skip4:
       { Adjust X }
        Dec dword ptr X
        Dec EDi
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Dec ECx
        JNZ !Big_Loop2
        !Out:
      End;
     {$Else}
      Var
        Image_Limit: Pointer;
        My_T,
        Change,
        X_Limit,
        Y_Limit,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Backward_Fill_Up starting' );
       {$EndIf}
        Asm
          PushAD
         { Assign needed values to local variables }
          Mov EDi, Self
          MovZX EAx, [ EDi ].Image_Type.Y_Area
          MovZX EBx, [ EDi ].Image_Type.X_Area
          Mov Y_Limit, EAx
          Mov X_Limit, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mul EBx
          Add EAx, EDi
          Mov Image_Limit, EAx
         { Precalculate the source offset }
          Mov EAx, Y
          Dec EAx
          IMul X_Limit
          Add EAx, X
          LEA EDi, [ EDi + EAx - 1 ]
         { Set My_Index }
          Mov My_Index, 0
         { Compare A and B }
          Mov EAx, A
          Mov EBx, B
          Cmp EAx, EBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub EBx, EAx
          Mov My_T, EBx
          SAR EAx, 1
          Mov EDx, B
          Sub EDx, EAx
         { Get ready for the loop }
          Mov ECx, A
          Inc ECx
          JLE @Out
         { Calculate the change for the source }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, X_Limit
          JG @Skip1
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip1
          Cmp EBx, Y_Limit
          JG @Skip1
          Cmp EDi, Image_Limit
          JGE @Skip1
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip1:
         { Adjust the source }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust X }
          Dec X
          Dec EDi
         { If D < 0 then do add }
          Test EDx, EDx
          JGE @Over1
          Add EDx, B
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, X_Limit
          JG @Skip2
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip2
          Cmp EBx, Y_Limit
          JG @Skip2
          Cmp EDi, Image_Limit
          JGE @Skip2
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip2:
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub EAx, EBx
          Mov EDx, A
          SAR EBx, 1
          Mov My_T, EAx
          Sub EDx, EBx
         { Set up things for the loop }
          Mov ECx, B
          Inc ECx
          JLE @Out
         { Precalculate the change information }
          Push EDx
          Mov EAx, Amount
          SAL EAx, 16
          CDQ
          Div ECx
          Mov Change, EAx
          Pop EDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          MovSX EAx, word ptr My_Index[ 2 ]
          Cmp EAx, Amount
          JGE @Out
          Mov ESi, Data
          Add ESi, EAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          Mov EBx, X
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, X_Limit
          JG @Skip3
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip3
          Cmp EBx, Y_Limit
          JG @Skip3
          Cmp EDi, Image_Limit
          JGE @Skip3
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip3:
         { Adjust the change }
          Mov EAx, Change
          Add My_Index, EAx
         { Adjust Y }
          Dec Y
          Sub EDi, X_Limit
         { Skip if D is positive }
          Test EDx, EDx
          JGE @Over2
         { Adjust D and repeat loop }
          Add EDx, A
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          Mov EBx, X
          TEst EBx, EBx
          JLE @Skip4
          Cmp EBx, X_Limit
          JG @Skip4
          Mov EBx, Y
          Test EBx, EBx
          JLE @Skip4
          Cmp EBx, Y_Limit
          JG @Skip4
          Cmp EDi, Image_Limit
          JGE @Skip4
         { Draw the pixel }
          Mov [ EDi ], Al
          @Skip4:
         { Adjust X }
          Dec X
          Dec EDi
         { Adjust D }
          Add EDx, My_T
         { Repeat the loop }
          Dec ECx
          JNZ @Big_Loop2
          @Out:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Line_Backward_Fill_Up finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Up';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to A do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr A + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr A
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Dec( X ) }
                Sub word ptr X, 1
                SbB word ptr X + 2, 0
               { Dec( My_Offset ) }
                Sub word ptr My_Offset, 1
                SbB word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + B }
                Mov Ax, word ptr B
                Mov Dx, word ptr B + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y + 2, 0
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              Asm
                Push Ds
                LDs Si, Colors
                LEs Di, My_Area
               { For I := 0 to B do }
                Mov word ptr I, 0
                Mov word ptr I + 2, 0
                @Loop1:
                Mov Dx, word ptr B + 2
                Cmp word ptr I + 2, Dx
                JG @Done1
                JL @Skip_Rest_Of_Test
                Mov Ax, word ptr B
                Cmp word ptr I, Ax
                JA @Done1
                @Skip_Rest_Of_Test:
               { Where := My_Index shr 16 }
                Mov Bx, word ptr My_Index + 2
               { If Where > Amount then exit }
                Cmp Bx, Amount
                JG @Done1
                Mov word ptr Where, Bx
               { If Colors[ Where ] <> 0 then }
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip1
                Cmp word ptr Y + 2, 0
                JNE @Skip1
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip1
                Cmp Cx, X_Amount
                JA @Skip1
                Cmp Bx, 0
                JBE @Skip1
                Cmp Bx, Y_Amount
                JA @Skip1
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip1:
               { Inc( My_Index, Change ) }
                Mov Ax, word ptr Change
                Mov Dx, word ptr Change + 2
                Add word ptr My_Index, Ax
                AdC word ptr My_Index + 2, Dx
               { Dec( Y ) }
                Sub word ptr Y, 1
                SbB word ptr Y + 2, 0
               { Dec( My_Offset, X_Amount ) }
                Mov Ax, X_Amount
                Sub word ptr My_Offset, Ax
                SbB word ptr My_Offset + 2, 0
               { If D < 0 then }
                Cmp word ptr D + 2, 0
                JGE @Over1
               { D := D + A }
                Mov Ax, word ptr A
                Mov Dx, word ptr A + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                Jmp @Over2
               { else }
                @Over1:
               { If Colors[ Where ] <> 0 then }
                Mov Bx, word ptr Where
                Dec Bx
                Mov Al, [ Ds:Si + Bx ].Image_Element
                Cmp Al, 0
                JE @Skip2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Cmp word ptr X + 2, 0
                JNE @Skip2
                Cmp word ptr Y + 2, 0
                JNE @Skip2
                Mov Cx, word ptr X
                Mov Bx, word ptr Y
                Cmp Cx, 0
                JBE @Skip2
                Cmp Cx, X_Amount
                JA @Skip2
                Cmp Bx, 0
                JBE @Skip2
                Cmp Bx, Y_Amount
                JA @Skip2
               { My_Area^[ My_Offset ] := Colors[ Where ] }
                Mov Bx, word ptr My_Offset
                Dec Bx
                Mov [ Es:Di + Bx ].Image_Element, Al
                @Skip2:
               { Dec( X ) }
                Sub word ptr X, 1
                SbB word ptr X + 2, 0
               { Dec( My_Offset ) }
                Sub word ptr My_Offset, 1
                SbB word ptr My_Offset + 2, 0
               { D := D + T }
                Mov Ax, word ptr T
                Mov Dx, word ptr T + 2
                Add word ptr D, Ax
                AdC word ptr D + 2, Dx
                @Over2:
                Add word ptr I, 1
                AdC word ptr I + 2, 0
                Jmp @Loop1
                @Done1:
                Pop Ds
              End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
      Const
        Title = 'Image_Type.Line_Backward_Fill_Up';
      Var
        Colors: BImage_Type absolute Data;
        My_Area: BImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        My_Index,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Assign needed values to local variables }
          Mov RDi, Self
          MovZX R8, [ RDi ].Image_Type.X_Area
          MovZX R9, [ RDi ].Image_Type.Y_Area
          Mov RDi, [ RDi ].Image_Type.Image_Area
         { Calculate Image_Area limit }
          Mov RAx, R8
          Mov R14, RDi
          Mul R9
          XOr R13, R13
          Add R14, RAx
         { Precalculate the source offset }
          MovSXD RAx, Y
          MovSXD RBx, X
          Dec RAx
          IMul R8d
          Add RAx, RBx
          LEA RDi, [ RDi + RAx - 1 ]
         { Set My_Index }
          XOr R11, R11
         { Compare A and B }
          MovSXD RAx, A
          MovSXD RBx, B
          Cmp RAx, RBx
          JLE @Part2
         { B is greater than A, so do precalculations }
          Sub RBx, RAx
          Mov R10, RBx
          SAR RAx, 1
          MovSXD RDx, B
          Sub RDx, RAx
         { Get ready for the loop }
          MovSXD RCx, A
          Inc RCx
          JLE @Out
         { Calculate the change for the source }
          Push RDx
          Mov EAx, Amount
          SAL RAx, 16
          CQO
          Div RCx
          Mov R12, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop1:
         { Calculate source offset }
          Mov RAx, R11
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is clear, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip1
         { Skip if pixel location out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R8
          JG @Skip1
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip1
          Cmp RBx, R9
          JG @Skip1
          Cmp RDi, R14
          JGE @Skip1
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip1:
         { Adjust the source }
          Add R11, R12
         { Adjust X }
          Dec X
          Dec RDi
         { If D < 0 then do add }
          Cmp RDx, R13
          JGE @Over1
          MovSXD RAx, B
          Add RDx, RAx
          Loop @Big_Loop1
          Jmp @Out
         { else do offset calculation }
          @Over1:
         { If source byte is zero, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip2
         { If pixel out of bounds, then skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R8
          JG @Skip2
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip2
          Cmp RBx, R9
          JG @Skip2
          Cmp RDi, R14
          JGE @Skip2
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip2:
         { Adjust Y }
          Dec Y
          Sub RDi, R8
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop1
          Jmp @Out
         { Here, A is greater then B }
          @Part2:
         { do precalculations }
          Sub RAx, RBx
          MovSXD RDx, A
          SAR RBx, 1
          Mov R10, RAx
          Sub RDx, RBx
         { Set up things for the loop }
          MovSXD RCx, B
          Inc RCx
          JLE @Out
         { Precalculate the change information }
          Push RDx
          Mov EAx, Amount
          SAL RAx, 16
          CQO
          Div RCx
          Mov R12, RAx
          Pop RDx
         { Start the loop }
          ClD
          @Big_Loop2:
         { Calculate the source location }
          Mov RAx, R11
          SAR RAx, 16
          Cmp EAx, Amount
          JGE @Out
          Mov RSi, Data
          Add RSi, RAx
         { If the source byte is zero, skip the draw }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip3
         { Skip if the pixel is out of bounds }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R8
          JG @Skip3
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip3
          Cmp RBx, R9
          JG @Skip3
          Cmp RDi, R14
          JGE @Skip3
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip3:
         { Adjust the change }
          Add R11, R12
         { Adjust Y }
          Dec Y
          Sub RDi, R8
         { Skip if D is positive }
          Cmp RDx, R13
          JGE @Over2
         { Adjust D and repeat loop }
          MovSXD RAx, A
          Add RDx, RAx
          Loop @Big_Loop2
          Jmp @Out
         { otherwise }
          @Over2:
         { If source location is clear, then skip }
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Skip4
         { If pixel out of bounds, skip }
          MovSXD RBx, X
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R8
          JG @Skip4
          MovSXD RBx, Y
          Cmp RBx, R13
          JLE @Skip4
          Cmp RBx, R9
          JG @Skip4
          Cmp RDi, R14
          JGE @Skip4
         { Draw the pixel }
          Mov [ RDi ], Al
          @Skip4:
         { Adjust X }
          Dec X
          Dec RDi
         { Adjust D }
          Add RDx, R10
         { Repeat the loop }
          Dec RCx
          JNZ @Big_Loop2
          @Out:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12', 'R13', 'R14' ];
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
        My_Offset := ( Pred( Y ) * X_Amount ) + X;
        My_Index := 1 shl 16;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        D := D + T;
                      End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Where := My_Index shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ] <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          My_Area^[ My_Offset ] := Colors[ Where ];
                  Inc( My_Index, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      D := D + A
                    else
                      Begin
                        If Colors[ Where ] <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                My_Area^[ My_Offset ] := Colors[ Where ];
                        Dec( X );
                        Dec( My_Offset );
                        D := D + T;
                      End;
               End;
            End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal twist put image.

    This procedure draws the second image across
    the first using the given points as the corner
    locations.

*************************************************)

    Procedure Image_Type.Internal_Twist_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt; Var Data; Width, Height: LongInt );
      Const
        Title = 'Image_Type.Internal_Twist_Put_Image';
      Var
        My_Data: BImage_Type absolute Data;
        My_I,
        Hold,
        Delta_I,
        Delta_X1,
        Delta_Y1,
        Delta_X2,
        Delta_Y2,
        Maximum1,
        Maximum2: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Calculate deltas for Left edge }
        Delta_X1 := X3 - X1;
        Delta_Y1 := Y3 - Y1;
       { Calculate deltas for right edge }
        Delta_X2 := X4 - X2;
        Delta_Y2 := Y4 - Y2;
       { Set the maximum for the left edge }
        Maximum1 := Abs( Delta_X1 ) + Abs( Delta_Y1 );
       { Find the maximum for both edges }
        Maximum2 := Abs( Delta_X2 ) + Abs( Delta_Y2 );
        If Maximum2 > Maximum1
          then
            Maximum1 := Maximum2;
        If Maximum1 > 0
          then
            Begin
             { Convert Deltas to fixed point values and divide by Maximum }
              Delta_I := ( Height shl 16 ) div Maximum1;
              Delta_X1 := ( Delta_X1 shl 16 ) div Maximum1;
              Delta_Y1 := ( Delta_Y1 shl 16 ) div Maximum1;
              Delta_X2 := ( Delta_X2 shl 16 ) div Maximum1;
              Delta_Y2 := ( Delta_Y2 shl 16 ) div Maximum1;
             {$IfNDef Optimize}
             { Set index values to starting points converted to fixed point }
              My_I := 0;
              X1 := X1 shl 16;
              Y1 := Y1 shl 16;
              X2 := X2 shl 16;
              Y2 := Y2 shl 16;
              For Indexer := 1 to Maximum1 do
                Begin
                 { Find intex into image }
                  Hold := Succ( HiInteger( My_I ) * Width );
                 { Draw the image }
                  Internal_Fill_Line( HiInteger( X1 ), HiInteger( Y1 ), HiInteger( X2 ),
                                      HiInteger( Y2 ), My_Data[ Hold ], Width );
                 { Index the starting points by respective deltas }
                  My_I := My_I + Delta_I;
                  X1 := X1 + Delta_X1;
                  Y1 := Y1 + Delta_Y1;
                  X2 := X2 + Delta_X2;
                  Y2 := Y2 + Delta_Y2;
                End;
             {$Else}
             {$IfDef Intel32}
             { Set index values to starting points converted to fixed point }
              My_I := 0;
              X1 := X1 shl 16;
              Y1 := Y1 shl 16;
              X2 := X2 shl 16;
              Y2 := Y2 shl 16;
              For Indexer := 1 to Maximum1 do
                Begin
                 { Find index into image }
                  Asm
                    Push EAx
                    Push EDx
                   { Hold := Succ( HiInteger( My_I ) * Width ) }
                   {$IfDef SpeedPascal}
                    Mov EAx, My_I
                    Mov EDx, Width
                    SAR EAx, 16
                    Mul EDx
                   {$Else}
                    MovSX EAx, word ptr My_I[ 2 ]
                    Mul Width
                   {$EndIf} {SP}
                    Inc EAx
                    Mov Hold, EAx
                    Pop EDx
                    Pop EAx
                  End;
                 { Draw the image }
                  Internal_Fill_Line( HiInteger( X1 ), HiInteger( Y1 ), HiInteger( X2 ), HiInteger( Y2 ),
                                      My_Data[ Hold ], Width );
                 { Index the starting points by respective deltas }
                  Asm
                    Push EAx
                    Push EBx
                   { My_I := My_I + Delta_I }
                    Mov EAx, Delta_I
                    Add My_I, EAx
                   { X1 := X1 + Delta_X1 }
                    Mov EBx, Delta_X1
                    Add X1, EBx
                   { Y1 := Y1 + Delta_Y1 }
                    Mov EAx, Delta_Y1
                    Add Y1, EAx
                   { X2 := X2 + Delta_X2 }
                    Mov EBx, Delta_X2
                    Add X2, EBx
                   { Y2 := Y2 + Delta_Y2 }
                    Mov EAx, Delta_Y2
                    Add Y2, EAx
                    Pop EBx
                    Pop EAx
                  End;
                End;
             {$Else}
             {$IfDef Intel16}
              Asm
               { Set index values to starting points converted to fixed point }
                XOr Dx, Dx
               { My_I := 0 }
                Mov word ptr My_I, Dx
                Mov word ptr My_I + 2, Dx
               { X1 := X1 shl 16 }
                Mov Ax, word ptr X1
                Mov word ptr X1, Dx
                Mov word ptr X1 + 2, Ax
               { Y1 := Y1 shl 16 }
                Mov Ax, word ptr Y1
                Mov word ptr Y1, Dx
                Mov word ptr Y1 + 2, Ax
               { X2 := X2 shl 16 }
                Mov Ax, word ptr X2
                Mov word ptr X2, Dx
                Mov word ptr X2 + 2, Ax
               { Y2 := Y2 shl 16 }
                Mov Ax, word ptr Y2
                Mov word ptr Y2, Dx
                Mov word ptr Y2 + 2, Ax
               { For Indexer := 1 to Maximum1 do }
                Mov Cx, word ptr Maximum1
                JCxZ @Done
                Mov Indexer, Cx
                @Repeat1_Loop:
               { Draw the image }
               { Internal_Fill_Line( HiInteger( My_X1 ), HiInteger( My_Y1 ), HiInteger( My_X2 ), HiInteger( My_Y2 ),
                                     My_Data[ Hold ], Width ); }
               { Push HiInteger( X1 ) on stack }
                Mov Ax, word ptr X1 + 2
                CWD
                Push Dx
                Push Ax
               { Push HiInteger( Y1 ) on stack }
                Mov Ax, word ptr Y1 + 2
                CWD
                Push Dx
                Push Ax
               { Push HiInteger( X2 ) on stack }
                Mov Ax, word ptr X2 + 2
                CWD
                Push Dx
                Push Ax
               { Push HiInteger( Y2 ) on stack }
                Mov Ax, word ptr Y2 + 2
                CWD
                Push Dx
                Push Ax
               { Find index into image and push Data[ index ] on stack }
                Mov Bx, word ptr Width
                Mov Ax, word ptr My_I + 2
                IMul Bx
                LEs Di, Data
                Add Di, Ax
                Push Es
                Push Di
               { Push Width on stack }
                Push Bx
                Push word ptr Self + 2
                Push word ptr Self
                Call Image_Type.Internal_Fill_Line
               { Index the starting points by respective deltas }
               { My_I := My_I + Delta_I }
                Mov Ax, word ptr Delta_I
                Add word ptr My_I, Ax
                Mov Ax, word ptr Delta_I + 2
                AdC word ptr My_I + 2, Ax
               { X1 := X1 + Delta_X1 }
                Mov Ax, word ptr Delta_X1
                Add word ptr X1, Ax
                Mov Ax, word ptr Delta_X1 + 2
                AdC word ptr X1 + 2, Ax
               { Y1 := Y1 + Delta_Y1 }
                Mov Ax, word ptr Delta_Y1
                Add word ptr Y1, Ax
                Mov Ax, word ptr Delta_Y1 + 2
                AdC word ptr Y1 + 2, Ax
               { X2 := X2 + Delta_X2 }
                Mov Ax, word ptr Delta_X2
                Add word ptr X2, Ax
                Mov Ax, word ptr Delta_X2 + 2
                AdC word ptr X2 + 2, Ax
               { Y2 := Y2 + Delta_Y2 }
                Mov Ax, word ptr Delta_Y2
                Add word ptr Y2, Ax
                Mov Ax, word ptr Delta_Y2 + 2
                AdC word ptr Y2 + 2, Ax
               { End of loop }
                Dec Indexer
                JG @Repeat1_Loop
                @Done:
              End;
             {$Else}
             { Set index values to starting points converted to fixed point }
              My_I := 0;
              X1 := X1 shl 16;
              Y1 := Y1 shl 16;
              X2 := X2 shl 16;
              Y2 := Y2 shl 16;
              For Indexer := 1 to Maximum1 do
                Begin
                 { Find index into image }
                 {$IfDef AMD64}
                  Asm
                   { Hold := Succ( HiInteger( My_I ) * Width ) }
{$IfDef Old}
                    Mov EAx, My_I
                    Mov EDx, Width
                    SAR EAx, 16
                    Mul EDx
{$Else}
                    MovSX RAx, word ptr My_I[ 2 ]
                    Mul Width
{$EndIf}
                    Inc EAx
                    Mov Hold, EAx
                  End [ 'RAx', 'RDx' ];
                 {$Else}
                  Hold := Succ( HiInteger( My_I ) * Width );
                 {$EndIf} {AMD64}
                 { Draw the image }
                  Internal_Fill_Line( HiInteger( X1 ), HiInteger( Y1 ), HiInteger( X2 ), HiInteger( Y2 ),
                                      My_Data[ Hold ], Width );
                 { Index the starting points by respective deltas }
                 {$IfDef AMD64}
                  Asm
                   { My_I := My_I + Delta_I }
                    Mov EAx, Delta_I
                    Add My_I, EAx
                   { X1 := X1 + Delta_X1 }
                    Mov EBx, Delta_X1
                    Add X1, EBx
                   { Y1 := Y1 + Delta_Y1 }
                    Mov EAx, Delta_Y1
                    Add Y1, EAx
                   { X2 := X2 + Delta_X2 }
                    Mov EBx, Delta_X2
                    Add X2, EBx
                   { Y2 := Y2 + Delta_Y2 }
                    Mov EAx, Delta_Y2
                    Add Y2, EAx
                  End [ 'RAx', 'RBx' ];
                 {$Else}
                  My_I := My_I + Delta_I;
                  X1 := X1 + Delta_X1;
                  Y1 := Y1 + Delta_Y1;
                  X2 := X2 + Delta_X2;
                  Y2 := Y2 + Delta_Y2;
                 {$EndIf} {AMD64}
                End;
             {$EndIf} {Intel16}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Image forward fill down.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Forward_Fill_Down( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                  X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( X );
                  Line_Calculate_Plus( Y, D, B, T )
                End;
            End
          else
            Begin
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        My_T,
        Change,
        My_Index: LongInt;
      Asm
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov My_T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip1
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip1:
        Pop EDx
       { Adjust the source }
        Mov EAx, Change
       { Adjust X }
        Inc dword ptr X
        Add My_Index, EAx
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Inc dword ptr Y
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov My_T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip2
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip2:
        Pop EDx
       { Adjust the change }
        Mov EAx, Change
       { Adjust Y }
        Inc dword ptr Y
        Add My_Index, EAx
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Inc dword ptr X
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              Asm
                Push EAx
                Push EDx
               { Change := ( LongInt( Y_Amount ) shl 16 ) div A }
                Mov EAx, Y_Amount
                SAL EAx, 16
                CDQ
                Div A
                Mov Change, EAx
                Pop EDx
                Pop EAx
              End;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Inc( X ) }
                    Inc X
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + B }
                    Mov EAx, B
                    Jmp @Done
                   {else}
                    @Skip:
                   { Inc( Y ) }
                    Inc Y
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End
          else
            Begin
              Asm
                Push EAx
                Push EDx
               { Change := ( LongInt( Y_Amount ) shl 16 ) div B }
                Mov EAx, Y_Amount
                SAL EAx, 16
                CDQ
                Div B
                Mov Change, EAx
                Pop EDx
                Pop EAx
              End;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Inc( Y ) }
                    Inc Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   {else}
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( X );
                  Line_Calculate_Plus( Y, D, B, T )
                End;
            End
          else
            Begin
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Image forward fill up.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Forward_Fill_Up( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( X );
                  Line_Calculate_Minus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        My_T,
        Change,
        My_Index: LongInt;
      Asm
       { Set My_Index }
        Mov My_Index, 0
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov My_T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip1
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip1:
        Pop EDx
       { Adjust the source }
        Mov EAx, Change
       { Adjust X }
        Inc dword ptr X
        Add My_Index, EAx
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Dec dword ptr Y
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov My_T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip2
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip2:
        Pop EDx
       { Adjust the change }
        Mov EAx, Change
       { Adjust Y }
        Dec dword ptr Y
        Add My_Index, EAx
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Inc dword ptr X
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Inc( X ) }
                    Inc X
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + B }
                    Mov EAx, B
                    Jmp @Done
                   {else}
                    @Skip:
                   { Dec( Y ) }
                    Dec Y
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Dec( Y ) }
                    Dec Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   {else}
                    @Skip:
                   { Inc( X ) }
                    Inc X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Image_Forward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( X );
                  Line_Calculate_Minus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Image backward fill down.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Backward_Fill_Down( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                   X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( X );
                  Line_Calculate_Plus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        My_T,
        Change,
        My_Index: LongInt;
      Asm
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
       { Set My_Index }
        Mov My_Index, 0
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov My_T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip1
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip1:
        Pop EDx
       { Adjust the source }
        Mov EAx, Change
       { Adjust X }
        Dec dword ptr X
        Add My_Index, EAx
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Inc dword ptr Y
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov My_T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip2
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip2:
        Pop EDx
       { Adjust the change }
        Mov EAx, Change
       { Adjust Y }
        Inc dword ptr Y
        Add My_Index, EAx
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Dec dword ptr X
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Dec( X ) }
                    Dec X
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + B }
                    Mov EAx, B
                    Jmp @Done
                   {else}
                    @Skip:
                   { Inc( Y ) }
                    Inc Y
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Inc( Y ) }
                    Inc Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   {else}
                    @Skip:
                   { Dec( X ) }
                    Dec X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( X );
                  Line_Calculate_Plus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Inc( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Image backward fill up.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Backward_Fill_Up( X, Y, A, B, D_A, D_B: LongInt; Var Colors: BImage_Type;
                                                 X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
     {$IfNDef Optimize}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( X );
                  Line_Calculate_Minus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        My_T,
        Change,
        My_Index: LongInt;
      Asm
       { Compare A and B }
        Mov EAx, A
        Mov EBx, B
       { Set My_Index }
        Mov My_Index, 0
        Cmp EAx, EBx
        JLE !Part2
       { B is greater than A, so do precalculations }
        Sub EBx, EAx
        Mov EDx, B
        SAR EAx, 1
        Mov My_T, EBx
        Sub EDx, EAx
       { Get ready for the loop }
        Mov ECx, A
        Inc ECx
        JLE !Out
       { Calculate the change for the source }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop1:
       { Calculate source offset }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip1
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip1:
        Pop EDx
       { Adjust the source }
        Mov EAx, Change
       { Adjust X }
        Dec dword ptr X
        Add My_Index, EAx
       { If D < 0 then do add }
        Cmp EDx, 0
        JGE !Over1
        Add EDx, B
        Loop !Big_Loop1
        Jmp !Out
       { else do offset calculation }
        !Over1:
       { Adjust Y }
        Dec dword ptr Y
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop1
        Jmp !Out
       { Here, A is greater then B }
        !Part2:
       { do precalculations }
        Sub EAx, EBx
        Mov EDx, A
        SAR EBx, 1
        Mov My_T, EAx
        Sub EDx, EBx
       { Set up things for the loop }
        Mov ECx, B
        Inc ECx
        JLE !Out
       { Precalculate the change information }
        Mov EAx, Y_Amount
        Push EDx
        SAL EAx, 16
        CDQ
        Div ECx
        Mov Change, EAx
        Pop EDx
       { Start the loop }
        ClD
        !Big_Loop2:
       { Calculate the source location }
        Mov EAx, My_Index
        Push EDx
        SAR EAx, 16
        Cmp EAx, Y_Amount
        JGE !Skip2
        IMul dword ptr X_Amount
        Mov ESi, Colors
        Add ESi, EAx
       { Draw the line }
        Push ECx
        Push dword ptr X
        Push dword ptr Y
        Push dword ptr D_A
        Push dword ptr D_B
        Push ESi
        Push dword ptr X_Amount
        Push dword ptr Self
        LEA EDi, Pass
        CallN32 [ EDi ]
        Pop ECx
        !Skip2:
        Pop EDx
       { Adjust the change }
        Mov EAx, Change
       { Adjust Y }
        Dec dword ptr Y
        Add My_Index, EAx
       { Skip if D is positive }
        Cmp EDx, 0
        JGE !Over2
       { Adjust D and repeat loop }
        Add EDx, A
        Loop !Big_Loop2
        Jmp !Out
       { otherwise }
        !Over2:
       { Adjust X }
        Dec dword ptr X
       { Adjust D }
        Add EDx, My_T
       { Repeat the loop }
        Loop !Big_Loop2
        !Out:
      End;
     {$Else}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Dec( X ) }
                    Dec X
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + B }
                    Mov EAx, B
                    Jmp @Done
                   {else}
                    @Skip:
                   { Dec( Y ) }
                    Dec Y
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Asm
                    Push EAx
                   { Inc( My_Index, Change ) }
                    Mov EAx, Change
                    Add My_Index, EAx
                   { Dec( Y ) }
                    Dec Y
                   { If D < 0 then }
                    Cmp D, 0
                    JGE @Skip
                   { D := D + A }
                    Mov EAx, A
                    Jmp @Done
                   {else}
                    @Skip:
                   { Dec( X ) }
                    Dec X
                   { D := D + T }
                    Mov EAx, T
                    @Done:
                    Add D, EAx
                    Pop EAx
                  End;
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'Image_Type.Image_Backward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Index := 0;
        If A > B
          then
            Begin
              If A = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, A range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( X );
                  Line_Calculate_Minus( Y, D, B, T );
                End;
            End
          else
            Begin
              If B = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, B range check error' );
                   {$EndIf}
                    Exit;
                  End;
              Change := ( LongInt( Y_Amount ) shl 16 ) div B;
              Prepare_For_Line( T, D, B, A );
              For I := 0 to B do
                Begin
                  Hold := My_Index shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, D_A, D_B, Colors[ Where ], X_Amount, @Self );
                  Inc( My_Index, Change );
                  Dec( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal draw ellipse.

    This procedure draws an ellipse on the image
    area with the given color around the given
    point.

*************************************************)

    Procedure Image_Type.Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius, Color: LongInt );

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Image_Type.Internal_Draw_Ellipse.Small';
        Var
          T: TType;
          D: DType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Internal_Plot_Pixel( CxPlus, CyPlus, Color );
              Internal_Plot_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Plot_Pixel( CxPlus, CyMinus, Color );
                    Internal_Plot_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Plot_Pixel( CxPlus, CyPlus, Color );
            Internal_Plot_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Plot_Pixel( CxMinus, CyPlus, Color );
                  Internal_Plot_Pixel( CxMinus, CyMinus, Color );
                End;
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger ellipse but is slower *)
      Procedure Large;
        Const
          Title = 'Image_Type.Internal_Draw_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := Cx + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Internal_Plot_Pixel( CxPlus, CyPlus, Color );
              Internal_Plot_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Plot_Pixel( CxPlus, CyMinus, Color );
                    Internal_Plot_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Plot_Pixel( CxPlus, CyPlus, Color );
            Internal_Plot_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Plot_Pixel( CxMinus, CyPlus, Color );
                  Internal_Plot_Pixel( CxMinus, CyMinus, Color );
                End;
            Circle_Calculate2X( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Image_Type.Internal_Draw_Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-dimensional ellipse.

    This procedure draws an ellipse on the image area with
    the given color around the given point taking into
    account the z-buffer and depths.


***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Ellipse( CX, CY, CZ, X_Radius, Y_Radius, Color: LongInt );

     (* This sub-procedure draws a small ellipse *)
      Procedure Small;
        Const
          Title = 'Image_Type.Internal_Draw_3D_Ellipse.Small';
        Var
          T: TType;
          D: DType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Internal_Plot_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              Internal_Plot_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Plot_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    Internal_Plot_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Plot_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            Internal_Plot_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Plot_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  Internal_Plot_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                End;
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger ellipse but is slower *)
      Procedure Large;
        Const
          Title = 'Image_Type.Internal_Draw_3D_Ellipse.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              Internal_Plot_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              Internal_Plot_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Plot_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    Internal_Plot_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Plot_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            Internal_Plot_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Plot_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  Internal_Plot_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                End;
            Circle_Calculate2X( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Image_Type.Internal_Draw_3D_Ellipse';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal skew put image.

    This procedure puts the new image across the
    old one along the given points.  please note
    that this is not perspective corrected.

*************************************************)

    Procedure Image_Type.Internal_Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: Integer_Type; Var New_Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Skew_Put_Image';
      Var
        Top_X,
        Top_Y,
        Side_X,
        Side_Y: Integer_Type;
        Pass: Pass_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Top_X := X1 - X2;
        Top_Y := Y1 - Y2;
        Side_X := X3 - X1;
        Side_Y := Y3 - Y1;
       {$IfDef SpeedPascal}
        If Top_X > 0
          then
            If Top_Y > 0
              then
                Pass := Pass_Type( Line_Backward_Fill_Down )
              else
                If Top_Y < 0
                  then
                    Begin
                      Top_Y := -Top_Y;
                      Pass := Pass_Type( Line_Backward_Fill_Up )
                    End
                  else
                    Pass := Pass_Type( Line_Backward_Fill_Across )
          else
            Begin
              Top_X := -Top_X;
              If Top_Y > 0
                then
                  Pass := Pass_Type( Line_Forward_Fill_Down )
                else
                  If Top_Y < 0
                    then
                      Begin
                        Top_Y := -Top_Y;
                        Pass := Pass_Type( Line_Forward_Fill_Up )
                      End
                    else
                      Pass := Pass_Type( Line_Forward_Fill_Across )
            End;
       {$Else}
       {$IfDef FreePascal}
        If Top_X > 0
          then
            If Top_Y > 0
              then
                Pass := @My_Line_Backward_Fill_Down
              else
                If Top_Y < 0
                  then
                    Begin
                      Top_Y := -Top_Y;
                      Pass := @My_Line_Backward_Fill_Up
                    End
                  else
                    Pass := @My_Line_Backward_Fill_Across
          else
            Begin
              Top_X := -Top_X;
              If Top_Y > 0
                then
                  Pass := @My_Line_Forward_Fill_Down
                else
                  If Top_Y < 0
                    then
                      Begin
                        Top_Y := -Top_Y;
                        Pass := @My_Line_Forward_Fill_Up
                      End
                    else
                      Pass := @My_Line_Forward_Fill_Across
            End;
       {$Else}
        If Top_X > 0
          then
            If Top_Y > 0
              then
                Pass := My_Line_Backward_Fill_Down
              else
                If Top_Y < 0
                  then
                    Begin
                      Top_Y := -Top_Y;
                      Pass := My_Line_Backward_Fill_Up
                    End
                  else
                    Pass := My_Line_Backward_Fill_Across
          else
            Begin
              Top_X := -Top_X;
              If Top_Y > 0
                then
                  Pass := My_Line_Forward_Fill_Down
                else
                  If Top_Y < 0
                    then
                      Begin
                        Top_Y := -Top_Y;
                        Pass := My_Line_Forward_Fill_Up
                      End
                    else
                      Pass := My_Line_Forward_Fill_Across
            End;
       {$EndIf} {FP}
       {$EndIf} {SP}
        If Side_X > 0
          then
            If Side_Y > 0
              then
                Image_Forward_Fill_Down( X1, Y1, Side_X, Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                         New_Image.X_Area, New_Image.Y_Area, Pass )
              else
                Image_Forward_Fill_Up( X1, Y1, Side_X, -Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                       New_Image.X_Area, New_Image.Y_Area, Pass )
          else
            If Side_Y > 0
              then
                Image_Backward_Fill_Down( X1, Y1, -Side_X, Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                          New_Image.X_Area, New_Image.Y_Area, Pass )
              else
                Image_Backward_Fill_Up( X1, Y1, -Side_X, -Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                        New_Image.X_Area, New_Image.Y_Area, Pass );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal rotate put image.

    This procedure puts the new image across the
    image area with the upper right corner at the
    given point location but rotated around it at
    the specified degree.

*************************************************)

    Procedure Image_Type.Internal_Rotate_Put_Image( X, Y, Rotation: LongInt; Var New_Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Rotate_Put_Image';
      Var
        Top_X,
        Top_Y,
        Side_X,
        Side_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Top_X := New_Image.X_Area;
        Top_Y := 0;
        Side_X := 0;
        Side_Y := New_Image.Y_Area;
        Roll_Point( Top_X, Top_Y, Rotation );
        Roll_Point( Side_X, Side_Y, Rotation );
       {$IfDef SpeedPascal}
        If Side_X > 0
          then
            If Side_Y > 0
              then
                Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                         New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Forward_Fill_Up ) )
              else
                Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                       New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Backward_Fill_Up ) )
          else
            If Side_X < 0
              then
                If Side_Y > 0
                  then
                    Image_Backward_Fill_Down( X, Y, -Side_X, Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                              New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Forward_Fill_Down ) )
                  else
                    Image_Backward_Fill_Up( X, Y, -Side_X, -Side_Y, -Top_X, Top_Y, New_Image.Image_Area^,
                                            New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Backward_Fill_Down ) )
              else
                If Side_Y > 0
                  then
                    Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                             New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Forward_Fill_Across ) )
                  else
                    Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                           New_Image.X_Area, New_Image.Y_Area, Pass_Type( Line_Backward_Fill_Across ) );
       {$Else}
       {$IfDef FreePascal}
        If Side_X > 0
          then
            If Side_Y > 0
              then
                Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                         New_Image.X_Area, New_Image.Y_Area, @My_Line_Forward_Fill_Up )
              else
                Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                       New_Image.X_Area, New_Image.Y_Area, @My_Line_Backward_Fill_Up )
          else
            If Side_X < 0
              then
                If Side_Y > 0
                  then
                    Image_Backward_Fill_Down( X, Y, -Side_X, Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                              New_Image.X_Area, New_Image.Y_Area, @My_Line_Forward_Fill_Down )
                  else
                    Image_Backward_Fill_Up( X, Y, -Side_X, -Side_Y, -Top_X, Top_Y, New_Image.Image_Area^,
                                            New_Image.X_Area, New_Image.Y_Area, @My_Line_Backward_Fill_Down )
              else
                If Side_Y > 0
                  then
                    Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                             New_Image.X_Area, New_Image.Y_Area, @My_Line_Forward_Fill_Across )
                  else
                    Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                           New_Image.X_Area, New_Image.Y_Area, @My_Line_Backward_Fill_Across );
       {$Else}
        If Side_X > 0
          then
            If Side_Y > 0
              then
                Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                         New_Image.X_Area, New_Image.Y_Area, My_Line_Forward_Fill_Up )
              else
                Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                       New_Image.X_Area, New_Image.Y_Area, My_Line_Backward_Fill_Up )
          else
            If Side_X < 0
              then
                If Side_Y > 0
                  then
                    Image_Backward_Fill_Down( X, Y, -Side_X, Side_Y, Top_X, Top_Y, New_Image.Image_Area^,
                                              New_Image.X_Area, New_Image.Y_Area, My_Line_Forward_Fill_Down )
                  else
                    Image_Backward_Fill_Up( X, Y, -Side_X, -Side_Y, -Top_X, Top_Y, New_Image.Image_Area^,
                                            New_Image.X_Area, New_Image.Y_Area, My_Line_Backward_Fill_Down )
              else
                If Side_Y > 0
                  then
                    Image_Forward_Fill_Down( X, Y, Side_X, Side_Y, Top_X, -Top_Y, New_Image.Image_Area^,
                                             New_Image.X_Area, New_Image.Y_Area, My_Line_Forward_Fill_Across )
                  else
                    Image_Forward_Fill_Up( X, Y, Side_X, -Side_Y, -Top_X, -Top_Y, New_Image.Image_Area^,
                                           New_Image.X_Area, New_Image.Y_Area, My_Line_Backward_Fill_Across );
       {$EndIf} {FP}
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal fill image.

    This procedure fills the image with the
    specified color.

*************************************************)

    Procedure Image_Type.Internal_Fill_Image( Color: LongInt );
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image starting' );
       {$EndIf}
       {$IfNDef Optimize}
        For Indexer := 1 to ( X_Area * Y_Area ) do
          Image_Area^[ Indexer ] := Color;
       {$Else}
        Indexer := X_Area * Y_Area;
        FillChar( Image_Area^, Indexer, Char( Color ) );
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Image type - internal get pixel.

    This function attemtps to get the pixel color
    out of the image at the specified location.
    It returns the clear value if it can't.

*************************************************)

    Function Image_Type.Internal_Get_Pixel( Column, Row: LongInt ): LongInt;
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Get_Pixel starting' );
       {$EndIf}
        Hold := Get_Offset( Column, Row );
        If Hold <> Biggest_Integer
          then
            Internal_Get_Pixel := Image_Area^[ Hold ]
          else
            Internal_Get_Pixel := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Get_Pixel finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw ellipical arc.

    This procedure draws part of an ellipse around the given
    coordinates but only the parts within the given degrees.

***********************************************************)

    Procedure Image_Type.Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius, Y_Radius, Color: LongInt );
      Var
        Quad1_End,
        Quad2_End,
        Quad3_End,
        Quad4_End,
        Quad1_Start,
        Quad2_Start,
        Quad3_Start,
        Quad4_Start: Integer_Type;
        Quad1,
        Quad2,
        Quad3,
        Quad4: Byte;

     (* This sub-procedure draws a smaller arc *)
      Procedure Small;
        Const
          Title = 'Image_Type.Internal_Draw_Ellipical_Arc.Small';
        Var
          T: TType;
          D: DType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Internal_Put_Pixel( CxPlus, CyPlus, Color );
              If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                then
                  Internal_Put_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Internal_Put_Pixel( CxPlus, CyMinus, Color );
                    If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                      then
                        Internal_Put_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
              then
                Internal_Put_Pixel( CxPlus, CyPlus, Color );
            If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
              then
                Internal_Put_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Internal_Put_Pixel( CxMinus, CyPlus, Color );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Internal_Put_Pixel( CxMinus, CyMinus, Color );
                End;
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger arc, but is slower *)
      Procedure Large;
        Const
          Title = 'Image_Type.Internal_Draw_Ellipical_Arc.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Internal_Put_Pixel( CxPlus, CyPlus, Color );
              If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                then
                  Internal_Put_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Internal_Put_Pixel( CxPlus, CyMinus, Color );
                    If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                      then
                        Internal_Put_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
              then
                Internal_Put_Pixel( CxPlus, CyPlus, Color );
            If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
              then
                Internal_Put_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Internal_Put_Pixel( CxMinus, CyPlus, Color );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Internal_Put_Pixel( CxMinus, CyMinus, Color );
                End;
            Circle_Calculate2X( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Image_Type.Internal_Draw_Ellipical_Arc';
      Var
        Arc_Coordinate: Arc_Coordinates_Type;
        Value: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Arc_Coordinate.Start;
        While Start_Angle > 360 do
          Dec( Start_Angle, 360 );
        While End_Angle > 360 do
          Dec( End_Angle, 360 );
        If End_Angle < Start_Angle
          then
            Inc( End_Angle, 360 );
        Arc_Coordinate.Center_X_Coordinate := CX;
        Arc_Coordinate.Center_Y_Coordinate := CY;
        Value := Start_Angle * ( Pi / 180.0 );
        Arc_Coordinate.Start_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
        Arc_Coordinate.Start_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
        Value := End_Angle * ( Pi / 180.0 );
        Arc_Coordinate.Finish_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
        Arc_Coordinate.Finish_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
        Quad1_Start := 0;
        Quad1_End := Y_Radius;
        Quad2_Start := Y_Radius;
        Quad2_End := 0;
        Quad3_Start := 0;
        Quad3_End := -Y_Radius;
        Quad4_Start := -Y_Radius;
        Quad4_End := 0;
        Quad1 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 0, 90, Quad1_Start, Quad1_End );
        Quad2 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 90, 180, Quad2_Start, Quad2_End );
        Quad3 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 180, 270, Quad3_Start, Quad3_End );
        Quad4 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 270, 360, Quad4_Start, Quad4_End );
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
        Inc( Arc_Coordinate.Start_X_Coordinate, CX );
        Inc( Arc_Coordinate.Start_Y_Coordinate, CY );
        Inc( Arc_Coordinate.Finish_X_Coordinate, CX );
        Inc( Arc_Coordinate.Finish_Y_Coordinate, CY );
        Arc_Coordinate.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-dimensional elliptical arc.

    This procedure draws part of an ellipse around the given
    coordinates but only the parts within the given degrees
    and taking into account the depths stored in the
    z-buffer.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Elliptical_Arc( CX, CY, CZ, Start_Angle, End_Angle,
                                                          X_Radius, Y_Radius, Color: LongInt );
      Var
        Quad1_End,
        Quad2_End,
        Quad3_End,
        Quad4_End,
        Quad1_Start,
        Quad2_Start,
        Quad3_Start,
        Quad4_Start: Integer_Type;
        Quad1,
        Quad2,
        Quad3,
        Quad4: Byte;

     (* This sub-procedure draws a smallar arc *)
      Procedure Small;
        Const
          Title = 'Image_Type.Internal_Draw_3D_Elliptical_Arc.Small';
        Var
          T: TType;
          D: DType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                then
                  Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                      then
                        Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
              then
                Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
              then
                Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                End;
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a larger arc but is slower *)
      Procedure Large;
        Const
          Title = 'Image_Type.Internal_Draw_3D_Elliptical_Arc.Large';
        Var
          T: TXType;
          D: DXType;
          X,
          Y,
          CxPlus,
          CyPlus,
          CxMinus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
          While D[ 2 ] < 0 do
            Begin
              CxPlus := CX + X;
              CxMinus := Cx - X;
              CyPlus := Cy + Y;
              CyMinus := Cy - Y;
              If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
                then
                  Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                then
                  Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
                      then
                        Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                      then
                        Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            If ( Quad4 = 2 ) or ( ( Quad4 = 1 ) and Between( Quad4_End, Y, Quad4_Start ) )
              then
                Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            If ( Quad1 = 2 ) or ( ( Quad1 = 1 ) and Between( Quad1_End, -Y, Quad1_Start ) )
              then
                Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  If ( Quad3 = 2 ) or ( ( Quad3 = 1 ) and Between( Quad3_Start, Y, Quad3_End ) )
                    then
                      Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  If ( Quad2 = 2 ) or ( ( Quad2 = 1 ) and Between( Quad2_Start, -Y, Quad2_End ) )
                    then
                      Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                End;
            Circle_Calculate2X( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Image_Type.Internal_Draw_3D_Elliptical_Arc';
      Var
        Arc_Coordinate: Arc_Coordinates_Type;
        Value: Real_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Arc_Coordinate.Start;
       { Adjust the parameters }
        While Start_Angle > 360 do
          Dec( Start_Angle, 360 );
        While End_Angle > 360 do
          Dec( End_Angle, 360 );
        If End_Angle < Start_Angle
          then
            Inc( End_Angle, 360 );
       { Perform the calculations }
        Arc_Coordinate.Center_X_Coordinate := CX;
        Arc_Coordinate.Center_Y_Coordinate := CY;
        Value := Start_Angle * ( Pi / 180.0 );
        Arc_Coordinate.Start_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
        Arc_Coordinate.Start_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
        Value := End_Angle * ( Pi / 180.0 );
        Arc_Coordinate.Finish_X_Coordinate := Trunc( X_Radius * Cos( Value ) );
        Arc_Coordinate.Finish_Y_Coordinate := -Trunc( Y_Radius * Sin( Value ) );
        Quad1_Start := 0;
        Quad1_End := Y_Radius;
        Quad2_Start := Y_Radius;
        Quad2_End := 0;
        Quad3_Start := 0;
        Quad3_End := -Y_Radius;
        Quad4_Start := -Y_Radius;
        Quad4_End := 0;
        Quad1 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 0, 90, Quad1_Start, Quad1_End );
        Quad2 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 90, 180, Quad2_Start, Quad2_End );
        Quad3 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 180, 270, Quad3_Start, Quad3_End );
        Quad4 := Arc_Coordinate.Which_Quad( Start_Angle, End_Angle, 270, 360, Quad4_Start, Quad4_End );
       { Draw the arc }
        If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
          then
            Small
          else
            Large;
       { Clean up }
        Inc( Arc_Coordinate.Start_X_Coordinate, CX );
        Inc( Arc_Coordinate.Start_Y_Coordinate, CY );
        Inc( Arc_Coordinate.Finish_X_Coordinate, CX );
        Inc( Arc_Coordinate.Finish_Y_Coordinate, CY );
        Arc_Coordinate.Finish;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw bezier spline.

    This procedure draws a bezier spline of the specified
    color across the image area from the first point to the
    second.

***********************************************************)

    Procedure Image_Type.Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y, Color: LongInt );
      Const
        Title = 'Image_Type.Internal_Draw_Bezier_Spline';
      Var
        A,
        B,
        C,
        D,
        Temp1,
        Temp2,
        Temp3,
        Temp4,
        Real_Time,
        Real_Time2,
        Quick_Time,
        Opposite_Time,
        Opposite_Time2: Real_Type;
        X,
        Y,
        OldX,
        OldY: LongInt;
        Time: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        OldX := E1_X;
        OldY := E1_Y;
        Quick_Time := 1.0 / Bezier_Spline_Time_Limit;
        Real_Time := Quick_Time;
        For Time := 1 to Bezier_Spline_Time_Limit do
          Begin
            Real_Time := Real_Time + Quick_Time;
            Real_Time2 := Real_Time * Real_Time;
            Opposite_Time := 1.0 - Real_Time;
            Opposite_Time2 := Opposite_Time * Opposite_Time;
            A := Opposite_Time * Opposite_Time2;
            B := 3.0 * Real_Time * Opposite_Time2;
            C := 3.0 * Real_Time2 * Opposite_Time;
            D := Real_Time2 * Real_Time;
           {$IfDef Normal}
            X := Trunc( ( A * E1_X ) + ( B * C1_X ) + ( C * C2_X ) + ( D * E2_X ) );
            Y := Trunc( ( A * E1_Y ) + ( B * C1_Y ) + ( C * C2_Y ) + ( D * E2_Y ) );
           {$Else}
            Temp1 := E1_X;
            Temp2 := C1_X;
            Temp3 := C2_X;
            Temp4 := E2_X;
            X := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
            Temp1 := E1_Y;
            Temp2 := C1_Y;
            Temp3 := C2_Y;
            Temp4 := E2_Y;
            Y := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
           {$EndIf}
            Internal_Draw_Line( OldX, OldY, X, Y, Color );
            OldX := X;
            OldY := Y;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-dimensional bezier spline.

    This procedure draws a bezier spline across the image
    with the given color taking the Z-buffer depth values
    into account.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                         C2_X, C2_Y, Depth, Color: LongInt );
      Const
        Title = 'Image_Type.Internal_Draw_3D_Bezier_Spline';
      Var
        A,
        B,
        C,
        D,
        Temp1,
        Temp2,
        Temp3,
        Temp4,
        Real_Time,
        Real_Time2,
        Quick_Time,
        Opposite_Time,
        Opposite_Time2: Real_Type;
        X,
        Y,
        OldX,
        OldY: LongInt;
        Time: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        OldX := E1_X;
        OldY := E1_Y;
        Quick_Time := 1.0 / Bezier_Spline_Time_Limit;
        Real_Time := Quick_Time;
        For Time := 1 to Bezier_Spline_Time_Limit do
          Begin
            Real_Time := Real_Time + Quick_Time;
            Real_Time2 := Real_Time * Real_Time;
            Opposite_Time := 1.0 - Real_Time;
            Opposite_Time2 := Opposite_Time * Opposite_Time;
            A := Opposite_Time * Opposite_Time2;
            B := 3.0 * Real_Time * Opposite_Time2;
            C := 3.0 * Real_Time2 * Opposite_Time;
            D := Real_Time2 * Real_Time;
           {$IfDef Normal}
            X := Trunc( ( A * E1_X ) + ( B * C1_X ) + ( C * C2_X ) + ( D * E2_X ) );
            Y := Trunc( ( A * E1_Y ) + ( B * C1_Y ) + ( C * C2_Y ) + ( D * E2_Y ) );
           {$Else}
            Temp1 := E1_X;
            Temp2 := C1_X;
            Temp3 := C2_X;
            Temp4 := E2_X;
            X := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
            Temp1 := E1_Y;
            Temp2 := C1_Y;
            Temp3 := C2_Y;
            Temp4 := E2_Y;
            Y := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
           {$EndIf}
            Internal_Draw_3D_Line( OldX, OldY, Depth, X, Y, Depth, Color );
            OldX := X;
            OldY := Y;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal put image.

    This procedure takes the given image and
    copies it into the other at the specified
    location.

*************************************************)

    Procedure Image_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Put_Image';
      Var
        X,
        Y,
       {$IfDef Optimize}
        Hold,
       {$EndIf}
        Amount,
        Length,
        My_Offset,
        Image_Offset: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X := 1;
        Y := 1;
        If ( Left <= X_Area ) and ( Top <= Y_Area )
          then
            Begin
              Length := Image.X_Area;
              Amount := Succ( X_Area - Left );
             {$IfDef Optimize}
              If Left < 1
                then
                  Begin
                    Hold := 1 - Left;
                    Inc( X, Hold );
                    Dec( Length, Hold );
                    Dec( Amount, Hold );
                    Left := 1;
                  End;
              If Top < 1
                then
                  Begin
                    Inc( Y, 1 - Top );
                    Top := 1;
                  End;
             {$Else}
              While Left < 1 do
                Begin
                  Inc( X );
                  Inc( Left );
                  Dec( Length );
                  Dec( Amount );
                End;
              While Top < 1 do
                Begin
                  Inc( Y );
                  Inc( Top );
                End;
             {$EndIf}
              If ( Amount > 0 ) and ( Length > 0 )
                then
                  Begin
                    If Length < Amount
                      then
                        Amount := Length;
                    My_Offset := Get_Offset( Left, Top );
                    Image_Offset := Image.Get_Offset( X, Y );
                    If ( Image_Offset < Biggest_Integer ) and ( My_Offset < Biggest_Integer )
                      then
                        Blitz_Insert( Y, Image.Y_Area, Amount, Image_Offset, My_Offset, Image.X_Area,
                                      X_Area, Top, Y_Area, Image.Image_Area^, Image_Area^ );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal exchange image.

    This procedure takes the given image and
    exchanges the pixels with those of the other
    at the specified location.  Taking care to
    ignore the clear pixels.

*************************************************)

    Procedure Image_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type; Var Data: Blitz_Exchange_Record );
      Const
        Title = 'Image_Type.Internal_Exchange_Image';
      Var
        X,
       {$IfDef Optimize}
        Hold,
       {$EndIf}
        Length: LongInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X := 1;
        Data.Start := 1;
        If ( Left <= X_Area ) and ( Top <= Y_Area )
          then
            Begin
              Length := Image.X_Area;
              Data.Amount := Succ( X_Area - Left );
             {$IfDef Optimize}
              If Left < 1
                then
                  Begin
                    Hold := 1 - Left;
                    Inc( X, Hold );
                    Dec( Length, Hold );
                    Dec( Data.Amount, Hold );
                    Left := 1;
                  End;
              If Top < 1
                then
                  Begin
                    Inc( Data.Start, 1 - Top );
                    Top := 1;
                  End;
             {$Else}
              While Left < 1 do
                Begin
                  Inc( X );
                  Inc( Left );
                  Dec( Length );
                  Dec( Data.Amount );
                End;
              While Top < 1 do
                Begin
                  Inc( Data.Start );
                  Inc( Top );
                End;
             {$EndIf}
              Data.New_Image_Pointer := @Image;
              Data.Image_Pointer := @Self;
              Data.Visible := ( Data.Amount > 0 ) and ( Length > 0 );
              If Data.Visible
                then
                  Begin
                    If Length < Data.Amount
                      then
                        Data.Amount := Length;
                    Data.Top := Top;
                    Data.Finish := Image.Y_Area;
                    Data.Size1 := Image.X_Area;
                    Data.Hold1 := Image.Get_Offset( X, Data.Start );
                    Data.Size2 := X_Area;
                    Data.Top_Limit := Y_Area;
                    Data.Hold2 := Get_Offset( Left, Top );
                    Okay := Data.Hold1 <> Biggest_Integer;
                    If Okay
                      then
                        Okay := Data.Hold2 <> Biggest_Integer;
                    If Okay
                      then
                        With Data do
                          Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Size1, Size2, Top, Top_Limit,
                                          New_Image_Pointer^.Image_Area^, Image_Pointer^.Image_Area^ );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal set image.

    This procedure takes the given image and
    copies it into the other at the specified
    location.  Taking care to leave the clear
    pixels alone.

*************************************************)

    Procedure Image_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Set_Image';
      Var
        X,
        Y,
       {$IfDef Optimize}
        Hold,
       {$EndIf}
        Amount,
        Length: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X := 1;
        Y := 1;
        If ( Left <= X_Area ) and ( Top <= Y_Area )
          then
            Begin
              Length := Image.X_Area;
              Amount := Succ( X_Area - Left );
             {$IfDef Optimize}
              If Left < 1
                then
                  Begin
                    Hold := 1 - Left;
                    Inc( X, Hold );
                    Dec( Length, Hold );
                    Dec( Amount, Hold );
                    Left := 1;
                  End;
              If Top < 1
                then
                  Begin
                    Inc( Y, 1 - Top );
                    Top := 1;
                  End;
             {$Else}
              While Left < 1 do
                Begin
                  Inc( X );
                  Inc( Left );
                  Dec( Length );
                  Dec( Amount );
                End;
              While Top < 1 do
                Begin
                  Inc( Y );
                  Inc( Top );
                End;
             {$EndIf}
              If ( Amount > 0 ) and ( Length > 0 )
                then
                  Begin
                    If Length < Amount
                      then
                        Amount := Length;
                    Dump_Insert( Y, Image.Y_Area, Amount, Image.Get_Offset( X, Y ), Get_Offset( Left, Top ),
                                 Image.X_Area, X_Area, Top, Y_Area, Image.Image_Area^, Image_Area^ );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal put 3-dimensional image.

    This procedure takes the given image and copies it into
    the other at the specified location taking into account
    the z-buffer depths.

***********************************************************)

    Procedure Image_Type.Internal_Put_3D_Image( Left, Top, Depth: LongInt; Var New_Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Put_3D_Image';
      Var
        X,
        Y,
       {$IfDef Optimize}
        Hold,
       {$EndIf}
        Amount,
        Length,
        Image_Offset,
        New_Image_Offset: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        X := 1;
        Y := 1;
        If ( Left <= X_Area ) and ( Top <= Y_Area )
          then
            Begin
              Length := New_Image.X_Area;
              Amount := Succ( X_Area - Left );
             {$IfDef Optimize}
              If Left < 1
                then
                  Begin
                    Hold := 1 - Left;
                    Inc( X, Hold );
                    Dec( Length, Hold );
                    Dec( Amount, Hold );
                    Left := 1;
                  End;
              If Top < 1
                then
                  Begin
                    Inc( Y, 1 - Top );
                    Top := 1;
                  End;
             {$Else}
              While Left < 1 do
                Begin
                  Inc( X );
                  Inc( Left );
                  Dec( Length );
                  Dec( Amount );
                End;
              While Top < 1 do
                Begin
                  Inc( Y );
                  Inc( Top );
                End;
             {$EndIf}
              If ( Amount > 0 ) and ( Length > 0 )
                then
                  Begin
                    If Length < Amount
                      then
                        Amount := Length;
                    Image_Offset := Get_Offset( Left, Top );
                    New_Image_Offset := New_Image.Get_Offset( X, Y );
                    If ( Image_Offset < Biggest_Integer ) and ( New_Image_Offset < Biggest_Integer )
                      then
                        Blitz_3D_Insert( Y, New_Image.Y_Area, Amount, New_Image_Offset, Image_Offset, New_Image.X_Area,
                                         X_Area, Top, Y_Area, New_Image.Image_Area^, Image_Area^, ZBuffer^, Depth );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal get image.

    This method is defined here for the benefit
    of the descendent objects.

*************************************************)

    Procedure Image_Type.Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Get_Image called' );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Put image.

    This function takes the given image
    and copies it into the other at the
    specified location.

***************************************)

    Function Image_Type.Put_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type;
      Const
        Title = 'Image_Type.Put_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the both structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
              Exit;
            End;
       { Put the image }
        Internal_Put_Image( Left, Top, Image );
       { Release the first image }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Put_Image := My_Result;
       { Release the second image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Set image.

    This function takes the given image
    and copies it into the other at the
    specified location taking care not
    to alter the clear pixels.

***************************************)

    Function Image_Type.Set_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type;
      Const
        Title = 'Image_Type.Set_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
              Exit;
            End;
       { Insert the image }
        Internal_Set_Image( Left, Top, Image );
       { Release the image }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Image := My_Result;
       { Release the source image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Image type - Put 3-dimensional image.

    This function takes the given image and copies
    it into the other at the specified location
    taking into account the z-buffer depths.

*************************************************)

    Function Image_Type.Put_3D_Image( Left, Top, Depth: LongInt; Var New_Image: Image_Type ): Integer_Type;
      Const
        Title = 'Image_Type.Put_3D_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( New_Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Put_3D_Image := My_Result;
              Exit;
            End;
       { Insert the image }
        Internal_Put_3D_Image( Left, Top, Depth, New_Image );
       { Release the image }
        My_Result := New_Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': New_Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': New_Image.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the result }
        Put_3D_Image := My_Result;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Put_3D_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Procedure:  Image type - Plot pixel.

    This procedure puts a pixel in the
    image at the specified location.  If
    out of bounds, it does nothing.

***************************************)

    Function Image_Type.Plot_Pixel( X, Y, Color: LongInt ): Integer_Type;
      Const
        Title = 'Image_Type.Plot_Pixel';
      Var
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
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Plot_Pixel := My_Result;
              Exit;
            End;
       { Insert the pixel }
        Internal_Plot_Pixel( X, Y, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Plot_Pixel := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Image type - Exchange image.

    This function takes the given image and
    exchanges the pixels with those of the other
    at the specified location.  Taking care to
    ignore the clear pixels.

*************************************************)

    Function Image_Type.Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): Integer_Type;
      Const
        Title = 'Image_Type.Exchange_Image';
      Var
        My_Result: Integer_Type;
        Data: Blitz_Exchange_Record;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
              Exit;
            End;
       { Exchange the image }
        Internal_Exchange_Image( Left, Top, Image, Data );
       { Release the image }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Exchange_Image := My_Result;
       { Release the base image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Push image.

    This function takes the given image
    and exchanges the pixels with those
    of the other at the specified
    location.  Taking care to ignore the
    clear pixels.  This function however
    records the data so that the results
    can be undone.  Useful for
    animation.

***************************************)

    Function Image_Type.Push_Image( Left, Top: LongInt; Var Image: Image_Type; Var Data: Blitz_Exchange_Record ): Integer_Type;
      Const
        Title = 'Image_Type.Push_Image';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Push_Image := My_Result;
              Exit;
            End;
       { Insert the image }
        Internal_Exchange_Image( Left, Top, Image, Data );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBase8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Push_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Pop image.

    This function undoes the exchange
    done with Push Image.

***************************************)

    Function Image_Type.Pop_Image( Var Data: Blitz_Exchange_Record ): Integer_Type;
      Const
        Title = 'Image_Type.Pop_Image';
      Var
        My_Result,
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Data do
          Begin
           { Lock the structure }
            My_Error_Code := Image_Pointer^.Reserve_Fast;
            If My_Error_Code <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Image_Pointer.Reserve_Fast error', My_Error_Code );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImgBase8.' + Title + ': Image_Pointer.Reserve_Fast error', My_Error_Code );
                 {$EndIf}
                  Pop_Image := My_Error_Code;
                  Exit;
                End;
           { Restore the image }
            If Visible
              then
                Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Size1, Size2, Top, Top_Limit,
                                New_Image_Pointer^.Image_Area^, Image_Pointer^.Image_Area^ );
           { Release the structure }
            My_Result := New_Image_Pointer^.Release_Fast;
           { Set the result code }
            Pop_Image := My_Result;
           { Release the structure }
            My_Error_Code := Image_Pointer^.Release_Fast;
            If My_Error_Code <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Image_Pointer.Release_Fast error', My_Error_Code );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImgBase8.' + Title + ': Image_Pointer.Release_Fast error', My_Error_Code );
                 {$EndIf}
                  Pop_Image := My_Error_Code;
                  Exit;
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgBase8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgBase8 initialized' );
   {$EndIf}
  End.


