(*****************************************************************************

  Image Base TrueColor
    Unit version 2.68

  This unit contains structual information defining the basic image class.

  Features:
    Defines the rudementary data structure for the image system.
    Some key routines are optimized in assembler for optimal performance.

  Limitations:

  Versions
    1.00 - Original version derived from ImgBase8.
    1.10 - Updated code to draw circles better and add transparency.
    1.20 - Updated code to support Free Pascal compiler.
    1.30 - Updated code to draw 3-dimensional lines more accurately
    1.40 - Updated code to use Trace unit and other enhancements.
    2.00 - Updated code to use thread based drawing, better for SMP.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.12 - Updated code for larger structures with 64 bit mode.
    2.20 - Updated code for Linux.
    2.21 - Fixed problem with Internal_Draw_3D_Line.
    2.22 - Enhanced code updates.
    2.30 - Updated code for memory recycling to improve speed.
    2.40 - Several updates for better performance.
    2.41 - Updated code to eliminate bug.
    2.50 - Updated code to remove thread code which offered little
           performance improvement.
    2.51 - Updated code for larger circles/arcs.
    2.52 - Updated code for tracing.
    2.53 - Updated code for consolidation.
    2.60 - Revised assembler for additional performance gains.
    2.61 - Various tweaks for faster performance.
    2.62 - Fixed bug in Speed Pascal code.
    2.63 - Various improvements and added Arm 32-bit assembler code.
    2.64 - Tweaked code for faster AMD-64 bit performance.
    2.65 - Added Arm 64-bit assembler code.
    2.66 - Optimized Arm 64-bit assembler code & fixed bug.
    2.67 - Optimized assembler code for faster performance.
    2.68 - More optimizations for speed.

  Authors:
    Paul Renaud - 2016-2025, 2003, 2002, 2000, 1999, 1996, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit ImgBaseT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgBase,
      ImgCoreT,
      MiscBase,
      Semaphor;

    Const
      Zero = 0;

     { This constant is used internally to eliminate errors }
      Image_Identifier = 169;

     { Defines flags use for starting an image }
      With_ZBuffer = 1;
      Seperate_Thread = 2;

     { Defined the value used to clear the Z_Buffer }
      Biggest_ZValue: ZBuffer_Element = 3.4E38;

     { Defines a blank pixel }
     {$IfDef SpeedPascal}
      Zero_Pixel: Image_Element = ( Blue: 0 );   { Speed Pascal/2 bug }
     {$Else}
      Zero_Pixel: Image_Element = ( Blue: 0; Green: 0; Red: 0; Alpha: 0 );
     {$EndIf}

    Type
     { Pointer to image array type }
      DImage_Type_Pointer = ^DImage_Type;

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
                     Image_Area: DImage_Type_Pointer;
                     ZBuffer: ZBuffer_Type_Pointer;
                     Constructor Start( Width, Height: Word; Flags: LongInt; Var My_Result: LongInt );
                     Constructor Start2( Var My_Result: LongInt );
                    {$IfDef FreePascal}
                     Destructor Finish; virtual;
                    {$Else}
                     Destructor Finish( Var My_Result: LongInt ); virtual;
                    {$EndIf}
                     Function  Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                     Procedure Internal_3D_Horizontal_Fill_Line( X, Y: LongInt; Z: ZBuffer_Element;
                                                                 Amount: LongInt; Var Data );
                     Procedure Internal_Clear_zBuffer;
                     Procedure Internal_Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt;
                                                               Depth: ZBuffer_Element; Color: Image_Element );
                     Procedure Internal_Draw_3D_Elliptical_Arc( CX, CY: LongInt; CZ: ZBuffer_Element; Start_Angle, End_Angle,
                                                                X_Radius, Y_Radius: LongInt; Color: Image_Element );
                     Procedure Internal_Draw_3D_Ellipse( CX, CY: LongInt; CZ: ZBuffer_Element;
                                                         X_Radius, Y_Radius: LongInt; Color: Image_Element );
                     Procedure Internal_Draw_3D_Line( X1, Y1: LongInt; Z1: ZBuffer_Element; X2, Y2: LongInt;
                                                      Z2: ZBuffer_Element; Color: Image_Element );
                     Procedure Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                            C2_X, C2_Y: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius,
                                                            Y_Radius: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Draw_Horizontal_Line( X, Y, Length: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                        Var Data: Blitz_Exchange_Record );
                     Procedure Internal_Exchange_Pixel( Column, Row: LongInt; Var Color: Image_Element ); virtual;
                     Procedure Internal_Fill_Image( Color: Image_Element ); virtual;
                     Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Function  Internal_Get_Pixel( Column, Row: LongInt ): Image_Element; virtual;
                     Procedure Internal_Plot_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element;
                                                       Color: Image_Element );
                     Procedure Internal_Plot_Pixel( Column, Row: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Put_3D_Image( Left, Top: LongInt; Depth: ZBuffer_Element;
                                                      Var Image: Image_Type );
                     Procedure Internal_Put_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element;
                                                      Color: Image_Element );
                     Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Procedure Internal_Put_Pixel( Column, Row: LongInt; Color: Image_Element ); virtual;
                     Procedure Internal_Rotate_Put_Image( X, Y, Rotation: LongInt; Var New_Image: Image_Type ); virtual;
                     Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                     Procedure Internal_Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: LongInt; Var New_Image: Image_Type ); virtual;
                     Procedure Internal_Twist_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt;
                                                         Var Data; Width, Height: LongInt ); virtual;
                     Function  Plot_Pixel( X, Y: LongInt; Color: Image_Element ): LongInt; virtual;
                     Function  Pop_Image( Var Data: Blitz_Exchange_Record ): LongInt; virtual;
                     Function  Push_Image( Left, Top: LongInt; Var Image: Image_Type;
                                           Var Data: Blitz_Exchange_Record ): LongInt;
                     Function  Put_3D_Image( Left, Top: LongInt; Depth: ZBuffer_Element;
                                             Var Image: Image_Type ): LongInt;
                     Function  Put_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                     Function  Set_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt; virtual;
                    Private
                     Function  Calculate_Size( X_Size, Y_Size: Word ): LongInt;
                     Procedure Image_Backward_Fill_Down( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                         X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Backward_Fill_Up( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                       X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Forward_Fill_Down( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                        X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Image_Forward_Fill_Up( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                      X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
                     Procedure Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Down( X, Y, A, B: LongInt; Color: Image_Element );
                     Procedure Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type ); virtual;
                     Procedure Line_Forward_Up( X, Y, A, B: LongInt; Color: Image_Element );
                   End;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code}
    {$UnDef Debug}
    {$Define noDebug}

   { Generates alternative code for faster performance }
    {$UnDef Faster}
    {$Define Faster}

   { Uses alternative assembly code for even faster performance }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generate alternative faster AMD64 assembler code }
    {$UnDef Faster2}
    {$Define Faster2}

   { Generate alternative faster Arm64 assembler code }
    {$UnDef Faster3}
    {$Define Faster3}

   { Generates additional code that may improve performance with 64 bit processors }
    {$Define PreFetch}

   { Generates additional code for debugging }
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

     { This holds the size of image element }
      Image_Element_Size = SizeOf( Image_Element );

     { This define internal error codes }
      Generic_Error = 1000;
      Not_Supported = 1001;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}
{$IfNDef SpeedPascal}
{----------------------------------------------------------------------------}

(***************************************

  These procedures are defined here to
    take the place of the specific types
    since only the Speed Pascal/2
    compiler allow methods to be used as
    variable procedures.

***************************************)

    Procedure My_Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Down( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Up( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
      Begin
        With Image_Type( Image^ ) do
          Line_Backward_Fill_Across( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
      Begin
        With Image_Type( Image^ ) do
          Line_Forward_Fill_Down( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
      Begin
        With Image_Type( Image^ ) do
          Line_Forward_Fill_Up( X, Y, A, B, Data, Amount );
      End;

    Procedure My_Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type; Image: Pointer );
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

    Constructor Image_Type.Start( Width, Height: Word; Flags: LongInt; Var My_Result: LongInt );
      Const
        Title = 'Image_Type.Start';
      Var
        Size: LongInt;
        Available_Memory: Maximum_Size;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start core object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Image_Area := Nil;
        ZBuffer := Nil;
        X_Area := 0;
        X_Area := 0;
        Internal_Attributes := [];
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
       { Attempt memory block allocation }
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
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ' memory allocation error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Finally initialize the memory block }
        X_Area := Width;
        Y_Area := Height;
        Identity := Image_Identifier;
        If ( Flags and With_ZBuffer ) <> 0
          then
            Begin
             { Allocate the Z_Buffer if possible }
              Size := X_Area * Y_Area;
              Size := Size * SizeOf( ZBuffer_Element );
              Available_Memory := BlockAvail;
              If Available_Memory > Memory_Block_Limit
                then
                  Available_Memory := Memory_Block_Limit;
             { Attempt memory block allocation }
              If Size > Available_Memory
                then
                  ZBuffer := Nil
                else
                  GetMem_Lock( ZBuffer, Size );
             { Verify the allocation }
              If ZBuffer = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ImgBaseT.' + Title + ' memory allocation error', Out_Of_Memory );
                   {$EndIf}
                    My_Result := Out_Of_Memory;
                    Exit;
                  End;
              Internal_Attributes := Internal_Attributes + [ Has_ZBuffer ]
            End;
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

    Constructor Image_Type.Start2( Var My_Result: LongInt );
      Const
        Title = 'Image_Type.Start2';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start core object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize variables }
        Image_Area := Nil;
        ZBuffer := Nil;
        X_Area := 0;
        X_Area := 0;
        Identity := Image_Identifier;
        Internal_Attributes := [];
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
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Finish/uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Release object memory }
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
    the given dimensions.  It's size is
    returned in bytes.

***************************************)

    Function Image_Type.Calculate_Size( X_Size, Y_Size: Word ): LongInt;
      Var
        X_Hold,
        Y_Hold,
        Hold_Size: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Calculate_Size starting' );
       {$EndIf}
        X_Hold := X_Size;
        Y_Hold := Y_Size;
        Hold_Size := X_Hold * Y_Hold;
        Calculate_Size := Hold_Size * Image_Element_Size;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Calculate_Size finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal plot pixel.

    This procedure puts a pixel in the image at
    the specified location.  If out of bounds, it
    does nothing.

*************************************************)

    Procedure Image_Type.Internal_Plot_Pixel( Column, Row: LongInt; Color: Image_Element );
     {$IfNDef Optimize}
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel starting' );
       {$EndIf}
        Hold := Get_Offset( Column, Row );
        If Hold <> Biggest_Integer
          then
            Image_Area^[ Hold ] := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EAx, Row
        Mov ESi, Column
        Cmp EAx, 0
        Mov EDi, Self
        JLE !Exit
        Cmp ESi, 0
        MovZX EDx, word ptr [ EDi ].Image_Type.Y_Area
        JLE !Exit
        Cmp EAx, EDx
        MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
        JG !Exit
        Dec EAx
        Cmp ESi, ECx
        Mov EBx, [ EDi ].Image_Type.Image_Area
        JG !Exit
        Mul ECx
        Mov EDi, Color
        Dec ESi
        Mov EDx, [ EDi ]
        Add ESi, EAx
        Mov [ ESi * 4 + EBx ], EDx
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel starting' );
       {$EndIf}
        Asm
          PushAD
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
          Mov EAx, Row
          Mov ESi, Column
          Test EAx, EAx
          JLE @Exit
          Mov EDi, Self
          Test ESi, ESi
          JLE @Exit
          MovZX EDx, [ EDi ].Image_Type.Y_Area
          MovZX ECx, [ EDi ].Image_Type.X_Area
          Cmp EAx, EDx
          JG @Exit
          Cmp ESi, ECx
          JG @Exit
         { Image_Area^[ ( Pred( Row ) * X_Area ) + Column ] := Color }
          Dec EAx
          Mov EDi, [ EDi ].Image_Type.Image_Area
          Mul ECx
          Mov EDx, Color
          LEA EBx, [ EAx + ESi - 1 ]
          Mov [ EDi + EBx * 4  ], EDx
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
          Mov EAx, Row
          Mov R8d, Column
          Mov RSi, Self
          Test EAx, EAx
          JLE @Exit
          Test R8d, R8d
          JLE @Exit
          MovZX RDx, [ RSi ].Image_Type.Y_Area
          MovZX RCx, [ RSi ].Image_Type.X_Area
          Cmp EAx, EDx
          JG @Exit
          Cmp R8d, ECx
          JG @Exit
         { Image_Area^[ ( Pred( Row ) * X_Area ) + Column ] := Color }
          Dec EAx
          Mov EBx, Color
          Mul ECx
          Mov RSi, [ RSi ].Image_Type.Image_Area
          LEA RAx, [ EAx + R8d - 1 ]
          Mov [ RSi + RAx * 4 ], EBx
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LExit
          LdR R2, __Self
          Cmp R1, #0
          BLE .LExit
          LdRH R3, [ R2, Image_Type.Y_Area ]
          LdRH R4, [ R2, Image_Type.X_Area ]
          Cmp R0, R3
          BGt .LExit
          Cmp R1, R4
          BGt .LExit
         (* Image_Area^[ ( Pred( Row ) * X_Area ) + Column ] := Color *)
          LdR R3, [ R2, Image_Type.Image_Area ]
          Sub R0, R0, #1
          Sub R1, R1, #1
          LdR R5, Color
          MlA R0, R0, R4, R1
          StR R5, [ R3, R0, LSL #2 ]
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LExit
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LExit
          LdRH W3, [ X2, Image_Type.Y_Area ]
          LdRH W4, [ X2, Image_Type.X_Area ]
          Cmp W0, W3
          B.Gt .LExit
          Cmp W1, W4
          B.Gt .LExit
         (* Image_Area^[ ( Pred( Row ) * X_Area ) + Column ] := Color *)
          LdR X3, [ X2, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          LdR W5, Color
          UMAddL X0, W0, W4, X1
          StR W5, [ X3, X0, LSL #2 ]
          .LExit:
        End [ 'X0', 'W1', 'X2', 'X3', 'W4', 'W5' ];
       {$Else}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Image_Area^[ ( Pred( Row ) * X_Area ) + Column ] := Color;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Plot_Pixel finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Internal put pixel.

    This procedure puts a pixel in the image at
    the specified location.  If out of bounds, or
    if the new color is clear, it does nothing.

*************************************************)

    Procedure Image_Type.Internal_Put_Pixel( Column, Row: LongInt; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Put_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        If Color.Alpha <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  Internal_Blend_Color( Image_Area^[ Hold ], Color );
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Cmp Color.Image_Element.Alpha, 0
          JE !Exit
          Mov EAx, Row
          Cmp EAx, 0
          JLE !Exit
          Mov ESi, Column
          Cmp ESi, 0
          JLE !Exit
          Mov EDi, Self
          MovZX EDx, word ptr [ EDi ].Image_Type.Y_Area
          Cmp EAx, EDx
          JG !Exit
          MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
          Cmp ESi, ECx
          JG !Exit
          Dec EAx
          Mov EBx, [ EDi ].Image_Type.Image_Area
          Mul ECx
          Dec ESi
          Add ESi, EAx
          MovZX EAx, byte ptr Color.Image_Element.Alpha
          LEA EDi, [ ESi * 4 + EBx ]
          Cmp Al, $FF
          JNE !Skip
          Mov EAx, Color
          StoSD
          Jmp !Exit
          !Skip:
          Mov Bx, $100
          Mov Cl, Al
          Sub Bx, Ax
          Mov [ EDi ].Image_Element.Alpha, Al
          Mov Ch, Bl
          Mov Al, Color.Image_Element.Red
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Red
          Mul Ch
          Add Bx, Ax
          Mov Al, Color.Image_Element.Blue
          Mov [ EDi ].Image_Element.Red, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Blue
          Mul Ch
          Add Bx, Ax
          Mov Al, Color.Image_Element.Green
          Mov [ EDi ].Image_Element.Blue, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Green
          Mul Ch
          Add Bx, Ax
          Mov [ EDi ].Image_Element.Green, Bh
          !Exit:
        End;
       {$Else}
        Asm
          PushAD
        { If Color.Alpha <> 0 then }
          Cmp Color.Alpha, 0
          JE @Exit
         { Hold := ( Pred( Row ) * X_Area ) + Column }
          Mov EAx, Row
          Mov ESi, Column
          Test EAx, EAx
          JLE @Exit
          Mov EDi, Self
          Test ESi, ESi
          JLE @Exit
          MovZX EDx, [ EDi ].Image_Type.Y_Area
          MovZX ECx, [ EDi ].Image_Type.X_Area
          Cmp EAx, EDx
          JG @Exit
          Cmp ESi, ECx
          JG @Exit
          Dec EAx
          Mov EBx, [ EDi ].Image_Type.Image_Area
          Mul ECx
          LEA ESi, [ ESi + EAx - 1 ]
          MovZX EAx, Color.Alpha
          LEA EDi, [ ESi * 4 + EBx ]
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Exit
          @Skip:
         { Blend_Destination := $100 - Blend_Source }
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          @Exit:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov EAx, Row
          Mov ESi, Column
          Mov R8, Self
          Test EAx, EAx
          JLE @Exit
          Test ESi, ESi
          JLE @Exit
          MovZX EDx, [ R8 ].Image_Type.Y_Area
          MovZX ECx, [ R8 ].Image_Type.X_Area
          Cmp EAx, EDx
          JG @Exit
          Dec EAx
          Cmp ESi, ECx
          JG @Exit
          Mul ECx
          Mov RBx, [ R8 ].Image_Type.Image_Area
          LEA RSi, [ ESi + EAx - 1 ]
          MovZX EAx, Color.Alpha
          LEA RDi, [ RSi * 4 + RBx ]
          Test Al, Al
          JZ @Exit
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Exit
          @Skip:
          Mov EBx, $100
         {$IfDef Faster2}
          PMovZXBD Xmm0, Color
          Sub EBx, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, EBx
          Db $66, $0F, $70, $C9, 0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, 0  { PShufD Xmm3,Xmm3,0 }
          PMulLD Xmm0, Xmm1
          PMulLD Xmm2, Xmm3
          PAddD Xmm0, Xmm2
          Mov [ RDi ].Image_Element.Alpha, Al
          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
         {$Else}
          Mov ECx, EAx
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster2}
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdRB R5, Color.Alpha
          LdR R0, Row
          LdR R1, Column
          Cmp R5, #0
          BEq .LExit
          Cmp R0, #0
          BLE .LExit
          LdR R2, __Self
          Cmp R1, #0
          BLE .LExit
          LdRH R3, [ R2, Image_Type.Y_Area ]
          LdRH R4, [ R2, Image_Type.X_Area ]
          Cmp R0, R3
          BGt .LExit
          Cmp R1, R4
          BGt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub R0, R0, #1
          MlA R0, R0, R4, R1
         (* Destination := @Image_Area^[ Hold ] *)
          LdR R2, [ R2, Image_Type.Image_Area ]
          Sub R0, R0, #1
          Add R2, R2, R0, LSL #2
         (* If Color.Alpha = $FF then *)
          Cmp R5, #0xFF
          BNE .LOver
         (* Destination^ := Color *)
          LdR R0, Color
          StR R0, [ R2 ]
          B .LExit
         (* Else *)
          .LOver:
         (* Blend_Destination := $100 - Color.Alpha *)
          RSb R4, R5, #0x100
         (* Destination^.Alpha := Color.Alpha *)
          StRB R5, [ R2, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, Color.Red
          LdRB R6, [ R2, Image_Element.Red ]
          Mul R3, R0, R5
          MLA R3, R6, R4, R3
         (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, Color.Blue
          LdRB R6, [ R2, Image_Element.Blue ]
          Mul R3, R0, R5
          MLA R3, R6, R4, R3
         (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, Color.Green
          LdRB R6, [ R2, Image_Element.Green ]
          Mul R3, R0, R5
          MLA R3, R6, R4, R3
         (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Green ]
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LExit
          Cmp W1, WZR
          B.LE .LExit
          LdR X7, __Self
          LdRB W5, Color.Alpha
          LdRH W3, [ X7, Image_Type.Y_Area ]
          LdRH W4, [ X7, Image_Type.X_Area ]
          CBZ W5, .LExit
          Cmp W0, W3
          B.Gt .LExit
          Cmp W1, W4
          B.Gt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub W0, W0, #1
          Sub X1, X1, #1
         (* Destination := @Image_Area^[ Hold ] *)
          LdR X2, [ X7, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
          UMAddL X0, W0, W4, X1
         (* If Color.Alpha = $FF then *)
          Cmp W5, #0xFF
          Add X2, X2, X0, LSL #2
          B.NE .LOver
         (* Destination^ := Color *)
          LdR W0, Color
          StR W0, [ X2 ]
          B .LExit
         (* Else *)
          .LOver:
         {$IfDef Faster3}
          LdR S0, Color
          Mov W4, #0x100
          LdR S1, [ X2 ]
          Sub W4, W4, W5
         {$IfDef Neon}
          Dup V2.8B, W5
          Dup V3.8B, W4
          UMulL V0.8H, V0.8B, V2.8B
          UMulL V1.8H, V1.8B, V3.8B
          AddHN V0.8B, V0.8H, V1.8H
         {$Else}
          .Long 0x0E010CA2  (* Dup V2.8B,W5 *)
          .Long 0x0E010C83  (* Dup V3.8B,W4 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X2 ]
          StRB W5, [ X2, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Color.Alpha *)
          Mov W4, #0x100
         (* Destination^.Alpha := Color.Alpha *)
          StRB W5, [ X2, Image_Element.Alpha ]
          Sub W4, W4, W5
         (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, Color.Red
          LdRB W6, [ X2, Image_Element.Red ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, Color.Blue
          LdRB W6, [ X2, Image_Element.Blue ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, Color.Green
          LdRB W6, [ X2, Image_Element.Green ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Green ]
         {$EndIf}
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              Internal_Blend_Color( Image_Area^[ Hold ], Color );
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal exchange pixel.

    This procedure attempts to exchange the pixel
    at the specified location with the new value.
    If the location is invalid, or either of the
    new pixels is clear, it does nothing.

*************************************************)

    Procedure Image_Type.Internal_Exchange_Pixel( Column, Row: LongInt; Var Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Exchange_Pixel';
      Var
        Hold: LongInt;
        Other: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
        If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              Other := Image_Area^[ Hold ];
              If Other.Alpha <> 0
                then
                  Begin
                    Image_Area^[ Hold ] := Color;
                    Color := Other;
                  End;
            End;
       {$Else}
        If Color.Alpha <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  Begin
                    Other := Image_Area^[ Hold ];
                    If Other.Alpha <> 0
                      then
                        Begin
                          Image_Area^[ Hold ] := Color;
                          Color := Other;
                        End;
                  End;
            End;
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal plot 3-Dimensional pixel.

    This procedure attempts to alter the pixel color at the
    given location.  If the current depth at the location is
    less than the new pixels depth, or the location is out
    of the image, it does nothing.

***********************************************************)

    Procedure Image_Type.Internal_Plot_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Plot_3D_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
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
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Row
          Mov EBx, Column
          Mov ESi, Self
          Cmp EAx, 0
          JLE !Done
          Cmp EBx, 0
          JLE !Done
          MovZX ECx, word ptr [ ESi ].Image_Type.Y_Area
          MovZX EDx, word ptr [ ESi ].Image_Type.X_Area
          Cmp EAx, ECx
          JG !Done
          Cmp EBx, EDx
          JG !Done
          Dec EAx
          Mul EDx
          Dec EBx
          Add EBx, EAx
          Mov EDi, [ ESi ].Image_Type.ZBuffer
          FLd Depth
          FLd dword ptr [ EDi + EBx * 4 ]
          FCompP
          Fstsw Ax
          FWait
          SAHF
          JNA !Done
          Mov EDx, Depth
          Mov [ EDi + EBx * 4 ], EDx
          Mov EDi, [ ESi ].Image_Type.Image_Area
          Mov ECx, Color
          Mov [ EDi + EBx * 4 ], ECx
          !Done:
        End;
       {$Else}
        Asm
          PushAD
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
          Mov EAx, Row
          Mov EBx, Column
          Test EAx, EAx
          JLE @Done
          Mov ESi, Self
          Test EBx, EBx
          JLE @Done
          MovZX ECx, [ ESi ].Image_Type.Y_Area
          MovZX EDx, [ ESi ].Image_Type.X_Area
          Cmp EAx, ECx
          JG @Done
         { Hold := ( Pred( Row ) * X_Area ) + Column }
          Dec EAx
          Cmp EBx, EDx
          JG @Done
          Mul EDx
         { If ZBuffer^[ Hold ] > Depth }
          Mov EDi, [ ESi ].Image_Type.ZBuffer
          Add EBx, EAx
          FLd Depth
          FLd dword ptr [ EDi + EBx * 4 - 4 ]
          FCompP
          Fnstsw Ax
         { ZBuffer^[ Hold ] := Depth }
          Mov EDx, Depth
          SAHF
          JNA @Done
          Mov [ EDi + EBx * 4 - 4 ], EDx
         { Image_Area^[ Hold ] := Color }
          Mov EDi, [ ESi ].Image_Type.Image_Area
          Mov EAx, Color
          Mov [ EDi + EBx * 4 - 4 ], EAx
          @Done:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then }
          Mov EAx, Row
          Mov EBx, Column
          Mov RSi, Self
          Test EAx, EAx
          JLE @Done
          Test EBx, EBx
          JLE @Done
          MovZX ECx, [ RSi ].Image_Type.Y_Area
          MovZX EDx, [ RSi ].Image_Type.X_Area
          Cmp EAx, ECx
          JG @Done
          Dec EAx
          Cmp EBx, EDx
          JG @Done
         { Hold := ( Pred( Row ) * X_Area ) + Column }
          Mul EDx
         { If ZBuffer^[ Hold ] > Depth }
          Mov R8, [ RSi ].Image_Type.ZBuffer
          MovSS Xmm0, Depth
          LEA RBx, [ EAx + EBx - 1 ]
          ComiSS Xmm0, [ R8 + RBx * 4 ]
          JNBE @Done
         { Image_Area^[ Hold ] := Color }
          Mov RAx, [ RSi ].Image_Type.Image_Area
          Mov ECx, Color
         { ZBuffer^[ Hold ] := Depth }
          MovSS [ R8 + RBx * 4 ], Xmm0
          Mov [ RAx + RBx * 4 ], ECx
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'Xmm0' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
{Untested beta code}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LExit
          LdR R2, __Self
          Cmp R1, #0
          BLE .LExit
          LdRH R3, [ R2, Image_Type.Y_Area ]
          LdRH R4, [ R2, Image_Type.X_Area ]
          Cmp R0, R3
          BGt .LExit
          Cmp R1, R4
          BGt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R0, R0, R4, R1
         (* If ZBuffer^[ Hold ] > Depth *)
          LdR R3, [ R2, Image_Type.ZBuffer ]
          FLdS S0, Depth
          Add R3, R3, R0, LSL #2
          FLdS S1, [ R3 ]
          FCmpS S1, S0
          FMStat
          BLE .LExit
         (* ZBuffer^[ Hold ] := Depth *)
          FStS S0, [ R3 ]
         (* Image_Area^[ Hold ] := Color *)
          LdR R5, Color
          LdR R3, [ R2, Image_Type.Image_Area ]
          StR R5, [ R3, R0, LSL #2 ]
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'S0', 'S1' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR W0, Row
          LdR W1, Column
          Cmp W0, WZR
          B.LE .LExit
          LdR X2, __Self
          Cmp W1, WZR
          B.LE .LExit
          LdRH W3, [ X2, Image_Type.Y_Area ]
          LdRH W4, [ X2, Image_Type.X_Area ]
          Cmp W0, W3
          B.Gt .LExit
          Cmp W1, W4
          B.Gt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X0, W0, W4, X1
         (* If ZBuffer^[ Hold ] > Depth *)
          LdR X3, [ X2, Image_Type.ZBuffer ]! (* Bypass alignment problem *)
          LdR S0, Depth
          Add X3, X3, X0, LSL #2
          LdR S1, [ X3 ]
          FCmp S1, S0
          B.LE .LExit
         (* ZBuffer^[ Hold ] := Depth; Image_Area^[ Hold ] := Color *)
          LdR X2, __Self
          LdR W5, Color
          LdR X4, [ X2, Image_Type.Image_Area ]! (* bypass alignment problem *)
          StR S0, [ X3 ]
          StR W5, [ X4, X0, LSL #2 ]
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'W5', 'S0', 'S1' ];
       {$Else}
        If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              If ZBuffer^[ Hold ] > Depth
                then
                  Begin
                    Image_Area^[ Hold ] := Color;
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - internal put 3-Dimensional pixel.

    This procedure attempts to alter the pixel color at the
    given location.  If the current depth at the location is
    less than the new pixels depth, or the color is clear,
    or the location is out of the image, it does nothing.

***********************************************************)

    Procedure Image_Type.Internal_Put_3D_Pixel( Column, Row: LongInt; Depth: ZBuffer_Element; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Put_3D_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        If Color.Alpha <> 0
          then
            Begin
              Hold := Get_Offset( Column, Row );
              If Hold <> Biggest_Integer
                then
                  If ZBuffer^[ Hold ] >= Depth
                    then
                      Begin
                        ZBuffer^[ Hold ] := Depth;
                        Internal_Blend_Color( Image_Area^[ Hold ], Color );
                      End;
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ESi, Self
          Cmp Color.Image_Element.Alpha, 0
          JE !Done
          Mov EAx, Row
          Cmp EAx, 0
          JLE !Done
          Mov EBx, Column
          Cmp EBx, 0
          JLE !Done
          MovZX EDx, word ptr [ ESi ].Image_Type.X_Area
          Cmp EBx, EDx
          JG !Done
          MovZX ECx, word ptr [ ESi ].Image_Type.Y_Area
          Cmp EAx, ECx
          JG !Done
          Dec EAx
          Mul EDx
          Mov EDi, [ ESi ].Image_Type.ZBuffer
          Add EBx, EAx
          FLd Depth
          Dec EBx
          FLd dword ptr [ EDi + EBx * 4 ]
          FCompP
          Fstsw Ax
          FWait
          SAHF
          JNA !Done
          Mov EDx, Depth
          Mov [ EDi + EBx * 4 ], EDx
          Mov EDi, [ ESi ].Image_Type.Image_Area
          MovZX EAx, byte ptr Color.Image_Element.Alpha
          LEA EDi, [ EDi + EBx * 4 ]
          Cmp Al, $FF
          JNE !Skip
          Mov EAx, Color
          StoSD
          Jmp !Done
          !Skip:
          Mov Bx, $100
          Mov Cl, Al
          Sub Bx, Ax
          Mov [ EDi ].Image_Element.Alpha, Al
          Mov Ch, Bl
          Mov Al, Color.Image_Element.Red
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Red
          Mul Ch
          Add Bx, Ax
          Mov Al, Color.Image_Element.Blue
          Mov [ EDi ].Image_Element.Red, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Blue
          Mul Ch
          Add Bx, Ax
          Mov Al, Color.Image_Element.Green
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
        Asm
          PushAD
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) and ( Color.Alpha <> 0 ) then }
          Mov EAx, Row
          Mov EBx, Column
          Mov ESi, Self
          Test EAx, EAx
          JLE @Done
          Test EBx, EBx
          JLE @Done
          MovZX EDx, [ ESi ].Image_Type.X_Area
          MovZX ECx, [ ESi ].Image_Type.Y_Area
          Cmp EBx, EDx
          JG @Done
          Cmp EAx, ECx
          JG @Done
          Cmp Color.Alpha, 0
          JE @Done
         { Hold := ( Pred( Row ) * X_Area ) + Column }
          Dec EAx
          Mul EDx
         { If ZBuffer^[ Hold ] > Depth }
          Mov EDi, [ ESi ].Image_Type.ZBuffer
          Add EBx, EAx
          FLd Depth
          FLd dword ptr [ EDi + EBx * 4 - 4 ]
         { ZBuffer^[ Hold ] := Depth }
          Mov EDx, Depth
          FCompP
          Fnstsw Ax
          SAHF
          JNA @Done
          Mov [ EDi + EBx * 4 - 4 ], EDx
         { Internal_Blend_Color( Image_Area^[ Hold ], Color ) }
          Mov EDi, [ ESi ].Image_Type.Image_Area
          MovZX EAx, Color.Alpha
          LEA EDi, [ EDi + EBx * 4 - 4 ]
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Done
          @Skip:
         { Blend_Destination := $100 - Blend_Source }
          Mov EBx, $100
        { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          @Done:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { If ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) and ( Color.Alpha <> 0 ) then }
          Mov EAx, Row
          Mov EBx, Column
          Mov RSi, Self
          Test EAx, EAx
          JLE @Done
          Test EBx, EBx
          JLE @Done
          MovZX ECx, [ RSi ].Image_Type.Y_Area
          MovZX EDx, [ RSi ].Image_Type.X_Area
          Cmp EAx, ECx
          JG @Done
         { Hold := ( Pred( Row ) * X_Area ) + Column }
          Dec EAx
          Cmp EBx, EDx
          JG @Done
          Mul EDx
         { If ZBuffer^[ Hold ] > Depth }
          Mov RDi, [ RSi ].Image_Type.ZBuffer
          MovSS Xmm0, Depth
          LEA RBx, [ EBx + EAx - 1 ]
          ComiSS Xmm0, [ RDi + RBx * 4 ]
          JNBE @Done
         { ZBuffer^[ Hold ] := Depth }
          MovSS [ RDi + RBx * 4 ], Xmm0
         { Internal_Blend_Color( Image_Area^[ Hold ], Color ) }
          Mov RDi, [ RSi ].Image_Type.Image_Area
          MovZX EAx, Color.Alpha
          LEA RDi, [ RDi + RBx * 4 ]
          Test Al, Al
          JZ @Done
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Done
          @Skip:
         {$IfDef Faster2}
          Mov R8d, $100
          PMovZXBD Xmm0, Color
          Sub R8d, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, R8d
          Db $66, $0F, $70, $C9, 0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, 0  { PShufD Xmm3,Xmm3,0 }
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
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster2}
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
{Altered untested code}
        Asm
         (* If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdRB R5, Color.Alpha
          Cmp R5, #0
          BEq .LExit
          LdR R0, Row
          LdR R1, Column
          Cmp R0, #0
          BLE .LExit
          LdR R2, __Self
          Cmp R1, #0
          BLE .LExit
          LdRH R3, [ R2, Image_Type.Y_Area ]
          LDRH R4, [ R2, Image_Type.X_Area ]
          Cmp R0, R3
          BGt .LExit
          Cmp R1, R4
          BGt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub R0, R0, #1
          Sub R1, R1, #1
          MlA R0, R0, R4, R1
         (* If ZBuffer^[ Hold ] > Depth *)
          LdR R3, [ R2, Image_Type.ZBuffer ]
          Add R3, R3, R0, LSL #2
          FLdS S0, Depth
          FLdS S1, [ R3 ]
          FCmpS S1, S0
          FMStat
          BLE .LExit
         (* ZBuffer^[ Hold ] := Depth *)
          FStS S0, [ R3 ]
        (* -- Internal_Blend_Color( Image_Area^[ Hold ], Color ) -- *)
          LdR R3, [ R2, Image_Type.Image_Area ]
          Add R2, R3, R0, LSL #2
          Cmp R5, #0xFF
          BNE .LOver
          LdR R1, Color
          StR R1, [ R2 ]
          B .LExit
          .LOver:
         (* Blend_Destination := $100 - Color.Alpha *)
          RSb R4, R5, #0x100
         (* Destination.Alpha := Color.Alpha *)
          StRB R5, [ R2, Image_Element.Alpha ]
         (* Calculate_Red := ( Color.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, Color.Red
          LdRB R6, [ R2, Image_Element.Red ]
          Mul R3, R0, R5
          MlA R3, R6, R4, R3
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Red ]
         (* Calculate_Blue := ( Color.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, Color.Blue
          LdRB R6, [ R2, Image_Element.Blue ]
          Mul R3, R0, R5
          MlA R3, R6, R4, R3
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Blue ]
         (* Calculate_Green := ( Color.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, Color.Green
          LdRB R6, [ R2, Image_Element.Green ]
          Mul R3, R0, R5
          MlA R3, R6, R4, R3
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Green ]
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'S0', 'S1' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area ) then *)
          LdR W0, Row
          LdR W1, Column
          LdR X2, __Self
          LdRB W5, Color.Alpha
          Cmp W0, WZR
          B.LE .LExit
          Cmp W1, WZR
          B.LE .LExit
          CBZ W5, .LExit
          LdRH W3, [ X2, Image_Type.Y_Area ]
          LdRH W4, [ X2, Image_Type.X_Area ]
          Cmp W0, W3
          B.Gt .LExit
          Cmp W1, W4
          B.Gt .LExit
         (* Hold := ( Pred( Row ) * X_Area ) + Column *)
          Sub W0, W0, #1
          Sub X1, X1, #1
          UMAddL X0, W0, W4, X1
         (* If ZBuffer^[ Hold ] > Depth *)
          LdR X3, [ X2, Image_Type.ZBuffer ]! (* Bypass alignment problem *)
          LdR S0, Depth
          Add X3, X3, X0, LSL #2
          LdR S1, [ X3 ]
          FCmp S1, S0
          B.LE .LExit
          LdR X2, __Self
         (* ZBuffer^[ Hold ] := Depth *)
          StR S0, [ X3 ]
        (* -- Internal_Blend_Color( Image_Area^[ Hold ], Color ) -- *)
          LdR X3, [ X2, Image_Type.Image_Area ]! (* Bypass alignment probelm *)
          Add X2, X3, X0, LSL #2
          Cmp W5, #0xFF
          B.NE .LOver
          LdR W1, Color
          StR W1, [ X2 ]
          B .LExit
          .LOver:
         {$IfDef Faster3}
          LdR S0, Color
          Mov W4, #0x100
          LdR S1, [ X2 ]
          Sub W4, W4, W5
         {$IfDef Neon}
          Dup V2.8B, W5
          Dup V3.8B, W4
          UMulL V0.8H, V0.8B, V2.8B
          UMulL V1.8H, V1.8B, V3.8B
          AddHN V0.8B, V0.8H, V1.8H
         {$Else}
          .Long 0x0E010CA2  (* Dup V2.8B,W5 *)
          .Long 0x0E010C83  (* Dup V3.8B,W4 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X2 ]
          StRB W5, [ X2, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Color.Alpha *)
          Mov W4, #0x100
         (* Destination.Alpha := Color.Alpha *)
          StRB W5, [ X2, Image_Element.Alpha ]
          Sub W4, W4, W5
         (* Calculate_Red := ( Color.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, Color.Red
          LdRB W6, [ X2, Image_Element.Red ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Red ]
         (* Calculate_Blue := ( Color.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, Color.Blue
          LdRB W6, [ X2, Image_Element.Blue ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Blue ]
         (* Calculate_Green := ( Color.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, Color.Green
          LdRB W6, [ X2, Image_Element.Green ]
          Mul W3, W0, W5
          MAdd W3, W6, W4, W3
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Green ]
         {$EndIf}
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        If ( Color.Alpha <> 0 ) and ( Row > 0 ) and ( Column > 0 ) and ( Row <= Y_Area ) and ( Column <= X_Area )
          then
            Begin
              Hold := ( Pred( Row ) * X_Area ) + Column;
              If ZBuffer^[ Hold ] > Depth
                then
                  Begin
                    ZBuffer^[ Hold ] := Depth;
                    Internal_Blend_Color( Image_Area^[ Hold ], Color );
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal clear z-buffer.

    This procedure clears the entire z-buffer.

*************************************************)

    Procedure Image_Type.Internal_Clear_ZBuffer;
     {$IfNDef Optimize}
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer starting' );
       {$EndIf}
        For Indexer := 1 to Succ( Y_Area * X_Area ) do
          ZBuffer^[ Indexer ] := Biggest_ZValue;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        ClD
        MovZX EAx, word ptr [ ESi ].Image_Type.Y_Area
        MovZX EDx, word ptr [ ESi ].Image_Type.X_Area
        Mul EDx
        Mov EDi, [ ESi ].Image_Type.ZBuffer
        Mov ECx, EAx
        Mov EAx, Biggest_ZValue
        Rep
          StoSD
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ESi, Self
          ClD
          MovZX EAx, word ptr [ ESi ].Image_Type.Y_Area
          MovZX EDx, word ptr [ ESi ].Image_Type.X_Area
          Mul EDx
          Mov EDi, [ ESi ].Image_Type.ZBuffer
          Mov ECx, EAx
          Mov EAx, Biggest_ZValue
          Rep
            StoSD
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
       {$IfDef Arm}
        Local_Value: ZBuffer_Element;
       {$EndIf}
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          ClD
          MovZX RAx, [ RSi ].Image_Type.Y_Area
          MovZX RDx, [ RSi ].Image_Type.X_Area
          Mul RDx
          Mov RDi, [ RSi ].Image_Type.ZBuffer
          Mov RCx, RAx
          Mov EAx, Biggest_ZValue
          Rep
            StoSD
        End [ 'RAx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Local_Value := Biggest_ZValue;
        Asm
          LdR R0, __Self
          LdRH R1, [ R0, Image_Type.Y_Area ]
          LdRH R2, [ R0, Image_Type.X_Area ]
          Mul R1, R1, R2
          Cmp R1, #0
          BLE .LOut
          LdR R2, [ R0, Image_Type.ZBuffer ]
          LdR R0, Local_Value
          .Loop:
          StR R0, [ R2 ], #4
          SubS R1, R1, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Local_Value := Biggest_ZValue;
        Asm
          LdR X0, __Self
          LdRH W1, [ X0, Image_Type.Y_Area ]
          LdRH W2, [ X0, Image_Type.X_Area ]
          Mul W1, W1, W2
          Cmp W1, WZR
          B.LE .LOut
          LdR X2, [ X0, Image_Type.ZBuffer ]! (* Bypass alignment problem *)
          LdR S0, Local_Value
          .Loop:
          StR S0, [ X2 ], #4
          SubS W1, W1, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'W1', 'X2', 'S0' ];
       {$Else}
        For Indexer := 1 to Succ( Y_Area * X_Area ) do
          ZBuffer^[ Indexer ] := Biggest_ZValue;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Clear_ZBuffer finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  Image type - Line forward down.

    This procedure attempts to draw a line in the
    forward downward direction across the image
    from one of the specified points to the other.

*************************************************)

    Procedure Image_Type.Line_Forward_Down( X, Y, A, B: LongInt; Color: Image_Element );
      Const
        Title = 'Image_Type.Line_Forward_Down';
      Var
        My_Area: DImage_Type_Pointer;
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
       {$IfNDef Optimize}
        If A > B
          then
            Begin
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
                        D := D + T;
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
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
                        D := D + T;
                      End;
               End;
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        If A > B
          then
            Asm
              Mov ESi, My_Area
              Mov EBx, B
              Mov EAx, A
              Mov ECx, EBx
              Sub ECx, EAx
              Mov T, ECx
              SAR EAx, 1
              Sub EBx, EAx
              Mov D, EBx
              Mov I, 0
              !Loop1:
              Mov EAx, A
              Cmp I, EAx
              JG !Out
              Mov EAx, X
              Cmp EAx, 0
              JLE !Over1
              Cmp EAx, X_Amount
              JG !Out
              Mov EBx, Y
              Cmp EBx, 0
              JLE !Over1
              Cmp EBx, Y_Amount
              JG !Out
              Mov EBx, My_Offset
              Dec EBx
              MovZX EAx, byte ptr Color.Image_Element.Alpha
              LEA EDi, [ ESi + EBx * 4 ]
              Cmp Al, $FF
              JNE !Skip1
              Mov EAx, Color
              StoSD
              Jmp !Over1
              !Skip1:
              Mov Bx, $100
              Mov Cl, Al
              Sub Bx, Ax
              Mov [ EDi ].Image_Element.Alpha, Al
              Mov Ch, Bl
              Mov Al, Color.Image_Element.Red
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Red
              Mul Ch
              Add Bx, Ax
              Mov Al, Color.Image_Element.Blue
              Mov [ EDi ].Image_Element.Red, Bh
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Blue
              Mul Ch
              Add Bx, Ax
              Mov Al, Color.Image_Element.Green
              Mov [ EDi ].Image_Element.Blue, Bh
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Green
              Mul Ch
              Add Bx, Ax
              Mov [ EDi ].Image_Element.Green, Bh
              !Over1:
              Inc dword ptr X
              Inc dword ptr My_Offset
              Cmp D, 0
              JGE !Skip2
              Mov EAx, B
              Jmp !Over2
              !Skip2:
              Inc dword ptr Y
              Mov EBx, X_Amount
              Mov EAx, T
              Add My_Offset, EBx
              !Over2:
              Add D, EAx
              Inc dword ptr I
              Jmp !Loop1
              !Out:
            End
          else
            Asm
              Mov ESi, My_Area
              Mov EAx, A
              Mov EBx, B
              Mov ECx, EAx
              Sub ECx, EBx
              Mov T, ECx
              SAR EBx, 1
              Sub EAx, EBx
              Mov D, EAx
              Mov I, 0
              !Loop1:
              Mov EAx, B
              Cmp I, EAx
              JG !Out
              Mov EAx, X
              Cmp EAx, 0
              JLE !Over1
              Cmp EAx, X_Amount
              JG !Out
              Mov EBx, Y
              Cmp EBx, 0
              JLE !Over1
              Cmp EBx, Y_Amount
              JG !Out
              Mov EBx, My_Offset
              MovZX EAx, byte ptr Color.Image_Element.Alpha
              Dec EBx
              LEA EDi, [ ESi + EBx * 4 ]
              Cmp Al, $FF
              JNE !Skip1
              Mov EAx, Color
              StoSD
              Jmp !Over1
              !Skip1:
              Mov Bx, $100
              Mov Cl, Al
              Sub Bx, Ax
              Mov [ EDi ].Image_Element.Alpha, Al
              Mov Ch, Bl
              Mov Al, Color.Image_Element.Red
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Red
              Mul Ch
              Add Bx, Ax
              Mov Al,Color.Image_Element.Blue
              Mov [ EDi ].Image_Element.Red, Bh
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Blue
              Mul Ch
              Add Bx, Ax
              Mov Al, Color.Image_Element.Green
              Mov [ EDi ].Image_Element.Blue, Bh
              Mul Cl
              Mov EBx, EAx
              Mov Al, [ EDi ].Image_Element.Green
              Mul Ch
              Add Bx, Ax
              Mov [ EDi ].Image_Element.Green, Bh
              !Over1:
              Inc dword ptr Y
              Mov EBx, X_Amount
              Add My_Offset, EBx
              Cmp D, 0
              JGE !Skip2
              Mov EAx, A
              Jmp !Over2
              !Skip2:
              Inc dword ptr X
              Inc dword ptr My_Offset
              Mov EAx, T
              !Over2:
              Add D, EAx
              Inc dword ptr I
              Jmp !Loop1
              !Out:
            End;
       {$Else}
        If A > B
          then
            Asm
              PushAD
              Mov ESi, My_Area
             { T := B - A }
              Mov EBx, B
              Mov EAx, A
              Mov ECx, EBx
              Sub ECx, EAx
              Mov T, ECx
             { D := B - ( A div 2 ) }
              SAR EAx, 1
              Sub EBx, EAx
              Mov D, EBx
             { For I := 0 to A do }
              Mov I, 0
              @Loop:
              Mov EAx, A
              Cmp I, EAx
              JG @Out
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Mov EAx, X
              Mov EBx, Y
              Test EAx, EAx
              JLE @Over1
              Test EBx, EBx
              JLE @Over1
              Cmp EAx, X_Amount
              JG @Out
              Cmp EBx, Y_Amount
              JG @Out
             { Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
              Mov EBx, My_Offset
              MovZX EAx, Color.Alpha
              LEA EDi, [ ESi + EBx * 4 - 4 ]
              Cmp Al, $FF
              JNE @Skip1
              Mov EAx, Color
              StoSD
              Jmp @Over1
              @Skip1:
             { Blend_Destination := $100 - Blend_Source }
              Mov EBx, $100
             { Blend_Source := Source.Alpha }
              Mov ECx, EAx
             { Destination.Alpha := Source.Alpha }
              Mov [ EDi ].Image_Element.Alpha, Al
              Sub EBx, EAx
             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Red
              MovZX EAx, Color.Red
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Blue
             { Destination.Red := byte( Calculate_Red shr 8 ) }
              Mov [ EDi ].Image_Element.Red, Ah
              MovZX EAx, Color.Blue
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Green
             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
              Mov [ EDi ].Image_Element.Blue, Ah
              MovZX EAx, Color.Green
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Destination.Green := byte( Calculate_Green shr 8 ) }
              Mov [ EDi ].Image_Element.Green, Ah
              @Over1:
             { Inc( X ) }
              Inc X
             { Inc( My_Offset ) }
              Inc My_Offset
             { If D < 0 then }
              Cmp D, 0
              JGE @Skip2
             { D := D + B }
              Mov EAx, B
              Jmp @Over2
             { else }
              @Skip2:
             { Inc( Y ) }
              Inc Y
             { Inc( My_Offset, X_Amount ) }
              Mov EBx, X_Amount
             { D := D + T }
              Mov EAx, T
              Add My_Offset, EBx
              @Over2:
              Add D, EAx
              Inc I
              Jmp @Loop
              @Out:
              PopAD
            End
          else
            Asm
              PushAD
              Mov ESi, My_Area
             { T := A - B }
              Mov EAx, A
              Mov EBx, B
              Mov ECx, EAx
              Sub ECx, EBx
              Mov T, ECx
             { D := A - ( B div 2 ) }
              SAR EBx, 1
              Sub EAx, EBx
              Mov D, EAx
             { For I := 0 to B do }
              Mov I, 0
              @Loop:
              Mov EAx, B
              Cmp I, EAx
              JG @Out
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Mov EAx, X
              Mov EBx, Y
              Test EAx, EAx
              JLE @Over1
              Test EBx, EBx
              JLE @Over1
              Cmp EAx, X_Amount
              JG @Out
              Cmp EBx, Y_Amount
              JG @Out
             { Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
              Mov EBx, My_Offset
              MovZX EAx, Color.Alpha
              LEA EDi, [ ESi + EBx * 4 - 4 ]
              Cmp Al, $FF
              JNE @Skip1
              Mov EAx, Color
              StoSD
              Jmp @Over1
              @Skip1:
             { Blend_Destination := $100 - Blend_Source }
              Mov EBx, $100
             { Blend_Source := Source.Alpha }
              Mov ECx, EAx
             { Destination.Alpha := Source.Alpha }
              Mov [ EDi ].Image_Element.Alpha, Al
              Sub EBx, EAx
             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Red
              MovZX EAx, Color.Red
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Blue
             { Destination.Red := byte( Calculate_Red shr 8 ) }
              Mov [ EDi ].Image_Element.Red, Ah
              MovZX EAx, Color.Blue
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
              MovZX EDx, [ EDi ].Image_Element.Green
             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
              Mov [ EDi ].Image_Element.Blue, Ah
              MovZX EAx, Color.Green
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
             { Destination.Green := byte( Calculate_Green shr 8 ) }
              Mov [ EDi ].Image_Element.Green, Ah
              @Over1:
             { Inc( Y ) }
              Inc Y
             { Inc( My_Offset, X_Amount ) }
              Mov EBx, X_Amount
              Add My_Offset, EBx
             { If D < 0 then }
              Cmp D, 0
              JGE @Skip2
             { D := D + A }
              Mov EAx, A
              Jmp @Over2
             { else }
              @Skip2:
             { Inc( X ) }
              Inc X
             { Inc( My_Offset ) }
              Inc My_Offset
             { D := D + T }
              Mov EAx, T
              @Over2:
              Add D, EAx
              Inc I
              Jmp @Loop
              @Out:
              PopAD
            End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        If A > B
          then
            Asm
              Mov RSi, My_Area
             { T := B - A }
              Mov EBx, B
              Mov EAx, A
              Mov RCx, RBx
              Sub ECx, EAx
              Mov T, ECx
             { D := B - ( A div 2 ) }
              SAR EAx, 1
              Sub EBx, EAx
              Mov D, EBx
             { For I := 0 to A do }
              Mov I, 0
              @Loop:
              Mov EAx, A
              Cmp I, EAx
              JG @Out
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Mov EAx, X
              Mov EBx, Y
              Test EAx, EAx
              JLE @Over1
              Test EBx, EBx
              JLE @Over1
              Cmp EAx, X_Amount
              JG @Out
              Cmp EBx, Y_Amount
              JG @Out
             { Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
              MovSXD RBx, My_Offset
              MovZX EAx, Color.Alpha
              LEA RDi, [ RSi + RBx * 4 - 4 ]
              Cmp Al, $FF
              JNE @Skip1
              Mov EAx, Color
              StoSD
              Jmp @Over1
              @Skip1:
             {$IfDef Faster2}
              Mov R8d, $100
              PMovZXBD Xmm0, Color
              Sub R8d, EAx
              PMovZXBD Xmm2, [ RDi ]
              MovD Xmm1, EAx
              MovD Xmm3, R8d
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
              Mov [ RDi ].Image_Element.Alpha, Al
              Sub EBx, EAx
              MovZX EDx, [ RDi ].Image_Element.Red
              MovZX EAx, Color.Red
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              MovZX EDx, [ RDi ].Image_Element.Blue
              Mov [ RDi ].Image_Element.Red, Ah
              MovZX EAx, Color.Blue
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              MovZX EDx, [ RDi ].Image_Element.Green
              Mov [ RDi ].Image_Element.Blue, Ah
              MovZX EAx, Color.Green
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              Mov [ RDi ].Image_Element.Green, Ah
             {$EndIf} {Faster2}
              @Over1:
             { Inc( X ) }
              Inc X
             { Inc( My_Offset ) }
              Inc My_Offset
             { If D < 0 then }
              Cmp D, 0
              JGE @Skip2
             { D := D + B }
              Mov EAx, B
              Jmp @Over2
             { else }
              @Skip2:
             { Inc( Y ) }
              Inc Y
             { Inc( My_Offset, X_Amount ) }
              Mov EBx, X_Amount
             { D := D + T }
              Mov EAx, T
              Add My_Offset, EBx
              @Over2:
              Add D, EAx
              Inc I
              Jmp @Loop
              @Out:
            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ]
          else
            Asm
              Mov RSi, My_Area
             { T := A - B }
              Mov EAx, A
              Mov EBx, B
              Mov RCx, RAx
              Sub ECx, EBx
              Mov T, ECx
             { D := A - ( B div 2 ) }
              SAR EBx, 1
              Sub EAx, EBx
              Mov D, EAx
             { For I := 0 to B do }
              Mov I, 0
              @Loop:
              Mov EAx, B
              Cmp I, EAx
              JG @Out
             { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
              Mov EAx, X
              Mov EBx, Y
              Test EAx, EAx
              JLE @Over1
              Test EBx, EBx
              JLE @Over1
              Cmp EAx, X_Amount
              JG @Out
              Cmp EBx, Y_Amount
              JG @Out
             { Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
              MovSXD RBx, My_Offset
              MovZX EAx, Color.Alpha
              LEA RDi, [ RSi + RBx * 4 - 4 ]
              Cmp Al, $FF
              JNE @Skip1
              Mov EAx, Color
              StoSD
              Jmp @Over1
              @Skip1:
             {$IfDef Faster2}
              Mov R8d, $100
              PMovZXBD Xmm0, Color
              Sub R8d, EAx
              PMovZXBD Xmm2, [ RDi ]
              MovD Xmm1, EAx
              MovD Xmm3, R8d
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
              Mov [ RDi ].Image_Element.Alpha, Al
              Sub EBx, EAx
              MovZX EDx, [ RDi ].Image_Element.Red
              MovZX EAx, Color.Red
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              MovZX EDx, [ RDi ].Image_Element.Blue
              Mov [ RDi ].Image_Element.Red, Ah
              MovZX EAx, Color.Blue
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              MovZX EDx, [ RDi ].Image_Element.Green
              Mov [ RDi ].Image_Element.Blue, Ah
              MovZX EAx, Color.Green
              IMul EDx, EBx
              IMul EAx, ECx
              Add EAx, EDx
              Mov [ RDi ].Image_Element.Green, Ah
             {$EndIf} {Faster2}
              @Over1:
             { Inc( Y ) }
              Inc Y
             { Inc( My_Offset, X_Amount ) }
              Mov EBx, X_Amount
              Add My_Offset, EBx
             { If D < 0 then }
              Cmp D, 0
              JGE @Skip2
             { D := D + A }
              Mov EAx, A
              Jmp @Over2
             { else }
              @Skip2:
             { Inc( X ) }
              Inc X
             { Inc( My_Offset ) }
              Inc My_Offset
             { D := D + T }
              Mov EAx, T
              @Over2:
              Add D, EAx
              Inc I
              Jmp @Loop
              @Out:
            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
        If A > B
          then
            Begin
              T := B - A;
              D := B - ( A div 2 );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
              T := A - B;
              D := A - ( B div 2 );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward up.

    This procedure attempts to draw a line in the
    forward upward direction across the image from
    one of the specified points to the other.

*************************************************)

    Procedure Image_Type.Line_Forward_Up( X, Y, A, B: LongInt; Color: Image_Element );
      Const
        Title = 'Image_Type.Line_Forward_Up';
      Var
        My_Area: DImage_Type_Pointer;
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
       {$IfNDef Optimize}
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
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
                        Inc( D, T );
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
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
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
              Asm
                Mov ESi, My_Area
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
                Mov T, ECx
                SAR EAx, 1
                Sub EBx, EAx
                Mov D, EBx
                Mov I, 0
                !Loop1:
                Mov EAx, A
                Cmp I, EAx
                JG !Out
                Mov EAx, X
                Cmp EAx, 0
                JLE !Over1
                Cmp EAx, X_Amount
                JG !Out
                Mov EBx, Y
                Cmp EBx, 0
                JLE !Over1
                Cmp EBx, Y_Amount
                JG !Over1
                Mov EBx, My_Offset
                MovZX EAx, byte ptr Color.Image_Element.Alpha
                Dec EBx
                LEA EDi, [ ESi + EBx * 4 ]
                Cmp Al, $FF
                JNE !Skip1
                Mov EAx, Color
                StoSD
                Jmp !Over1
                !Skip1:
                Mov Bx, $100
                Mov Cl, Al
                Sub Bx, Ax
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Ch, Bl
                Mov Al, Color.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul Ch
                Add Bx, Ax
                Mov Al, Color.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul Ch
                Add Bx, Ax
                Mov Al, Color.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul Ch
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                !Over1:
                Inc dword ptr X
                Inc dword ptr My_Offset
                Cmp D, 0
                JGE !Skip2
                Mov EAx, B
                Jmp !Over2
                !Skip2:
                Dec dword ptr Y
                Mov EBx, X_Amount
                Mov EAx, T
                Sub My_Offset, EBx
                !Over2:
                Add D, EAx
                Cmp Y, 0
                JL !Out
                Inc dword ptr I
                Jmp !Loop1
                !Out:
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
              Asm
                Mov ESi, My_Area
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
                Mov T, ECx
                SAR EBx, 1
                Sub EAx, EBx
                Mov D, EAx
                Mov I, 0
                !Loop1:
                Mov EAx, B
                Cmp I, EAx
                JG !Out
                Mov EAx, X
                Cmp EAx, 0
                JLE !Over1
                Cmp EAx, X_Amount
                JG !Out
                Mov EBx, Y
                Cmp EBx, 0
                JLE !Over1
                Cmp EBx, Y_Amount
                JG !Over1
                Mov EBx, My_Offset
                MovZX EAx, byte ptr Color.Image_Element.Alpha
                Dec EBx
                LEA EDi, [ ESi + EBx * 4 ]
                Cmp Al, $FF
                JNE !Skip1
                Mov EAx, Color
                StoSD
                Jmp !Over1
                !Skip1:
                Mov Bx, $100
                Mov Cl, Al
                Sub Bx, Ax
                Mov [ EDi ].Image_Element.Alpha, Al
                Mov Ch, Bl
                Mov Al, Color.Image_Element.Red
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Red
                Mul Ch
                Add Bx, Ax
                Mov Al, Color.Image_Element.Blue
                Mov [ EDi ].Image_Element.Red, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Blue
                Mul Ch
                Add Bx, Ax
                Mov Al, Color.Image_Element.Green
                Mov [ EDi ].Image_Element.Blue, Bh
                Mul Cl
                Mov EBx, EAx
                Mov Al, [ EDi ].Image_Element.Green
                Mul Ch
                Add Bx, Ax
                Mov [ EDi ].Image_Element.Green, Bh
                !Over1:
                Dec dword ptr Y
                Mov EBx, X_Amount
                Sub My_Offset, EBx
                Cmp D, 0
                JGE !Skip2
                Mov EAx, A
                Jmp !Over2
                !Skip2:
                Inc dword ptr X
                Inc dword ptr My_Offset
                Mov EAx, T
                !Over2:
                Add D, EAx
                Cmp Y, 0
                JL !Out
                Inc dword ptr I
                Jmp !Loop1
                !Out:
              End;
            End;
       {$Else}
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
              Asm
                PushAD
                Mov ESi, My_Area
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EBx
                Sub ECx, EAx
                Mov T, ECx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Sub EBx, EAx
                Mov D, EBx
               { For I := 0 to A do }
                Mov I, 0
                @Loop:
                Mov EAx, A
                Cmp I, EAx
                JG @Out
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JLE @Over1
                Test EBx, EBx
                JLE @Over1
                Cmp EAx, X_Amount
                JG @Out
                Cmp EBx, Y_Amount
                JG @Over1
                Mov EBx, My_Offset
                MovZX EAx, Color.Alpha
                LEA EDi, [ ESi + EBx * 4 - 4 ]
                Cmp Al, $FF
                JNE @Skip1
                Mov EAx, Color
                StoSD
                Jmp @Over1
                @Skip1:
               { Blend_Destination := $100 - Blend_Source }
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                @Over1:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JGE @Skip2
               { D := D + B }
                Mov EAx, B
                Jmp @Over2
               { else }
                @Skip2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
               { D := D + T }
                Mov EAx, T
                Sub My_Offset, EBx
                @Over2:
                Add D, EAx
               { If Y < 0 then exit }
                Cmp Y, 0
                JL @Out
                Inc I
                Jmp @Loop
                @Out:
                PopAD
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
              Asm
                PushAD
                Mov ESi, My_Area
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov ECx, EAx
                Sub ECx, EBx
                Mov T, ECx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Sub EAx, EBx
                Mov D, EAx
               { For I := 0 to B do }
                Mov I, 0
                @Loop:
                Mov EAx, B
                Cmp I, EAx
                JG @Out
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JLE @Over1
                Test EBx, EBx
                JLE @Over1
                Cmp EAx, X_Amount
                JG @Out
                Cmp EBx, Y_Amount
                JG @Over1
                Mov EBx, My_Offset
                MovZX EAx, Color.Alpha
                LEA EDi, [ ESi + EBx * 4 - 4 ]
                Cmp Al, $FF
                JNE @Skip1
                Mov EAx, Color
                StoSD
                Jmp @Over1
                @Skip1:
               { Blend_Destination := $100 - Blend_Source }
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
                MovZX EAx, Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Blue
               { Destination.Red := byte( Calculate_Red shr 8 ) }
                Mov [ EDi ].Image_Element.Red, Ah
                MovZX EAx, Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Green
               { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                Mov [ EDi ].Image_Element.Blue, Ah
                MovZX EAx, Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
               { Destination.Green := byte( Calculate_Green shr 8 ) }
                Mov [ EDi ].Image_Element.Green, Ah
                @Over1:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JGE @Skip2
               { D := D + A }
                Mov EAx, A
                Jmp @Over2
               { else }
                @Skip2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                @Over2:
                Add D, EAx
               { If Y < 0 then Exit }
                Cmp Y, 0
                JL @Out
                Inc I
                Jmp @Loop
                @Out:
                PopAD
              End;
            End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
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
              Asm
                Mov RSi, My_Area
               { T := B - A }
                Mov EAx, A
                Mov EBx, B
                Mov RCx, RBx
                Sub ECx, EAx
                Mov T, ECx
               { D := B - ( A div 2 ) }
                SAR EAx, 1
                Sub EBx, EAx
                Mov D, EBx
               { For I := 0 to A do }
                Mov I, 0
                @Loop:
                Mov EAx, A
                Cmp I, EAx
                JG @Out
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JLE @Over1
                Test EBx, EBx
                JLE @Over1
                Cmp EAx, X_Amount
                JG @Out
                Cmp EBx, Y_Amount
                JG @Over1
                MovSXD RBx, My_Offset
                MovZX EAx, Color.Alpha
                LEA RDi, [ RSi + RBx * 4 - 4 ]
                Cmp Al, $FF
                JNE @Skip1
                Mov EAx, Color
                StoSD
                Jmp @Over1
                @Skip1:
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, Color
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Blue
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Green
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over1:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JGE @Skip2
               { D := D + B }
                Mov EAx, B
                Jmp @Over2
               { else }
                @Skip2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
               { D := D + T }
                Mov EAx, T
                Sub My_Offset, EBx
                @Over2:
                Add D, EAx
               { If Y < 0 then exit }
                Cmp Y, 0
                JL @Out
                Inc I
                Jmp @Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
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
{$IfnDef Old}
              Asm
                Mov RSi, My_Area
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov RCx, RAx
                Sub ECx, EBx
                Mov T, ECx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Sub EAx, EBx
                Mov D, EAx
               { For I := 0 to B do }
                Mov I, 0
                @Loop:
                Mov EAx, B
                Cmp I, EAx
                JG @Out
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Cmp EAx, 0
                JLE @Over1
                Cmp EAx, X_Amount
                JG @Out
                Mov EBx, Y
                Cmp EBx, 0
                JLE @Over1
                Cmp EBx, Y_Amount
                JG @Over1
                MovSXD RBx, My_Offset
                MovZX EAx, Color.Alpha
                LEA RDi, [ RSi + RBx * 4 - 4 ]
                Cmp Al, $FF
                JNE @Skip1
                Mov EAx, Color
                StoSD
                Jmp @Over1
                @Skip1:
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, Color
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Blue
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Green
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over1:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JGE @Skip2
               { D := D + A }
                Mov EAx, A
                Jmp @Over2
               { else }
                @Skip2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                @Over2:
                Add D, EAx
               { If Y < 0 then Exit }
                Cmp Y, 0
                JL @Out
                Inc I
                Jmp @Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
{$Else}
              Asm
                Mov RSi, My_Area
               { T := A - B }
                Mov EAx, A
                Mov EBx, B
                Mov RCx, RAx
                Sub ECx, EBx
                Mov T, ECx
               { D := A - ( B div 2 ) }
                SAR EBx, 1
                Sub EAx, EBx
                Mov D, EAx
               { For I := 0 to B do }
                Mov I, 0
                @Loop:
                Mov EAx, B
                Cmp I, EAx
                JG @Out
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JLE @Over1
                Test EBx, EBx
                JLE @Over1
                Cmp EAx, X_Amount
                JG @Out
                Cmp EBx, Y_Amount
                JG @Over1
                MovSXD RBx, My_Offset
                MovZX EAx, Color.Alpha
                LEA RDi, [ RSi + RBx * 4 - 4 ]
                Cmp Al, $FF
                JNE @Skip1
                Mov EAx, Color
                StoSD
                Jmp @Over1
                @Skip1:
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, Color
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
                MovZX EAx, Color.Red
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Blue
                Mov [ RDi ].Image_Element.Red, Ah
                MovZX EAx, Color.Blue
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                MovZX EDx, [ RDi ].Image_Element.Green
                Mov [ RDi ].Image_Element.Blue, Ah
                MovZX EAx, Color.Green
                IMul EDx, EBx
                IMul EAx, ECx
                Add EAx, EDx
                Mov [ RDi ].Image_Element.Green, Ah
               {$EndIf} {Faster2}
                @Over1:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JGE @Skip2
               { D := D + A }
                Mov EAx, A
                Jmp @Over2
               { else }
                @Skip2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                @Over2:
                Add D, EAx
               { If Y < 0 then Exit }
                Cmp Y, 0
                JL @Out
                Inc I
                Jmp @Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
{$EndIf}
            End;
       {$Else}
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
              T := B - A;
              D := B - ( A div 2 );
              For I := 0 to A do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
                        Inc( D, T );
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
              T := A - B;
              D := A - ( B div 2 );
              For I := 0 to B do
                Begin
                  If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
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
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal draw line.

    This procedure draws a line across the image
    of the specified color from one of the defined
    points to the other.

*************************************************)

    Procedure Image_Type.Internal_Draw_Line( X1, Y1, X2, Y2: LongInt; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Draw_Line';
      Var
        A,
        B: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Color.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: transparent' );
             {$EndIf}
              Exit;
            End;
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

  Procedure:  Image type - Internal horizontal draw line.

    This procedure draws a horizontal line across the image
    of the specified color starting at the specified point.

***********************************************************)

    Procedure Image_Type.Internal_Draw_Horizontal_Line( X, Y, Length: LongInt; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Draw_Horizontal_Line';
      Var
       {$IfDef Optimize}
        My_Area: DImage_Type_Pointer;
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
       {$Else}
        Indexer: LongInt;
       {$EndIf} {Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        For Indexer := 0 to Pred( Length ) do
          Internal_Put_Pixel( X + Indexer, Y, Color );
       {$Else}
        X_Amount := X_Area;
        Y_Amount := Y_Area;
        My_Area := Image_Area;
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          ClD
          Mov EAx, Y
          Cmp EAx, 0
          JLE !Done
          Cmp EAx, Y_Amount
          JG !Done
          Cmp Color.Image_Element.Alpha, 0
          JE !Done
          Dec EAx
          Mul dword ptr X_Amount
          Mov ESi, X
          Add ESi, EAx
          Mov EBx, My_Area
          Dec ESi
          LEA EDi, [ EBx + ESi * 4  ]
          Cmp Length, 0
          JLE !Done
          !While1:
          Mov EAx, X
          Cmp EAx, 0
          JLE !Over
          Cmp EAx, X_Amount
          JG !Over
          MovZX EAx, byte ptr Color.Image_Element.Alpha
          Cmp Al, $FF
          JNE !Skip
          Mov EAx, Color
          StoSD
          Jmp !Over
          !Skip:
          Mov Bx, $100
          Mov Cl, Al
          Sub Bx, Ax
          Mov [ EDi ].Image_Element.Alpha, Al
          Mov Ch, Bl
          Mov Al, Color.Image_Element.Red
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Red
          Mul Ch
          Add EBx, EAx
          Mov Al, Color.Image_Element.Blue
          Mov [ EDi ].Image_Element.Red, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Blue
          Mul Ch
          Add Bx, Ax
          Mov Al, Color.Image_Element.Green
          Mov [ EDi ].Image_Element.Blue, Bh
          Mul Cl
          Mov EBx, EAx
          Mov Al, [ EDi ].Image_Element.Green
          Mul Ch
          Add Bx, Ax
          Mov [ EDi ].Image_Element.Green, Bh
          Add EDi, 4
          !Over:
          Inc dword ptr X
          Dec dword ptr Length
          JG !While1
          !Done:
        End;
       {$Else}
        Asm
          PushAD
          ClD
         { If ( Y > 0 ) and ( Y <= Y_Amount ) and ( Color.Alpha <> 0 ) then }
          Mov EAx, Y
          Test EAx, EAx
          JLE @Done
          Cmp EAx, Y_Amount
          JG @Done
          Cmp Color.Alpha, 0
          JE @Done
         { My_Offset := ( Pred( Y ) * X_Amount ) + X }
          Dec EAx
          Mul X_Amount
          Mov ESi, X
          Add ESi, EAx
          Mov EBx, My_Area
          LEA EDi, [ EBx + ESi * 4 - 4 ]
         { While Length > 0 do }
          Cmp Length, 0
          JLE @Done
          @While:
         { If ( X > 0 ) and ( X <= X_Amount ) then }
          Mov EAx, X
          Test EAx, EAx
          JLE @Over
          Cmp EAx, X_Amount
          JG @Over
         {Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
          MovZX EAx, Color.Alpha
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Over
          @Skip:
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          Add EDi, 4
          @Over:
         { Inc( X ) }
          Inc X
         { Dec( Length ) }
          Dec Length
          JG @While
          @Done:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { If ( Y > 0 ) and ( Y <= Y_Amount ) and ( Color.Alpha <> 0 ) then }
          MovZX RAx, Y
          MovSXD RSi, X
          Test EAx, EAx
          JLE @Done
          Cmp EAx, Y_Amount
          JG @Done
          Cmp Color.Alpha, 0
          JE @Done
         { My_Offset := ( Pred( Y ) * X_Amount ) + X }
          Dec EAx
          Mov R9d, Length
          Mul X_Amount
          Mov RBx, My_Area
          LEA RSi, [ RSi + RAx - 1 ]
          ClD
          LEA RDi, [ RBx + RSi * 4 ]
         {$IfDef Prefetch}
          Prefetch [ RDi ]
         {$EndIf}
         { While Length > 0 do }
          Test R9d, R9d
          JLE @Done
          @While:
         {$IfDef Prefetch}
          Prefetch [ RDi + 4 ]
         {$EndIf}
         { If ( X > 0 ) and ( X <= X_Amount ) then }
          Mov EAx, X
          Test EAx, EAx
          JLE @Over
          Cmp EAx, X_Amount
          JG @Over
         {Internal_Blend_Color( My_Area^[ My_Offset ], Color ) }
          MovZX EAx, Color.Alpha
          Cmp Al, $FF
          JNE @Skip
          Mov EAx, Color
          StoSD
          Jmp @Over
          @Skip:
         {$IfDef Faster2}
          Mov R8d, $100
          PMovZXBD Xmm0, Color
          Sub R8d, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, R8d
          Db $66, $0F, $70, $C9, 0  { PShufD Xmm1,Xmm1,0 }
          Db $66, $0F, $70, $DB, 0  { PShufD Xmm3,Xmm3,0 }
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
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
          MovZX EAx, Color.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Blue
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, Color.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ RDi ].Image_Element.Green
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, Color.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster2}
          Add RDi, 4
          @Over:
         { Inc( X ) }
          Inc X
         { Dec( Length ) }
          Dec R9d
          JG @While
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Y > 0 ) and ( Y <= Y_Amount ) and ( Color.Alpha <> 0 ) then *)
          LdR R0, Y
          LdR R1, Y_Amount
          Cmp R0, #0
          BLE .LOut
          LdRB R2, Color.Alpha
          Cmp R0, R1
          BGt .LOut
          Cmp R2, #0
          BEq .LOut
         (* My_Offset := ( Pred( Y ) * X_Amount ) + X *)
          LdR R6, X
          LdR R9, X_Amount
          Sub R0, R0, #1
          MlA R7, R0, R9, R6
          LdR R8, Length
          Sub R7, R7, #1
         (* While Length > 0 do *)
          Cmp R8, #0
          BLE .LOut
          .Loop:
         (* If ( X > 0 ) and ( X <= X_Amount ) then *)
          Cmp R6, #0
          BLE .LSkip
          Cmp R6, R9
          BGt .LSkip
         (* Internal_Blend_Color( My_Area^[ My_Offset ], Color ) *)
          LdR R2, My_Area
          LdRB R5, Color.Alpha
          Add R2, R2, R7, LSL #2
         (* If Color.Alpha = $FF then *)
          Cmp R5, #0xFF
          BNE .LOver
         (* Destination^ := Color *)
          LdR R0, Color
          StR R0, [ R2 ]
          B .LSkip
         (* Else *)
          .LOver:
         (* Blend_Destination := $100 - Color.Alpha *)
          RSb R4, R5, #0x100
         (* Destination^.Alpha := Color.Alpha *)
          StRB R5, [ R2, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, Color.Red
          LdRB R1, [ R2, Image_Element.Red ]
          Mul R3, R0, R5
          MLA R3, R1, R4, R3
         (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, Color.Blue
          LdRB R1, [ R2, Image_Element.Blue ]
          Mul R3, R0, R5
          MLA R3, R1, R4, R3
         (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, Color.Green
          LdRB R1, [ R2, Image_Element.Green ]
          Mul R3, R0, R5
          MLA R3, R1, R4, R3
         (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
          LSR R3, R3, #8
          StRB R3, [ R2, Image_Element.Green ]
          .LSkip:
         (* Inc( X ) *)
          Add R6, R6, #1
         (* Inc( My_Offset ) *)
          Add R7, R7, #1
         (* Dec( Length ) *)
          SubS R8, R8, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Y > 0 ) and ( Y <= Y_Amount ) and ( Color.Alpha <> 0 ) then *)
          LdR W0, Y
          LdR W1, Y_Amount
          LdRB W2, Color.Alpha
          Cmp W0, WZR
          B.LE .LOut
          Cmp W0, W1
          B.Gt .LOut
          CBZ W2, .LOut
         (* My_Offset := ( Pred( Y ) * X_Amount ) + X *)
          LdRSW X6, X
          LdR W8, Length
          LdR W9, X_Amount
          Sub W0, W0, #1
          Sub X6, X6, #1
          UMAddL X7, W0, W9, X6
         (* While Length > 0 do *)
          Cmp W8, WZR
          B.LE .LOut
          LdRB W5, Color.Alpha
          LdR X10, My_Area
          LdR W11, Color
          .Loop:
         (* If ( X > 0 ) and ( X <= X_Amount ) then *)
          Cmp X6, XZR
          B.LE .LSkip
          Cmp X6, X9
          B.Gt .LSkip
         (* Internal_Blend_Color( My_Area^[ My_Offset ], Color ) *)
          Add X2, X10, X7, LSL #2
         (* If Color.Alpha = $FF then *)
          Cmp X5, #0xFF
          B.NE .LOver
         (* Destination^ := Color *)
          StR W11, [ X2 ]
          B .LSkip
         (* Else *)
          .LOver:
          Mov W4, #0x100
         {$IfDef Faster3}
          LdR S0, Color
          Sub W4, W4, W5
          LdR S1, [ X2 ]
         {$IfDef Neon}
          Dup V2.8B, W5
          Dup V3.8B, W4
          UMulL V0.8H, V0.8B, V2.8B
          UMulL V1.8H, V1.8B, V3.8B
          AddHN V0.8B, V0.8H, V1.8H
         {$Else}
          .Long 0x0E010CA2  (* Dup V2.8B,W5 *)
          .Long 0x0E010C83  (* Dup V3.8B,W4 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X2 ]
          StRB W5, [ X2, Image_Element.Alpha ]
         {$Else}
         (* Destination^.Alpha := Color.Alpha *)
          StRB W5, [ X2, Image_Element.Alpha ]
         (* Blend_Destination := $100 - Color.Alpha *)
          Sub W4, W4, W5
         (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, Color.Red
          LdRB W1, [ X2, Image_Element.Red ]
          Mul W3, W0, W5
          MAdd W3, W1, W4, W3
         (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, Color.Blue
          LdRB W1, [ X2, Image_Element.Blue ]
          Mul W3, W0, W5
          MAdd W3, W1, W4, W3
         (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, Color.Green
          LdRB W1, [ X2, Image_Element.Green ]
          Mul W3, W0, W5
          MAdd W3, W1, W4, W3
         (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
          LSR W3, W3, #8
          StRB W3, [ X2, Image_Element.Green ]
         {$EndIf}
          .LSkip:
         (* Inc( X ) *)
          Add X6, X6, #1
         (* Inc( My_Offset ) *)
          Add X7, X7, #1
         (* Dec( Length ) *)
          SubS W8, W8, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'W5', 'X6', 'X7', 'X8', 'X9', 'X10', 'W11', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        If ( Y > 0 ) and ( Y <= Y_Amount ) and ( Color.Alpha <> 0 )
          then
            Begin
              My_Offset := ( Pred( Y ) * X_Amount ) + X;
              While Length > 0 do
                Begin
                  If ( X > 0 ) and ( X <= X_Amount )
                    then
                      Internal_Blend_Color( My_Area^[ My_Offset ], Color );
                  Inc( X );
                  Inc( My_Offset );
                  Dec( Length );
                End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-Dimensional line.

    This procedure draws a line across the 3-dimensional
    image from one specified point to the other, while
    taking into account the z-buffer values.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Line( X1, Y1: LongInt; Z1: ZBuffer_Element; X2, Y2: LongInt;
                                                Z2: ZBuffer_Element; Color: Image_Element );
      Const
        Title = 'Image_Type.Internal_Draw_3D_Line';
      Var
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
        My_X,
        My_Y,
        My_Z,
        Delta_X,
        Delta_Y,
        Delta_Z: Double;
        Area_Pointer: DImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        Value_Z: ZBuffer_Element;
        Max,
        Hold,
        Indexer,
        Max_All,
        Integer_X,
        Integer_Y,
        Hold_X_Area,
        Hold_Y_Area: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Hold_X_Area := X_Area;
        Hold_Y_Area := Y_Area;
       { Check the parameters }
        If ( ( X1 < 0 ) and ( X2 < 0 ) ) or ( ( X1 > Hold_X_Area ) and ( X2 > Hold_X_Area ) ) or
           ( ( Y1 < 0 ) and ( Y2 < 0 ) ) or ( ( Y1 > Hold_Y_Area ) and ( Y2 > Hold_Y_Area ) ) or
           ( Z1 <= 0.0 ) or ( Z2 <= 0.0 ) or ( Color.Alpha = 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Out of range!' );
             {$EndIf}
              Exit;
            End;
        Try
          Max := Abs( X2 - X1 );
          If Abs( Y2 - Y1 ) > Max
            then
              Max := Abs( Y2 - Y1 );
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
                Area_Pointer := Image_Area;
                ZBuffer_Pointer := ZBuffer;
                Max_All := Hold_X_Area * Hold_Y_Area;
               {$IfNDef Optimize}
                For Indexer := 0 to Pred( Max ) do
                  Begin
                    Integer_X := Trunc( My_X );
                    Integer_Y := Trunc( My_Y );
                    If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X <= Hold_X_Area )
                      then
                        Begin
                          Value_Z := 1.0 / My_Z;
                          Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                          If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z )
                            then
                              Begin
                                ZBuffer_Pointer^[ Hold ] := Value_Z;
                                Internal_Blend_Color( Area_Pointer^[ Hold ], Color );
                              End;
                        End;
                    My_X := My_X + Delta_X;
                    My_Y := My_Y + Delta_Y;
                    My_Z := My_Z + Delta_Z
                  End;
               {$Else}
               {$IfDef Intel32}
                Asm
                 { Integer_X := Trunc( My_X ) }
                  FLd My_X
                  FIStP Integer_X
                 { Integer_Y := Trunc( My_Y ) }
                  FLd My_Y
                  FIStP Integer_Y
                  FWait
                End;
                For Indexer := 0 to Pred( Max ) do
                  Begin
                    If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and
                       ( Integer_Y <= Hold_Y_Area ) and ( Integer_X <= Hold_X_Area )
                      then
                        Begin
                         {$IfDef SpeedPascal}
                          Asm
                            FLd1
                            FLd My_Z
                            FDiv
                            FStP Value_Z
                            FWait
                          End;
                         {$Else}
                          Asm
                           { Value_Z := 1.0 / My_Z }
                            FLd1
                            FDiv My_Z
                            FStP Value_Z
                            FWait
                          End;
                         {$EndIf} {SP}
                          Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                          If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z )
                            then
                              Begin
                                ZBuffer_Pointer^[ Hold ] := Value_Z;
                                Internal_Blend_Color( Area_Pointer^[ Hold ], Color );
                              End;
                        End;
                   {$IfDef SpeedPascal}
                    Asm
                      FLd My_X
                      FLd Delta_X
                      FAdd
                      FISt Integer_X
                      FStP My_X
                      FLd My_Y
                      FLd Delta_Y
                      FAdd
                      FISt Integer_Y
                      FStP My_Y
                      FLd My_Z
                      FLd Delta_Z
                      FAdd
                      FStP My_Z
                      FWait
                    End;
                   {$Else}
                    Asm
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
                      FStP My_Z
                      FWait
                    End;
                   {$EndIf} {SP}
                  End;
               {$Else}
               {$IfDef AMD64}
                Asm
                 { Integer_X := Trunc( My_X ) }
                  MovSD Xmm0, My_X
                 { Integer_Y := Trunc( My_Y ) }
                  MovSD Xmm1, My_Y
                  CvtSD2SI EAx, Xmm0
                  CvtSD2SI EBx, Xmm1
                  Mov Integer_X, EAx
                  Mov Integer_Y, EBx
                End [ 'RAx', 'RBx', 'Xmm0', 'Xmm1' ];
                For Indexer := 0 to Pred( Max ) do
                  Begin
                    If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X <= Hold_X_Area )
                      then
                        Begin
                          Value_Z := 1.0 / My_Z;
                          Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                          If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z )
                            then
                              Begin
                                ZBuffer_Pointer^[ Hold ] := Value_Z;
                                Internal_Blend_Color( Area_Pointer^[ Hold ], Color );
                              End;
                        End;
                    Asm
                     { My_X := My_X + Delta_X }
                      MovSD Xmm0, My_X
                     { My_Y := My_Y + Delta_Y }
                      MovSD Xmm1, My_Y
                     { My_Z := My_Z + Delta_Z }
                      MovSD Xmm2, My_Z
                      AddSD Xmm0, Delta_X
                      AddSD Xmm1, Delta_Y
                      AddSD Xmm2, Delta_Z
                     { Integer_X := Trunc( My_X ) }
                      CvtSD2SI EAx, Xmm0
                     { Integer_Y := Trunc( My_Y ) }
                      CvtSD2SI EBx, Xmm1
                      MovSD My_X, Xmm0
                      MovSD My_Y, Xmm1
                      MovSD My_Z, Xmm2
                      Mov Integer_X, EAx
                      Mov Integer_Y, EBx
                    End [ 'RAx', 'RBx', 'Xmm0', 'Xmm1', 'Xmm2' ];
                  End;
               {$Else}
               {$IfDef Arm32}
                Hold1 := 1.0;
                Integer_X := Trunc( My_X );
                Integer_Y := Trunc( My_Y );
               {$IfDef VFP}
                Asm
                 (* For Indexer := 0 to Pred( Max ) do *)
                  Mov R7, #0
                  LdR R8, Max
                  Cmp R7, R8
                  BGE .LDone
                  FLdD D2, Hold1
                  FLdD D3, My_Z
                  FLdD D5, Delta_Z
                  FLdD D6, Delta_X
                  FLdD D7, Delta_Y
                  .LRepeat:
                 (* If ( Integer_Y > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X > 0 ) and ( Integer_X <= Hold_X_Area ) then *)
                  LdR R0, Integer_Y
                  LdR R1, Integer_X
                  LdR R2, Hold_X_Area
                  LdR R3, Hold_Y_Area
                  Cmp R0, #0
                  BLE .LSkip
                  Cmp R1, #0
                  BLE .LSkip
                  Cmp R0, R3
                  BGt .LSkip
                  Cmp R1, R2
                  BGt .LSkip
                 (* Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X *)
                  Sub R0, R0, #1
                  MlA R6, R0, R2, R1
                 (* Value_Z := Hold1 / My_Z *)
                  FDivD D0, D2, D3
                 (* If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z ) then *)
                  LdR R0, Max_All
                  Cmp R6, #0
                  BLE .LSkip
                  Cmp R6, R0
                  BGt .LSkip
                  LdR R1, ZBuffer_Pointer
                  Sub R6, R6, #1
                  Add R1, R1, R6, LSL #2
                  FCvtSD S0, D0
                  FLdS S1, [ R1 ]
                  FCmpS S1, S0
                  FMStat
                  BLE .LSkip
                 (* ZBuffer_Pointer^[ Hold ] := Value_Z *)
                  FStS S0, [ R1 ]
                 (* Internal_Blend_Color( Area_Pointer^[ Hold ], Color ) *)
                  LdR R2, Area_Pointer
                  LdRB R5, Color.Alpha
                  Add R2, R2, R6, LSL #2
                  Cmp R5, #0
                  BEq .LSkip
                 (* If Color.Alpha = $FF then *)
                  Cmp R5, #0xFF
                  BNE .LOver
                 (* Destination^ := Color *)
                  LdR R0, Color
                  StR R0, [ R2 ]
                  B .LSkip
                 (* Else *)
                  .LOver:
                 (* Blend_Destination := $100 - Color.Alpha *)
                  RSb R4, R5, #0x100
                 (* Destination^.Alpha := Color.Alpha *)
                  StRB R5, [ R2, Image_Element.Alpha ]
                 (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
                  LdRB R0, Color.Red
                  LdRB R1, [ R2, Image_Element.Red ]
                  Mul R3, R0, R5
                  MLA R3, R1, R4, R3
                 (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
                  LSR R3, R3, #8
                  StRB R3, [ R2, Image_Element.Red ]
                 (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
                  LdRB R0, Color.Blue
                  LdRB R1, [ R2, Image_Element.Blue ]
                  Mul R3, R0, R5
                  MLA R3, R1, R4, R3
                 (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
                  LSR R3, R3, #8
                  StRB R3, [ R2, Image_Element.Blue ]
                 (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
                  LdRB R0, Color.Green
                  LdRB R1, [ R2, Image_Element.Green ]
                  Mul R3, R0, R5
                  MLA R3, R1, R4, R3
                 (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
                  LSR R3, R3, #8
                  StRB R3, [ R2, Image_Element.Green ]
                  .LSkip:
                 (* My_X := My_X + Delta_X *)
                  FLdD D0, My_X
                 (* My_Y := My_Y + Delta_Y *)
                  FLdD D1, My_Y
                  FAddD D0, D0, D6
                  FAddD D1, D1, D7
                  FStD D0, My_X
                  FStD D1, My_Y
                 (* Integer_X := Trunc( My_X ) *)
                  FtoSID S0, D0
                 (* Integer_Y := Trunc( My_Y ) *)
                  FtoSID S1, D1
                  FStS S0, Integer_X
                  FStS S1, Integer_Y
                 (* My_Z := My_Z + Delta_Z *)
                  FAddD D3, D3, D5
                  Add R7, R7, #1
                  Cmp R7, R8
                  BLt .LRepeat
                  .LDone:
                  FStD D3, My_Z
                End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'D0', 'D1', 'D2', 'D3', 'D5', 'D6', 'D7' ];
               {$Else}
                For Indexer := 0 to Pred( Max ) do
                  Begin
                    If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X <= Hold_X_Area )
                      then
                        Begin
                          Value_Z := Hold1 / My_Z;
                          Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                          If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z )
                            then
                              Begin
                                ZBuffer_Pointer^[ Hold ] := Value_Z;
                                Internal_Blend_Color( Area_Pointer^[ Hold ], Color );
                              End;
                        End;
                    My_X := My_X + Delta_X;
                    Integer_X := Trunc( My_X );
                    My_Y := My_Y + Delta_Y;
                    Integer_Y := Trunc( My_Y );
                    My_Z := My_Z + Delta_Z
                  End;
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
                Hold1 := 1.0;
                Integer_X := Trunc( My_X );
                Integer_Y := Trunc( My_Y );
                Asm
                 (* For Indexer := 0 to Pred( Max ) do *)
                  Mov W7, WZR
                  LdR W8, Max
                  LdR W9, Hold_X_Area
                  LdR W10, Hold_Y_Area
                  LdR X11, ZBuffer_Pointer
                  LdR X12, Area_Pointer
                  LdR W13, Integer_X
                  LdR W14, Integer_Y
                  Cmp W7, W8
                  B.GE .LDone
                  LdR D4, Hold1
                  LdR D5, Delta_Z
                  LdR D6, Delta_X
                  LdR D7, Delta_Y
                  LdR D8, My_Z
                  .LRepeat:
                 (* If ( Integer_Y > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X > 0 ) and ( Integer_X <= Hold_X_Area ) then *)
                  Cmp W13, WZR
                  B.LE .LSkip
                  Cmp W14, WZR
                  B.LE .LSkip
                  Cmp W13, W9
                  B.Gt .LSkip
                  Cmp W14, W10
                  B.Gt .LSkip
                 (* Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X *)
                  Sub W0, W14, #1
                  MAdd W6, W0, W9, W13
                 (* Value_Z := Hold1 / My_Z *)
                  FDiv D0, D4, D8
                 (* If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z ) then *)
                  LdR W0, Max_All
                  Cmp W6, WZR
                  B.LE .LSkip
                  Cmp W6, W0
                  B.Gt .LSkip
                  Sub W6, W6, #1
                  Add X1, X11, X6, LSL #2
                  FCvt S0, D0
                  LdR S1, [ X1 ]
                  FCmp S1, S0
                  B.LE .LSkip
                 (* ZBuffer_Pointer^[ Hold ] := Value_Z *)
                  StR S0, [ X1 ]
                 (* Internal_Blend_Color( Area_Pointer^[ Hold ], Color ) *)
                  LdRB W5, Color.Alpha
                  Add X2, X12, X6, LSL #2
                  CBZ W5, .LSkip
                 (* If Color.Alpha = $FF then *)
                  Cmp W5, #0xFF
                  B.NE .LOver
                 (* Destination^ := Color *)
                  LdR W0, Color
                  StR W0, [ X2 ]
                  B .LSkip
                 (* Else *)
                  .LOver:
                  Mov W4, #0x100
                 {$IfDef Faster3}
                  LdR S0, Color
                  LdR S1, [ X2 ]
                  Sub W4, W4, W5
                 {$IfDef Neon}
                  Dup V2.8B, W5
                  Dup V3.8B, W4
                  UMulL V0.8H, V0.8B, V2.8B
                  UMulL V1.8H, V1.8B, V3.8B
                  AddHN V0.8B, V0.8H, V1.8H
                 {$Else}
                  .Long 0x0E010CA2  (* Dup V2.8B,W5 *)
                  .Long 0x0E010C83  (* Dup V3.8B,W4 *)
                  .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                  .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                  .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                 {$EndIf}
                  StR S0, [ X2 ]
                  StRB W5, [ X2, Image_Element.Alpha ]
                 {$Else}
                 (* Blend_Destination := $100 - Color.Alpha *)
                  Sub W4, W4, W5
                 (* Destination^.Alpha := Color.Alpha *)
                  StRB W5, [ X2, Image_Element.Alpha ]
                 (* Calculate_Red := ( Source.Red * Color.Alpha ) + ( Destination.Red * Blend_Destination ) *)
                  LdRB W0, Color.Red
                  LdRB W1, [ X2, Image_Element.Red ]
                  Mul W3, W0, W5
                  MAdd W3, W1, W4, W3
                 (* Destination^.Red := byte( Calculate_Red shr 8 ) *)
                  LSR W3, W3, #8
                  StRB W3, [ X2, Image_Element.Red ]
                 (* Calculate_Blue := ( Source.Blue * Color.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
                  LdRB W0, Color.Blue
                  LdRB W1, [ X2, Image_Element.Blue ]
                  Mul W3, W0, W5
                  MAdd W3, W1, W4, W3
                 (* Destination^.Blue := byte( Calculate_Blue shr 8 ) *)
                  LSR W3, W3, #8
                  StRB W3, [ X2, Image_Element.Blue ]
                 (* Calculate_Green := ( Source.Green * Color.Alpha ) + ( Destination.Green * Blend_Destination ) *)
                  LdRB W0, Color.Green
                  LdRB W1, [ X2, Image_Element.Green ]
                  Mul W3, W0, W5
                  MAdd W3, W1, W4, W3
                 (* Destination^.Green := byte( Calculate_Green shr 8 ) *)
                  LSR W3, W3, #8
                  StRB W3, [ X2, Image_Element.Green ]
                 {$EndIf}
                  .LSkip:
                 (* My_X := My_X + Delta_X *)
                  LdR D0, My_X
                 (* My_Y := My_Y + Delta_Y *)
                  LdR D1, My_Y
                  FAdd D0, D0, D6
                  FAdd D1, D1, D7
                  StR D0, My_X
                  StR D1, My_Y
                 (* Integer_X := Trunc( My_X ) *)
                  FCvTZS W13, D0
                 (* Integer_Y := Trunc( My_Y ) *)
                  FCvTZS W14, D1
                 (* My_Z := My_Z + Delta_Z *)
                  FAdd D8, D8, D5
                  Add W7, W7, #1
                  Cmp W7, W8
                  B.Lt .LRepeat
                  .LDone:
                  StR D8, My_Z
                End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'W7', 'W8', 'W9', 'W10', 'X11', 'X12', 'W13', 'W14',
                      'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'Q0', 'Q1', 'Q2', 'Q3' ];
               {$Else}
                Integer_X := Trunc( My_X );
                Integer_Y := Trunc( My_Y );
                For Indexer := 0 to Pred( Max ) do
                  Begin
                    If ( Integer_Y > 0 ) and ( Integer_X > 0 ) and ( Integer_Y <= Hold_Y_Area ) and
                       ( Integer_X <= Hold_X_Area )
                      then
                        Begin
                          Value_Z := 1.0 / My_Z;
                          Hold := ( Pred( Integer_Y ) * Hold_X_Area ) + Integer_X;
                          If ( Hold > 0 ) and ( Hold <= Max_All ) and ( ZBuffer_Pointer^[ Hold ] >= Value_Z )
                            then
                              Begin
                                ZBuffer_Pointer^[ Hold ] := Value_Z;
                                Internal_Blend_Color( Area_Pointer^[ Hold ], Color );
                              End;
                        End;
                    My_X := My_X + Delta_X;
                    Integer_X := Trunc( My_X );
                    My_Y := My_Y + Delta_Y;
                    Integer_Y := Trunc( My_Y );
                    My_Z := My_Z + Delta_Z
                  End;
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {AMD64}
               {$EndIf} {Intel32}
               {$EndIf} {Optimize}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', Exception_Occured );
         {$EndIf}
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal 3-D horizontal fill line.

    This procedure draws a horizontal line of pixels across
    the face of the image area taking into account the image
    z-buffer depth values and using the colors in the array
    as it goes along.

***********************************************************)

    Procedure Image_Type.Internal_3D_Horizontal_Fill_Line( X, Y: LongInt; Z: ZBuffer_Element; Amount: LongInt; Var Data );
      Const
        Title = 'Image_Type.Internal_3D_Horizontal_Fill_Line';
      Var
        Source: DImage_Type absolute Data;
        Area_Pointer: DImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        Hold,
        Indexer,
        Local_X_Area,
        Local_Y_Area: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        If Amount > 0
          then
            For Indexer := 1 to Amount do
              Begin
                Internal_Put_3D_Pixel( X, Y, Z, Source[ Indexer ] );
                Inc( X );
              End;
       {$Else}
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
                  If ( Y > 0 ) and ( X > 0 ) and ( Y <= Local_Y_Area ) and ( X <= Local_X_Area ) and
                     ( ZBuffer_Pointer^[ Hold ] > Z )
                    then
                      Begin
                        ZBuffer_Pointer^[ Hold ] := Z;
                        Internal_Blend_Color( Area_Pointer^[ Hold ], Source[ Indexer ] );
                      End;
                  Inc( X );
                  Inc( Hold );
                End;
            End;
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward fill across.

    This procedure draws a line of the pixel
    array across the image face

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Forward_Fill_Across';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        Where,
        Change,
        Indexer,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1 shl 16;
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
       {$IfNDef Optimize}
        For I := 0 to A do
          Begin
            Where := Indexer shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ].Alpha <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
            Inc( Indexer, Change );
            Inc( X );
            Inc( My_Offset );
          End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          ClD
          Mov ECx, A
          Mov I, ECx
          Cmp ECx, 0
          JL !Out1
          !For_Loop1:
          Mov EBx, Indexer
          ShR EBx, 16
          Mov ESi, Data
          Cmp EBx, Amount
          JG !Out1
          Dec EBx
          LEA ESi, [ ESi + EBx * 4 ]
          Cmp [ ESi ].Image_Element.Alpha, 0
          JE !Over1
          Mov EAx, X
          Cmp EAx, 0
          JNG !Over1
          Cmp EAx, X_Amount
          JNLE !Over1
          Mov EBx, Y
          Cmp EBx, 0
          JNG !Over1
          Cmp EBx, Y_Amount
          JNLE !Over1
          Mov EBx, My_Offset
          Mov EDi, My_Area
          Dec EBx
          LEA EDi, [ EDi + EBx * 4 ]
          Cmp [ ESi ].Image_Element.Alpha, $FF
          JNE !Skip1
          MovSD
          Jmp !Over1
          !Skip1:
          MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
          Mov EAx, Change
          Add Indexer, EAx
          Inc dword ptr X
          Inc dword ptr My_Offset
          Dec dword ptr I
          JGE !For_Loop1
          !Out1:
        End;
       {$Else}
        Asm
          PushAD
         { For I := 0 to A do }
          Mov ECx, A
          ClD
          Mov I, ECx
          Test ECx, ECx
          JL @Out1
          @For_Loop1:
         { Where := Indexer shr 16 }
          MovSX EBx, word ptr Indexer[ 2 ]
          Mov ESi, Data
         { If Where > Amount then Exit }
          Cmp EBx, Amount
          JG @Out1
          LEA ESi, [ ESi + EBx * 4 - 4 ]
         { If Colors[ Where ].Alpha <> 0 then }
          Cmp [ ESi ].Image_Element.Alpha, 0
          JE @Over1
         { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
          Mov EAx, X
          Mov EBx, Y
          Test EAx, EAx
          JNG @Over1
          Test EBx, EBx
          JNG @Over1
          Cmp EAx, X_Amount
          JNLE @Over1
          Cmp EBx, Y_Amount
          JNLE @Over1
         { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
          Mov EDi, My_Area
          Mov EBx, My_Offset
          LEA EDi, [ EDi + EBx * 4 - 4 ]
          Cmp [ ESi ].Image_Element.Alpha, $FF
          JNE @Skip1
          MovSD
          Jmp @Over1
          @Skip1:
          MovZX EAx, [ ESi ].Image_Element.Alpha
          Mov EBx, $100
          Mov ECx, EAx
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ EDi ].Image_Element.Blue
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          MovZX EDx, [ EDi ].Image_Element.Green
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
          Mov [ EDi ].Image_Element.Green, Ah
          @Over1:
         { Inc( Indexer, Change ) }
          Mov EAx, Change
          Add Indexer, EAx
         { Inc( X ) }
          Inc X
         { Inc( My_Offset ) }
          Inc My_Offset
          Dec I
          JGE @For_Loop1
          @Out1:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { For I := 0 to A do }
          Mov ECx, A
          ClD
          Mov I, ECx
          Test ECx, ECx
          JL @Out1
          @For_Loop1:
         { Where := Indexer shr 16 }
          MovSX RBx, word ptr Indexer[ 2 ]
          Mov RSi, Data
         { If Where > Amount then Exit }
          Cmp EBx, Amount
          JG @Out1
          LEA RSi, [ RSi + RBx * 4 - 4 ]
         { If Colors[ Where ].Alpha <> 0 then }
          Cmp [ RSi ].Image_Element.Alpha, 0
          JE @Over1
         { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
          Mov EAx, X
          Mov EBx, Y
          Test EAx, EAx
          JNG @Over1
          Test EBx, EBx
          JNG @Over1
          Cmp EAx, X_Amount
          JNLE @Over1
          Cmp EBx, Y_Amount
          JNLE @Over1
         { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
          Mov RDi, My_Area
          MovSXD RBx, My_Offset
          LEA RDi, [ RDi + RBx * 4 - 4 ]
          Cmp [ RSi ].Image_Element.Alpha, $FF
          JNE @Skip1
          MovSD
          Jmp @Over1
          @Skip1:
          MovZX EAx, [ RSi ].Image_Element.Alpha
         {$IfDef Faster2}
          Mov R8d, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub R8d, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, R8d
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
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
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
         {$EndIf} {Faster2}
          @Over1:
         { Inc( Indexer, Change ) }
          Mov EAx, Change
          Add Indexer, EAx
         { Inc( X ) }
          Inc X
         { Inc( My_Offset ) }
          Inc My_Offset
          Dec I
          JGE @For_Loop1
          @Out1:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
        For I := 0 to A do
          Begin
            Where := Indexer shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ].Alpha <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
            Inc( Indexer, Change );
            Inc( X );
            Inc( My_Offset );
          End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill across.

    This procedure draws a line of the pixel array
    on the image face in the backward direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Across( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Backward_Fill_Across';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        Where,
        Change,
        Indexer,
        My_Offset: LongInt;
        X_Amount,
        Y_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 1 shl 16;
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
       {$IfNDef Optimize}
        For I := 0 to A do
          Begin
            Where := Indexer shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ].Alpha <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
            Inc( Indexer, Change );
            Dec( X );
            Dec( My_Offset );
          End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          ClD
          Mov ECx, A
          Mov I, ECx
          Cmp ECx, 0
          JL !Out1
          !For_Loop1:
          Mov EBx, Indexer
          ShR EBx, 16
          Mov ESi, Data
          Cmp EBx, Amount
          JG !Out1
          Dec EBx
          LEA ESi, [ ESi + EBx * 4 ]
          Cmp [ ESi ].Image_Element.Alpha, 0
          JE !Over1
          Mov EAx, X
          Cmp EAx, 0
          JNG !Over1
          Cmp EAx, X_Amount
          JNLE !Over1
          Mov EBx, Y
          Cmp EBx, 0
          JNG !Over1
          Cmp EBx, Y_Amount
          JNLE !Over1
          Mov EBx, My_Offset
          Mov EDi, My_Area
          Dec EBx
          LEA EDi, [ EDi + EBx * 4 ]
          Cmp [ ESi ].Image_Element.Alpha, $FF
          JNE !Skip1
          MovSD
          Jmp !Over1
          !Skip1:
          MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
          Mov EAx, Change
          Add Indexer, EAx
          Dec dword ptr X
          Dec dword ptr My_Offset
          Dec dword ptr I
          JGE !For_Loop1
          !Out1:
        End;
       {$Else}
        Asm
          PushAD
          ClD
         { For I := 0 to A do }
          Mov ECx, A
          Mov I, ECx
          Test ECx, ECx
          JL @Out1
          @For_Loop1:
         { Where := Indexer shr 16 }
          MovSX EBx, word ptr Indexer[ 2 ]
          Mov ESi, Data
         { If Where > Amount then Exit }
          Cmp EBx, Amount
          JG @Out1
          LEA ESi, [ ESi + EBx * 4 - 4 ]
         { If Colors[ Where ].Alpha <> 0 then }
          Cmp [ ESi ].Image_Element.Alpha, 0
          JE @Over1
         { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
          Mov EAx, X
          Mov EBx, Y
          Test EAx, EAx
          JNG @Over1
          Test EBx, EBx
          JNG @Over1
          Cmp EAx, X_Amount
          JNLE @Over1
          Cmp EBx, Y_Amount
          JNLE @Over1
         { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
          Mov EDi, My_Area
          Mov EBx, My_Offset
          LEA EDi, [ EDi + EBx * 4 - 4 ]
          Cmp [ ESi ].Image_Element.Alpha, $FF
          JNE @Skip1
          MovSD
          Jmp @Over1
          @Skip1:
          MovZX EAx, [ ESi ].Image_Element.Alpha
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub Bx, Ax
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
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
          @Over1:
         { Inc( Indexer, Change ) }
          Mov EAx, Change
          Add Indexer, EAx
         { Dec( X ) }
          Dec X
         { Dec( My_Offset ) }
          Dec My_Offset
          Dec I
          JGE @For_Loop1
          @Out1:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { For I := 0 to A do }
          Mov ECx, A
          ClD
          Mov I, ECx
          Test ECx, ECx
          JL @Out1
          @For_Loop1:
         { Where := Indexer shr 16 }
          MovSX RBx, word ptr Indexer[ 2 ]
          Mov RSi, Data
         { If Where > Amount then Exit }
          Cmp EBx, Amount
          JG @Out1
          LEA RSi, [ RSi + RBx * 4 - 4 ]
         { If Colors[ Where ].Alpha <> 0 then }
          Cmp [ RSi ].Image_Element.Alpha, 0
          JE @Over1
         { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
          Mov EAx, X
          Mov EBx, Y
          Test EAx, EAx
          JNG @Over1
          Test EBx, EBx
          JNG @Over1
          Cmp EAx, X_Amount
          JNLE @Over1
          Cmp EBx, Y_Amount
          JNLE @Over1
         { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
          Mov RDi, My_Area
          MovSXD RBx, My_Offset
          LEA RDi, [ RDi + RBx * 4 - 4 ]
          Cmp [ RSi ].Image_Element.Alpha, $FF
          JNE @Skip1
          MovSD
          Jmp @Over1
          @Skip1:
          MovZX EAx, [ RSi ].Image_Element.Alpha
         {$IfDef Faster2}
          Mov R8d, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub R8d, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, R8d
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
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
          MovZX EDx, [ RDi ].Image_Element.Red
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
         {$EndIf} {Faster2}
          @Over1:
         { Inc( Indexer, Change ) }
          Mov EAx, Change
          Add Indexer, EAx
         { Dec( X ) }
          Dec X
         { Dec( My_Offset ) }
          Dec My_Offset
          Dec I
          JGE @For_Loop1
          @Out1:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
        For I := 0 to A do
          Begin
            Where := Indexer shr 16;
            If Where > Amount
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                 {$EndIf}
                  Exit;
                End;
            If Colors[ Where ].Alpha <> 0
              then
                If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                  then
                    Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
            Inc( Indexer, Change );
            Dec( X );
            Dec( My_Offset );
          End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward fill down.

    This procedure draws a line of the pixel array
    on the image face in the forward - downward
    direction.

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Forward_Fill_Down';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        Indexer,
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
        Indexer := 1 shl 16;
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
             {$IfNDef Optimize}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      D := D + B
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        D := D + T
                      End;
                End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, A
                Mov I, EAx
                Cmp I, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Inc dword ptr X
                Inc dword ptr My_Offset
                Cmp D, 0
                JNL !Over4
                Mov EAx, B
                Add D, EAx
                Jmp !Over3
                !Over4:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Inc dword ptr Y
                Mov EAx, X_Amount
                Add My_Offset, EAx
                Mov EBx, T
                Add D, EBx
                !Over3:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to A do }
                Mov EAx, A
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over4
               { D := D + B }
                Mov EAx, B
                Add D, EAx
                Jmp @Over3
               { else }
                @Over4:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Add My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over3:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to A do }
                Mov EAx, A
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over4
               { D := D + B }
                Mov EAx, B
                Add D, EAx
                Jmp @Over3
               { else }
                @Over4:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Add My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over3:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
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
             {$IfNDef Optimize}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( X );
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, B
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Inc dword ptr Y
                Mov EBx, X_Amount
                Add My_Offset, EBx
                Cmp D, 0
                JNL !Over4
                Mov EAx, A
                Add D, EAx
                Jmp !Over3
                !Over4:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Inc dword ptr X
                Inc dword ptr My_Offset
                Mov EAx, T
                Add D, EAx
                !Over3:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to B do }
                Mov EAx, B
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Add My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over4
               { D := D + A }
                Mov EAx, A
                Add D, EAx
                Jmp @Over3
               { else }
                @Over4:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over3:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to B do }
                Mov EAx, B
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Add My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over4
               { D := D + A }
                Mov EAx, A
                Add D, EAx
                Jmp @Over3
               { else }
                @Over4:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over3:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( X );
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
               End;
              {$EndIf} {AMD64}
              {$EndIf} {Intel32}
              {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line forward fill up.

    This procedure draws a line of the pixel array
    on the image face in the forward upwards
    direction.

*************************************************)

    Procedure Image_Type.Line_Forward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Forward_Fill_Up';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        Indexer,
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
        Indexer := 1 shl 16;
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
             {$IfNDef Optimize}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, A
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Inc dword ptr X
                Inc dword ptr My_Offset
                Cmp D, 0
                JNL !Over3
                Mov EAx, B
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Dec dword ptr Y
                Mov EAx, X_Amount
                Sub My_Offset, EAx
                Mov EBx, T
                Add D, EBx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to A do }
                Mov EAx, A
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Sub My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to A do }
                Mov EAx, A
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Sub My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( X );
                  Inc( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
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
             {$IfNDef Optimize}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( X );
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, B
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Dec dword ptr Y
                Mov EBx, X_Amount
                Sub My_Offset, EBx
                Cmp D, 0
                JNL !Over3
                Mov EAx, A
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Inc dword ptr X
                Inc dword ptr My_Offset
                Mov EAx, T
                Add D, EAx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to B do }
                Mov EAx, B
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to B do }
                Mov EAx, B
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Inc( X ) }
                Inc X
               { Inc( My_Offset ) }
                Inc My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( X );
                        Inc( My_Offset );
                        Inc( D, T );
                      End;
                End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill down.

    This procedure draws a line of the pixel array
    on the image face in the backward-downwards
    direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Down( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Backward_Fill_Down';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        Indexer,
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
        Indexer := 1 shl 16;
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
             {$IfNDef Optimize}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, A
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Dec dword ptr X
                Dec dword ptr My_Offset
                Cmp D, 0
                JNL !Over3
                Mov EAx, B
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Inc dword ptr Y
                Mov EAx, X_Amount
                Add My_Offset, EAx
                Mov EBx, T
                Add D, EBx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to A do }
                Mov EAx, A
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Add My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to A do }
                Mov EAx, A
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Add My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Inc( Y );
                        Inc( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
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
             {$IfNDef Optimize}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( X );
                        Dec( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, B
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Inc dword ptr Y
                Mov EBx, X_Amount
                Add My_Offset, EBx
                Cmp D, 0
                JNL !Over3
                Mov EAx, A
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Dec dword ptr X
                Dec dword ptr My_Offset
                Mov EAx, T
                Add D, EAx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to B do }
                Mov EAx, B
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Add My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to B do }
                Mov EAx, B
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Inc( Y ) }
                Inc Y
               { Inc( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Add My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Inc( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( X );
                        Dec( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Line backward fill up.

    This procedure draws a line of the pixel array
    on the image face in the backward - upwards
    direction.

*************************************************)

    Procedure Image_Type.Line_Backward_Fill_Up( X, Y, A, B: LongInt; Var Data; Amount: Word_Type );
      Const
        Title = 'Image_Type.Line_Backward_Fill_Up';
      Var
        Colors: DImage_Type absolute Data;
        My_Area: DImage_Type_Pointer;
        I,
        T,
        D,
        Where,
        Change,
        Indexer,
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
        Indexer := 1 shl 16;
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
             {$IfNDef Optimize}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, A
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Dec dword ptr X
                Dec dword ptr My_Offset
                Cmp D, 0
                JNL !Over3
                Mov EAx, B
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Dec dword ptr Y
                Mov EAx, X_Amount
                Sub My_Offset, EAx
                Mov EBx, T
                Add D, EBx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to A do }
                Mov EAx, A
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Sub My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to A do }
                Mov EAx, A
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + B }
                Mov EAx, B
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EAx, X_Amount
                Sub My_Offset, EAx
               { D := D + T }
                Mov EBx, T
                Add D, EBx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to A do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( X );
                  Dec( My_Offset );
                  If D < 0
                    then
                      Inc( D, B )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( Y );
                        Dec( My_Offset, X_Amount );
                        Inc( D, T );
                      End;
                End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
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
             {$IfNDef Optimize}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                     Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( X );
                        Dec( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov EAx, B
                Mov I, EAx
                Cmp EAx, 0
                JL !Out
                !For_Loop:
                Mov EBx, Indexer
                ShR EBx, 16
                Mov Where, EBx
                Cmp EBx, Amount
                JG !Out
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over1
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over1
                Cmp EAx, X_Amount
                JNLE !Over1
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over1
                Cmp EBx, Y_Amount
                JNLE !Over1
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip1
                MovSD
                Jmp !Over1
                !Skip1:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                Mov EAx, Change
                Add Indexer, EAx
                Dec dword ptr Y
                Mov EBx, X_Amount
                Sub My_Offset, EBx
                Cmp D, 0
                JNL !Over3
                Mov EAx, A
                Add D, EAx
                Jmp !Over4
                !Over3:
                Mov EBx, Where
                Mov ESi, Data
                Dec EBx
                LEA ESi, [ ESi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE !Over2
                Mov EAx, X
                Cmp EAx, 0
                JNG !Over2
                Cmp EAx, X_Amount
                JNLE !Over2
                Mov EBx, Y
                Cmp EBx, 0
                JNG !Over2
                Cmp EBx, Y_Amount
                JNLE !Over2
                Mov EBx, My_Offset
                Mov EDi, My_Area
                Dec EBx
                LEA EDi, [ EDi + EBx * 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE !Skip2
                MovSD
                Jmp !Over2
                !Skip2:
                MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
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
                !Over2:
                Dec dword ptr X
                Dec dword ptr My_Offset
                Mov EAx, T
                Add D, EAx
                !Over4:
                Dec dword ptr I
                JGE !For_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
                ClD
               { For I := 0 to B do }
                Mov EAx, B
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX EBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov ESi, Data
                Mov EBx, Where
                LEA ESi, [ ESi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov EDi, My_Area
                Mov EBx, My_Offset
                LEA EDi, [ EDi + EBx * 4 - 4 ]
                Cmp [ ESi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ ESi ].Image_Element.Alpha
                Mov EBx, $100
               { Blend_Source := Source.Alpha }
                Mov ECx, EAx
               { Destination.Alpha := Source.Alpha }
                Mov [ EDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
               { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                MovZX EDx, [ EDi ].Image_Element.Red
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
                @Over2:
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef AMD64}
              Asm
               { For I := 0 to B do }
                Mov EAx, B
                ClD
                Mov I, EAx
                Test EAx, EAx
                JL @Out
                @For_Loop:
               { Where := Indexer shr 16 }
                MovSX RBx, word ptr Indexer[ 2 ]
                Mov Where, EBx
               { If Where > Amount then Exit }
                Cmp EBx, Amount
                JG @Out
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over1
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over1
                Test EBx, EBx
                JNG @Over1
                Cmp EAx, X_Amount
                JNLE @Over1
                Cmp EBx, Y_Amount
                JNLE @Over1
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip1
                MovSD
                Jmp @Over1
                @Skip1:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over1:
               { Inc( Indexer, Change ) }
                Mov EAx, Change
                Add Indexer, EAx
               { Dec( Y ) }
                Dec Y
               { Dec( My_Offset, X_Amount ) }
                Mov EBx, X_Amount
                Sub My_Offset, EBx
               { If D < 0 then }
                Cmp D, 0
                JNL @Over3
               { D := D + A }
                Mov EAx, A
                Add D, EAx
               { else }
                Jmp @Over4
                @Over3:
               { If Colors[ Where ].Alpha <> 0 then }
                Mov RSi, Data
                MovSXD RBx, Where
                LEA RSi, [ RSi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, 0
                JE @Over2
               { If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount ) then }
                Mov EAx, X
                Mov EBx, Y
                Test EAx, EAx
                JNG @Over2
                Test EBx, EBx
                JNG @Over2
                Cmp EAx, X_Amount
                JNLE @Over2
                Cmp EBx, Y_Amount
                JNLE @Over2
               { Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] ) }
                Mov RDi, My_Area
                MovSXD RBx, My_Offset
                LEA RDi, [ RDi + RBx * 4 - 4 ]
                Cmp [ RSi ].Image_Element.Alpha, $FF
                JNE @Skip2
                MovSD
                Jmp @Over2
                @Skip2:
                MovZX EAx, [ RSi ].Image_Element.Alpha
               {$IfDef Faster2}
                Mov R8d, $100
                PMovZXBD Xmm0, [ RSi ]
                Sub R8d, EAx
                PMovZXBD Xmm2, [ RDi ]
                MovD Xmm1, EAx
                MovD Xmm3, R8d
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
                Mov [ RDi ].Image_Element.Alpha, Al
                Sub EBx, EAx
                MovZX EDx, [ RDi ].Image_Element.Red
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
               {$EndIf} {Faster2}
                @Over2:
               { Dec( X ) }
                Dec X
               { Dec( My_Offset ) }
                Dec My_Offset
               { D := D + T }
                Mov EAx, T
                Add D, EAx
                @Over4:
                Dec I
                JGE @For_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
             {$Else}
              For I := 0 to B do
                Begin
                  Where := Indexer shr 16;
                  If Where > Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Where range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  If Colors[ Where ].Alpha <> 0
                    then
                      If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                        then
                          Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Dec( My_Offset, X_Amount );
                  If D < 0
                    then
                      Inc( D, A )
                    else
                      Begin
                        If Colors[ Where ].Alpha <> 0
                          then
                            If ( X > 0 ) and ( Y > 0 ) and ( X <= X_Amount ) and ( Y <= Y_Amount )
                              then
                                Internal_Blend_Color( My_Area^[ My_Offset ], Colors[ Where ] );
                        Dec( X );
                        Dec( My_Offset );
                        Inc( D, T );
                      End;
               End;
             {$EndIf} {AMD64}
             {$EndIf} {Intel32}
             {$EndIf} {Optimize}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal twist put image.

    This procedure draws the second image across
    the first using the given points as the corner
    locations.

*************************************************)

    Procedure Image_Type.Internal_Twist_Put_Image( X1, Y1, X2, Y2, X3, Y3, X4, Y4: LongInt;
                                                   Var Data; Width, Height: LongInt );
      Const
        Title = 'Image_Type.Internal_Twist_Put_Image';
      Var
        My_Data: DImage_Type absolute Data;
        My_I,
        Hold,
        Delta_I,
        Indexer,
        Delta_X1,
        Delta_Y1,
        Delta_X2,
        Delta_Y2,
        Maximum1,
        Maximum2: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Calculate deltas for Left edge }
        Delta_X1 := X3 - X1;
        Delta_Y1 := Y3 - Y1;
       { Set the maximum for the left edge }
        Maximum1 := Abs( Delta_X1 ) + Abs( Delta_Y1 );
       { Calculate deltas for right edge }
        Delta_X2 := X4 - X2;
        Delta_Y2 := Y4 - Y2;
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
             { Set Indexer values to starting points converted to fixed point }
              My_I := 0;
              X1 := X1 shl 16;
              Y1 := Y1 shl 16;
              X2 := X2 shl 16;
              Y2 := Y2 shl 16;
              For Indexer := 1 to Maximum1 do
                Begin
                 { Find Indexer into image }
                  Hold := Succ( HiInteger( My_I ) * Width );
                 { Draw the image }
                  Internal_Fill_Line( HiInteger( X1 ), HiInteger( Y1 ), HiInteger( X2 ),
                                      HiInteger( Y2 ), My_Data[ Hold ], Width );
                 { Indexer the starting points by respective deltas }
                  My_I := My_I + Delta_I;
                  Inc( X1, Delta_X1 );
                  Inc( Y1, Delta_Y1 );
                  Inc( X2, Delta_X2 );
                  Inc( Y2, Delta_Y2 );
                End;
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

    Procedure Image_Type.Image_Forward_Fill_Down( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                  X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
      Const
        Title = 'Image_Type.Image_Forward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 0;
        If A > B
          then
            Begin
              Change := ( LongInt( Y_Amount ) shl 16 ) div A;
              Prepare_For_Line( T, D, A, B );
              For I := 0 to A do
                Begin
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Image forward fill up.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Forward_Fill_Up( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
      Const
        Title = 'Image_Type.Image_Forward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 0;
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Line_Calculate_Plus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Image backward fill down.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Backward_Fill_Down( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                   X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
      Const
        Title = 'Image_Type.Image_Backward_Fill_Down';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 0;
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
                  Inc( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Image backward fill up.

    This procedure draws the image along the edge
    of the given line from the given point along
    the given vector.

*************************************************)

    Procedure Image_Type.Image_Backward_Fill_Up( X, Y, A, B, DA, DB: LongInt; Var Colors: DImage_Type;
                                                 X_Amount, Y_Amount: Word_Type; Pass: Pass_Type );
      Const
        Title = 'Image_Type.Image_Backward_Fill_Up';
      Var
        I,
        T,
        D,
        Hold,
        Where,
        Change,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Indexer := 0;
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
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
                  Hold := Indexer shr 16;
                  If Hold >= Y_Amount
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Hold range check error' );
                       {$EndIf}
                        Exit;
                      End;
                  Where := Succ( Hold * X_Amount );
                  Pass( X, Y, DA, DB, Colors[ Where ], X_Amount, @Self );
                  Inc( Indexer, Change );
                  Dec( Y );
                  Line_Calculate_Minus( X, D, A, T );
               End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal draw ellipse.

    This procedure draws an ellipse on the image
    area with the given color around the given
    point.

*************************************************)

    Procedure Image_Type.Internal_Draw_Ellipse( CX, CY, X_Radius, Y_Radius: LongInt; Color: Image_Element );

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
          CyMinus: LongInt;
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
              Internal_Put_Pixel( CxPlus, CyPlus, Color );
              Internal_Put_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Put_Pixel( CxPlus, CyMinus, Color );
                    Internal_Put_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Put_Pixel( CxPlus, CyPlus, Color );
            Internal_Put_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Put_Pixel( CxMinus, CyPlus, Color );
                  Internal_Put_Pixel( CxMinus, CyMinus, Color );
                End;
            Circle_Calculate2( X, Y, T, D );
          Until X < 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure draws a large ellipse, but is slower *)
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
              Internal_Put_Pixel( CxPlus, CyPlus, Color );
              Internal_Put_Pixel( CxMinus, CyPlus, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Put_Pixel( CxPlus, CyMinus, Color );
                    Internal_Put_Pixel( CxMinus, CyMinus, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Put_Pixel( CxPlus, CyPlus, Color );
            Internal_Put_Pixel( CxPlus, CyMinus, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Put_Pixel( CxMinus, CyPlus, Color );
                  Internal_Put_Pixel( CxMinus, CyMinus, Color );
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
        If Color.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: transparent' );
             {$EndIf}
              Exit;
            End;
        Try
          If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
            then
              Small
            else
              Large;
        Except
         { Note:  Speed Pascal will generate exceptions when performing
                  large code due to a compiler bug.  Trapping it is essential }
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-Dimensional ellipse.

    This procedure draws an ellipse on the image area with
    the given color around the given point taking into
    account the z-buffer and depths.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Ellipse( CX, CY: LongInt; CZ: ZBuffer_Element;
                                                   X_Radius, Y_Radius: LongInt; Color: Image_Element );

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
          CyMinus: LongInt;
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
              Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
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
              Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
              Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
              If CyMinus <> CyPlus
                then
                  Begin
                    Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
                    Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
                  End;
              Circle_Calculate1X( X, Y, T, D );
            End;
          Repeat
            CxPlus := CX + X;
            CxMinus := Cx - X;
            CyPlus := Cy + Y;
            CyMinus := Cy - Y;
            Internal_Put_3D_Pixel( CxPlus, CyPlus, Cz, Color );
            Internal_Put_3D_Pixel( CxPlus, CyMinus, Cz, Color );
            If CxMinus <> CxPlus
              then
                Begin
                  Internal_Put_3D_Pixel( CxMinus, CyPlus, Cz, Color );
                  Internal_Put_3D_Pixel( CxMinus, CyMinus, Cz, Color );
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
        If Color.Alpha = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: transparent' );
             {$EndIf}
              Exit;
            End;
        Try
          If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
            then
              Small
            else
              Large;
        Except
         { Note:  Speed Pascal will generate exceptions when performing
                  large code due to a compiler bug.  Trapping it is essential }
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
        End;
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

    Procedure Image_Type.Internal_Skew_Put_Image( X1, Y1, X2, Y2, X3, Y3: LongInt; Var New_Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Skew_Put_Image';
      Var
        Pass: Pass_Type;
        Top_X,
        Top_Y,
        Side_X,
        Side_Y: LongInt;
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

    Procedure Image_Type.Internal_Fill_Image( Color: Image_Element );
     {$IfNDef Optimize}
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image starting' );
       {$EndIf}
        For Indexer := 1 to ( X_Area * Y_Area ) do
          Image_Area^[ Indexer ] := Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        ClD
        MovZX EAx, word ptr [ ESi ].Image_Type.Y_Area
        MovZX EDx, word ptr [ ESi ].Image_Type.X_Area
        Mul EDx
        Mov EDi, [ ESi ].Image_Type.Image_Area
        Mov ESi, Color
        Mov ECx, EAx
        Mov EAx, [ ESi ]
        Rep
          StoSD
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push EDx
          Push ESi
          Push EDi
          Mov ESi, Self
          ClD
          MovZX EAx, [ ESi ].Image_Type.Y_Area
          MovZX EDx, [ ESi ].Image_Type.X_Area
          Mul EDx
          Mov EDi, [ ESi ].Image_Type.Image_Area
          Mov ECx, EAx
          Mov EAx, Color
          Rep
            StoSD
          Pop EDi
          Pop ESi
          Pop EDx
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          ClD
          MovZX RAx, [ RSi ].Image_Type.Y_Area
          MovZX RDx, [ RSi ].Image_Type.X_Area
          Mul RDx
          Mov RDi, [ RSi ].Image_Type.Image_Area
         {$IfDef Prefetch}
          PrefetchW [ RDi ]
         {$EndIf}
          Mov RCx, RAx
          JRCxZ @Done
          Mov EAx, Color
         {$IfDef Faster}
          Mov EDx, Color
          SAL RAx, 32
          Or RAx, RDx
          ShR RCx, 1
          JNC @Skip
          StoSD
          @Skip:
          JRCxZ @Done
          Rep
            StoSQ
         {$Else}
          Rep
            StoSD
         {$EndIf}
          @Done:
        End [ 'RAx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LDR R0, __Self
          LdRH R1, [ R0, Image_Type.Y_Area ]
          LdRH R2, [ R0, Image_Type.X_Area ]
          Mul R1, R1, R2
          Cmp R1, #0
          BLE .LOut
          LdR R2, [ R0, Image_Type.Image_Area ]
          LdR R0, Color
          .Loop:
          StR R0, [ R2 ], #4
          SubS R1, R1, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdRH W1, [ X0, Image_Type.Y_Area ]
          LdRH W2, [ X0, Image_Type.X_Area ]
          Mul W1, W1, W2
          Cmp X1, XZR
          B.LE .LOut
          LdR X2, [ X0, Image_Type.Image_Area ]! (* Bypass alignment problem *)
          LdR W0, Color
          .Loop:
          StR W0, [ X2 ], #4
          SubS X1, X1, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2' ];
       {$Else}
        For Indexer := 1 to ( X_Area * Y_Area ) do
          Image_Area^[ Indexer ] := Color;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Image_Type.Internal_Fill_Image finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Function:  Image type - Internal get pixel.

    This function attemtps to get the pixel color
    out of the image at the specified location.
    It returns the clear value if it can't.

*************************************************)

    Function Image_Type.Internal_Get_Pixel( Column, Row: LongInt ): Image_Element;
      Const
        Title = 'Image_Type.Internal_Get_Pixel';
      Var
        Hold: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Hold := Get_Offset( Column, Row );
        If Hold <> Biggest_Integer
          then
            Internal_Get_Pixel := Image_Area^[ Hold ]
          else
            Internal_Get_Pixel := Zero_Pixel;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - internal draw ellipical arc.

    This procedure draws part of an ellipse around the given
    coordinates but only the parts within the given degrees.

***********************************************************)

    Procedure Image_Type.Internal_Draw_Ellipical_Arc( CX, CY, Start_Angle, End_Angle, X_Radius,
                                                      Y_Radius: LongInt; Color: Image_Element );
      Var
        Quad1_End,
        Quad2_End,
        Quad3_End,
        Quad4_End,
        Quad1_Start,
        Quad2_Start,
        Quad3_Start,
        Quad4_Start: LongInt;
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
          CyMinus: LongInt;
        Begin;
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
        Try
          If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
            then
              Small
            else
              Large;
        Except
         { Note:  Speed Pascal will generate exceptions when performing
                  large code due to a compiler bug.  Trapping it is essential }
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
        End;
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

  Procedure:  Image type - Internal draw 3-D elliptical arc.

    This procedure draws part of an ellipse around the given
    coordinates but only the parts within the given degrees
    and taking into account the depths stored in the
    z-buffer.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Elliptical_Arc( CX, CY: LongInt; CZ: ZBuffer_Element; Start_Angle, End_Angle,
                                                          X_Radius, Y_Radius: LongInt; Color: Image_Element );
      Var
        Quad1_End,
        Quad2_End,
        Quad3_End,
        Quad4_End,
        Quad1_Start,
        Quad2_Start,
        Quad3_Start,
        Quad4_Start: LongInt;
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
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Prepare_For_Circle( X, Y, X_Radius, Y_Radius, T, D );
         { Draw the arc }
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
         { Draw the arc }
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
        Value: Real_Type;
        Arc_Coordinate: Arc_Coordinates_Type;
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
        Try
          If ( X_Radius < Small_Limit ) and ( Y_Radius < Small_Limit )
            then
              Small
            else
              Large;
        Except
         { Note:  Speed Pascal will generate exceptions when performing
                  large code due to a compiler bug.  Trapping it is essential }
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$EndIf}
        End;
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

    Procedure Image_Type.Internal_Draw_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y,
                                                      C2_X, C2_Y: LongInt; Color: Image_Element );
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
           { X := Trunc( ( A * E1_X ) + ( B * C1_X ) + ( C * C2_X ) + ( D * E2_X ) ); }
            Temp1 := E1_X;
            Temp2 := C1_X;
            Temp3 := C2_X;
            Temp4 := E2_X;
            X := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
           { Y := Trunc( ( A * E1_Y ) + ( B * C1_Y ) + ( C * C2_Y ) + ( D * E2_Y ) ); }
            Temp1 := E1_Y;
            Temp2 := C1_Y;
            Temp3 := C2_Y;
            Temp4 := E2_Y;
            Y := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
            Internal_Draw_Line( OldX, OldY, X, Y, Color );
            OldX := X;
            OldY := Y;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Image type - Internal draw 3-D bezier spline.

    This procedure draws a bezier spline across the image
    with the given color taking the Z-buffer depth values
    into account.

***********************************************************)

    Procedure Image_Type.Internal_Draw_3D_Bezier_Spline( E1_X, E1_Y, C1_X, C1_Y, E2_X, E2_Y, C2_X, C2_Y: LongInt;
                                                         Depth: ZBuffer_Element; Color: Image_Element );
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
           { X := Trunc( ( A * E1_X ) + ( B * C1_X ) + ( C * C2_X ) + ( D * E2_X ) ); }
            Temp1 := E1_X;
            Temp2 := C1_X;
            Temp3 := C2_X;
            Temp4 := E2_X;
            X := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
           { Y := Trunc( ( A * E1_Y ) + ( B * C1_Y ) + ( C * C2_Y ) + ( D * E2_Y ) ); }
            Temp1 := E1_Y;
            Temp2 := C1_Y;
            Temp3 := C2_Y;
            Temp4 := E2_Y;
            Y := Trunc( ( A * Temp1 ) + ( B * Temp2 ) + ( C * Temp3 ) + ( D * Temp4 ) );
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
    copiesit into the other at the specified
    location.

*************************************************)

    Procedure Image_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Put_Image';
      Var
        X,
        Y,
       {$IfDef Faster}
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
             {$IfDef Faster}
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

    Procedure Image_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                  Var Data: Blitz_Exchange_Record );
      Const
        Title = 'Image_Type.Internal_Exchange_Image';
      Var
        X,
       {$IfDef Faster}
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
             {$IfDef Faster}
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
    location. Taking care to leave the clear
    pixels alone.

*************************************************)

    Procedure Image_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Set_Image';
      Var
        X,
        Y,
       {$IfDef Faster}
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
             {$IfDef Faster}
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

  Procedure:  Image type - Internal put 3-Dimensional image.

    This procedure takes the given image and copies it into
    the other at the specified location taking into account
    the z-buffer depths.

***********************************************************)

    Procedure Image_Type.Internal_Put_3D_Image( Left, Top: LongInt; Depth: ZBuffer_Element; Var Image: Image_Type );
      Const
        Title = 'Image_Type.Internal_Put_3D_Image';
      Var
        X,
        Y,
       {$IfDef Faster}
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
              Length := Image.X_Area;
              Amount := Succ( X_Area - Left );
             {$IfDef Faster}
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
                    New_Image_Offset := Image.Get_Offset( X, Y );
                    If ( Image_Offset < Biggest_Integer ) and ( New_Image_Offset < Biggest_Integer )
                      then
                        Blitz_3D_Insert( Y, Image.Y_Area, Amount, New_Image_Offset, Image_Offset, Image.X_Area,
                                         X_Area, Top, Y_Area, Image.Image_Area^, Image_Area^, ZBuffer^, Depth );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Image type - Internal get image.

    This method is to be overridden.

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

    Function Image_Type.Put_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Image_Type.Put_Image';
      Var
        My_Result: LongInt;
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
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
              Exit;
            End;
       { Put the image }
        Internal_Put_Image( Left, Top, Image );
       { Set the return value }
        Put_Image := 0;
       { Release the image structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
            End;
       { Release the base structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Put_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Set image.

    This function takes the given image
    and copies it into the other at the
    specified location taking care not
    to alter the clear pixels.

***************************************)

    Function Image_Type.Set_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Image_Type.Set_Image';
      Var
        My_Result: LongInt;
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
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
              Exit;
            End;
       { Set the image }
        Internal_Set_Image( Left, Top, Image );
       { Set the return code }
        Set_Image := 0;
       { Release the image }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
            End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Set_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Image type - Put 3-Dimensional image.

    This function takes the given image and copies
    it into the other at the specified location
    taking into account the z-buffer depths.

*************************************************)

    Function Image_Type.Put_3D_Image( Left, Top: LongInt; Depth: ZBuffer_Element; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Image_Type.Put_3D_Image';
      Var
        My_Result: LongInt;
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
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIF}
              Put_3D_Image := My_Result;
              Exit;
            End;
       { Insert the image }
        Internal_Put_3D_Image( Left, Top, Depth, Image );
       { Set the return code }
        Put_3D_Image := 0;
       { Release first structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Put_3D_Image := My_Result;
            End;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Put_3D_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Image type - Plot pixel.

    This procedure puts a pixel in the
    image at the specified location.  If
    out of bounds, it does nothing.

***************************************)

    Function Image_Type.Plot_Pixel( X, Y: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Image_Type.Plot_Pixel';
      Var
        My_Result: LongInt;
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
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Plot_Pixel := My_Result;
              Exit;
            End;
       { Put the pixel }
        Internal_Plot_Pixel( X, Y, Color );
       { Set return code }
        Plot_Pixel := 0;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Plot_Pixel := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Image type - Exchange image.

    This function takes the given image and
    exchanges the pixels with those of the other
    at the specified location.  Taking care to
    ignore the clear pixels.

*************************************************)

    Function Image_Type.Exchange_Image( Left, Top: LongInt; Var Image: Image_Type ): LongInt;
      Const
        Title = 'Image_Type.Exchange_Image';
      Var
        My_Result: LongInt;
        Data: Blitz_Exchange_Record;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
              Exit;
            End;
       { Perform the exchange }
        Internal_Exchange_Image( Left, Top, Image, Data );
       { Set the return code }
        Exchange_Image := 0;
       { Release first structure }
        My_Result := Image.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Image.Release_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
            End;
       { Release second structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Exchange_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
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

    Function Image_Type.Push_Image( Left, Top: LongInt; Var Image: Image_Type; Var Data: Blitz_Exchange_Record ): LongInt;
      Const
        Title = 'Image_Type.Push_Image';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock both structures }
        My_Result := Reserve_With_Fast( Image );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Push_Image := My_Result;
              Exit;
            End;
       { Put the image }
        Internal_Exchange_Image( Left, Top, Image, Data );
        Push_Image := 0;
       { Release first struture }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ImgBaseT.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Push_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Image type - Pop image.

    This function undoes the exchange
    done with Push_Image.

***************************************)

    Function Image_Type.Pop_Image( Var Data: Blitz_Exchange_Record ): LongInt;
      Const
        Title = 'Image_Type.Pop_Image';
      Var
        My_Result,
        My_Error_Code: LongInt;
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
                  Error_Dialog( 'ImgBaseT.' + Title + ': Image_Pointer.Reserve_Fast error', My_Error_Code );
                 {$EndIf}
                  Pop_Image := My_Error_Code;
                  Exit;
                End;
           { Perform the exchange }
            If Visible
              then
                Blitz_Exchange( Start, Finish, Amount, Hold1, Hold2, Size1, Size2, Top, Top_Limit,
                                New_Image_Pointer^.Image_Area^, Image_Pointer^.Image_Area^ );
           { Release first structure }
            My_Result := New_Image_Pointer^.Release_Fast;
           { Set the return code }
            Pop_Image := My_Result;
           { Release second structure }
            My_Error_Code := Image_Pointer^.Release_Fast;
            If My_Error_Code <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Image_Pointer.Release_Fast error', My_Error_Code );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ImgBaseT.' + Title + ': Image_Pointer.Release_Fast error', My_Error_Code );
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

  Unit main.

    Set up the trace file if necessary.
    Verify the structure sizes.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ImgBaseT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ImgBaseT.Txt', 'Unit starting' );
   {$EndIf}
    If Image_Element_Size <> 4
      then
        Begin
         {$IfDef Trace}
          TDone( Trace_File, 'Image_Element_Size size error' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'ImgBaseT: Image_Element_Size size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ImgBaseT started' );
   {$EndIf}
  End.


