(*****************************************************************************

  Picture Read GIF 8
    Unit version 2.47

  This unit a image reading and decoding procedures for the PicRead unit.
  It will allow you to read in images of the GIF file format.

  Features:
    - Reads images in GIF formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.
    - In Delphi, there's no way to define a procedure type that uses the
      object within an object so the Decode_Image method had to be moved
      outside of itself.  This isn't a problem with the other pascal
      compilers.

  Notes:
    In Free Pascal, constructors can't be written as assembler routines.
    This implementation is based on the official specifications for the GIF
      format.  While building it, I encountered many test images that were
      based on mis-understandings of the specifications.  In particular, some
      images depend on palette changes to perform animation, as changes to the
      palette were expected to change the existing image. This is wrong, as
      palette changes were designed to allow for increasing the available
      colors for an image.
      Another oversight involves going beyond the official size of the
        buffers, as some image manipulation programs do. (GIMP) The images
        they create are not really valid.

  Versions
    1.00 - Original version derived from the PicRead unit.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to eliminate several bugs.
    2.00 - Updated code to use Trace unit and other enhancements.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Updated code to fix minor errors.
    2.20 - Updated code for Linux.
    2.30 - Updated unit to use PicGifCr unit.
    2.31 - Updated code to fix bug.
    2.40 - Updated code to reduce code size and complexity.
    2.41 - Updated code for tracing.
    2.42 - Minor updates.
    2.43 - Alterations for faster performance, added Arm 32-bit code.
    2.44 - Added Arm 64-bit assember code.
    2.45 - Optimized Arm 64-bit assembler code.
    2.46 - minor optimization of AMD 64-bit code.
    2.47 - alterations for improved performance.

  Authors:
    Paul Renaud - 2023-2025, 2020-2021, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    To Saint Anthony.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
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

Unit PcRdGif8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Blend_Pixels

    This defines a construction method
    used in reading images from files
    where missing lines are made up by
    using preceeding information.
    Especially useful when viewing
    damaged GIF images.

***************************************)

    Const
      Blend_Pixels: Boolean = True;

(***************************************

  Function:  Internal read GIF image.

    This function attempts to read in a
    gif image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length.  The size of the allocated
    space will be large enough to
    accomidate at least the upper
    portion of the image in the file.
    The value passed in Image must be
    initialized to nil or the function
    will fail.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Read_GIF_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;

(***************************************

  Function:  Internal update GIF image.

    This function attempts to update the
    gif image from an animation GIF file
    and add it to the given Image.  The
    record size of the file is assumed
    to be one byte in length.  The size
    of the allocated space will be large
    enough to accomidate at least the
    upper portion of the image in the
    file.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Internal_Update_GIF_Image( Var Infile: File; Image: Pointer;
                                        Var Frames: Integer; Thread: Word ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternative faster code }
    {$Undef Optimize}
    {$Define Optimize}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      Images8,
      ImgBase8,
      ImgCore8,
      ImgSprt8,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicGifCr,
      PicRdCr8,
      PicRdCrC;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { These define internal error codes }
      Buffer_Overflow = 2001;
      Frame_Overflow = 2002;
      Finishing_Error = 2003;

     { This defines the size of the buffers }
      Buffer_Size = 4095;

     { This defines the size of the out buffer }
      Out_Buffer_Size = 1048;

    Type
     { Defines the object type that handles output }
      Output_Type = Object( Output_Core_Type )
                      Image: Image_Pointer_Type;
                      Constructor Start;
                      Procedure Adjust_Column( Increment_Amount, New_Row: Word_Type );
                      Function  Initialize_Image( Image_Pointer: Pointer; New_Image_Height: Word ): Integer_Type;
                      Procedure Put_Pixel( Row, Column: Word_Type; Data: Image_Element );
                    End;

     { Defines the procedure pointer type }
      Add_Image_Type = Procedure( Var Output: Output_Type; Data: Image_Element; Var Full_Error: Boolean );

     { This small array holds bytes }
      Array4 = packed Array[ 0 .. 3 ] of Byte;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add to Image normal.

    This procedure is used when reading
    standard GIF files.  It puts the
    information in the image in the
    proper order.

***************************************)

    Procedure Add_To_Image_Normal( Var Output: Output_Type; Data: Image_Element; Var Add_Error: Boolean ); Far;
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal starting' );
       {$EndIf}
        If Output.Internal_Location < Output.Internal_Limit
          then
            Begin
              Inc( Output.Internal_Location );
              Output.Image^.Image_Area^[ Output.Internal_Location ] := Data;
            End
          else
            Add_Error := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Output
        Mov EBx, [ ESi ].Output_Type.Internal_Location
        Cmp EBx, [ ESi ].Output_Type.Internal_Limit
        JB !Skip_Error
        Mov ESi, Add_Error
        Mov byte ptr [ ESi ], 1
        Jmp !Done
        !Skip_Error:
        Inc EBx
        Mov EDi, [ ESi ].Output_Type.Image
        Mov [ ESi ].Output_Type.Internal_Location, EBx
        Mov EDi, [ EDi ].Image_Type.Image_Area
        Mov Al, Data
        Add EDi, EBx
        Mov [ EDi - 1 ], Al
        !Done:
      End;
     {$Else}
      Begin
        Asm
          Push EAx
          Push EBx
          Push ESi
          Push EDi
          Mov ESi, Output
          Mov EDi, Add_Error
          Mov EBx, [ ESi ].Output_Type.Internal_Location
          Cmp EBx, [ ESi ].Output_Type.Internal_Limit
          JB @Skip_Error
          Mov byte ptr [ EDi ], True
          Jmp @Done
          @Skip_Error:
          Inc EBx
          Mov EDi, [ ESi ].Output_Type.Image
          Mov [ ESi ].Output_Type.Internal_Location, EBx
          Mov EDi, [ EDi ].Image_Type.Image_Area
          Mov Al, Data
          Mov [ EDi + EBx - 1 ], Al
          @Done:
          Pop EDi
          Pop ESi
          Pop EBx
          Pop EAx
        End;
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal starting' );
       {$EndIf}
       {$IfDef Intel16}
        Asm
         { If Output.Internal_Location < Output.Internal_Limit }
          LEs Di, Output
          Mov Bx, [ Es:Di ].Output_Type.Internal_Location
          Cmp Bx, [ Es:Di ].Output_Type.Internal_Limit
          JB @Skip_Error
          LEs Di, Add_Error
          Mov byte ptr [ Es:Di ], True
          Jmp @Done
          @Skip_Error:
         { Inc( Output.Internal_Location ) }
          LEs Di, Output
          Mov Bx, [ Es:Di ].Output_Type.Internal_Location
          Inc [ Es:Di ].Output_Type.Internal_Location
         { Output.Image^.Image_Area^[ Output.Internal_Location ] := Data }
          LEs Di, [ Es:Di ].Output_Type.Image
          Mov Al, Data
          LEs Di, [ Es:Di ].Image_Type.Image_Area
          Mov [ Es:Di + Bx ], Al
          @Done:
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov RSi, Output
          Mov R8, Add_Error
          Mov EBx, [ RSi ].Output_Type.Internal_Location
          Cmp EBx, [ RSi ].Output_Type.Internal_Limit
          JB @Skip_Error
          Mov byte ptr [ R8 ], True
          Jmp @Done
          @Skip_Error:
          LEA RBx, [ EBx + 1 ]  { Increment and convert to 64 bits }
          Mov R8, [ RSi ].Output_Type.Image
          Mov [ RSi ].Output_Type.Internal_Location, EBx
          Mov R8, [ R8 ].Image_Type.Image_Area
          Mov Al, Data
          Mov [ R8 + RBx - 1 ], Al
          @Done:
        End [ 'RAx', 'RBx', 'RSi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If Output.Internal_Location < Output.Internal_Limit then *)
          LdR R1, Output
          LdR R2, [ R1, Output_Type.Internal_Location ]
          LdR R3, [ R1, Output_Type.Internal_Limit ]
          Cmp R2, R3
          BGE .LOver
         (* Inc( Output.Internal_Location ) *)
          Add R2, R2, #1
          StR R2, [ R1, Output_Type.Internal_Location ]
         (* Output.Image^.Image_Area^[ Output.Internal_Location ] := Data *)
          LdR R0, [ R1, Output_Type.Image ]
          LdRB R3, Data
          LdR R0, [ R0, Image_Type.Image_Area ]
          Sub R2, R2, #1
          StRB R3, [ R0, R2 ]
          B .LDone
          .LOver:
         (* else Add_Error := True *)
          LdR R1, Add_Error
          Mov R0, True
          StRB R0, [ R1 ]
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If Output.Internal_Location < Output.Internal_Limit then *)
          LdR X1, Output
          LdR W2, [ X1, Output_Type.Internal_Location ]
          LdR W3, [ X1, Output_Type.Internal_Limit ]
          Cmp W2, W3
          B.GE .LOver
         (* Inc( Output.Internal_Location ) *)
          Add W2, W2, #1
         (* Output.Image^.Image_Area^[ Output.Internal_Location ] := Data *)
          StR W2, [ X1, Output_Type.Internal_Location ]
          LdR X0, [ X1, Output_Type.Image ]!  (* bypass possible alignment problem *)
          LdRB W3, Data
          LdR X4, [ X0, Image_Type.Image_Area ]!  (* bypass alignment problem *)
          Sub X2, X2, #1
          StRB W3, [ X4, X2 ]
          B .LDone
          .LOver:
         (* else Add_Error := True *)
          LdR X1, Add_Error
          Mov W0, True
          StRB W0, [ X1 ]
          .LDone:
        End [ 'X0', 'X1', 'X2', 'W3', 'X4' ];
       {$Else}
        If Output.Internal_Location < Output.Internal_Limit
          then
            Begin
              Inc( Output.Internal_Location );
              Output.Image^.Image_Area^[ Output.Internal_Location ] := Data;
            End
          else
            Add_Error := True;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add to Image interlaced.

    This procedure is used when reading
    interlaced GIF files.  It puts the
    information in the image in the
    proper order.

***************************************)

    Procedure Add_To_Image_Interlaced( Var Output: Output_Type; Data: Image_Element; Var Add_Error: Boolean ); Far;
      Const
        Title = 'Add_To_Image_Interlaced';
        Amounts: Array4 = ( 7, 3, 1, 0 );
        Alist: Array4 = ( 8, 8, 4, 2 );
        BList: Array4 = ( 5, 3, 2, 0 );
      Var
        Total_Rows,
        Offset_Row: LongInt;
        Skip_Extras: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
        Case Output.Pass of
          0 .. 3:
            Total_Rows := Amounts[ Output.Pass ];
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Output.Pass' );
             {$EndIf}
              Add_Error := True;
              Exit;
            End;
        End; {case}
        Skip_Extras := not Blend_Pixels;
       {$IfDef AMD64}
        Asm
         { OffSet_Row := 0 }
          Mov OffSet_Row, 0
          Mov R8, Output
          Mov R9d, Total_Rows
          Mov RDi, [ R8 ].Output_Type.Image
          Mov R10d, [ R8 ].Output_Type.Internal_Row
          Mov R11d, [ R8 ].Output_Type.Internal_Column
          MovZX RCx, word ptr [ RDi ].Image_Type.X_Area
          @My_Repeat:
         { Output.Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
          LEA RAx, [ R10d ]
          LEA RSi, [ R11d ]
          Add EAx, OffSet_Row
          MovZX RDx, word ptr [ RDi ].Image_Type.Y_Area
          Cmp EAx, EDx
          JA @Skip
          Dec RAx
          Cmp RSi, RCx
          Mov RBx, [ RDi ].Image_Type.Image_Area
          JA @Skip
          Mul RCx
          Mov Dl, Data
          Add RSi, RAx
          Mov [ RSi + RBx - 1 ], Dl
          @Skip:
         { Inc( OffSet_Row ) }
          Inc OffSet_Row
         { Until ( OffSet_Row > Total_Rows ) or Skip_Extras }
          Cmp Skip_Extras, 0
          JE @Exit
          Cmp Offset_Row, R9d
          JLE @My_Repeat
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { OffSet_Row := 0 }
          Mov OffSet_Row, 0
         { Repeat }
          !My_Repeat:
         { Output.Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
          Mov EDi, Output
          Mov EAx, [ EDi ].Output_Type.Internal_Row
          Mov ESi, [ EDi ].Output_Type.Internal_Column
          Add EAx, OffSet_Row
          Mov EDi, [ EDi ].Output_Type.Image
          MovZX EDx, word ptr [ EDi ].Image_Type.Y_Area
          Cmp EAx, EDx
          MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
          JA !Skip
          Dec EAx
          Cmp ESi, ECx
          Mov EBx, [ EDi ].Image_Type.Image_Area
          JA !Skip
          Mul ECx
          Mov Dl, Data
          Dec EAx
          Add ESi, EAx
          Mov [ ESi + EBx ], Dl
          !Skip:
         { Inc( OffSet_Row ) }
          Inc dword ptr OffSet_Row
         { Until ( OffSet_Row > Total_Rows ) or Skip_Extras }
          Cmp Skip_Extras, 0
          JE !Exit
          Mov EAx, Total_Rows
          Cmp Offset_Row, EAx
          JLE !My_Repeat
          !Exit:
        End;
       {$Else}
        Asm
          PushAD
         { OffSet_Row := 0 }
          Mov OffSet_Row, 0
         { Repeat }
          @My_Repeat:
         { Output.Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
          Mov EDi, Output
          Mov EAx, [ EDi ].Output_Type.Internal_Row
          Mov ESi, [ EDi ].Output_Type.Internal_Column
          Add EAx, OffSet_Row
          Mov EDi, [ EDi ].Output_Type.Image
          MovZX EDx, word ptr [ EDi ].Image_Type.Y_Area
          Cmp EAx, EDx
          MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
          JA @Skip
          Dec EAx
          Cmp ESi, ECx
          Mov EBx, [ EDi ].Image_Type.Image_Area
          JA @Skip
          Mul ECx
          Mov Dl, Data
          Add ESi, EAx
          Mov [ ESi + EBx - 1 ], Dl
          @Skip:
         { Inc( OffSet_Row ) }
          Inc OffSet_Row
         { Until ( OffSet_Row > Total_Rows ) or Skip_Extras }
          Cmp Skip_Extras, 0
          JE @Exit
          Mov EAx, Total_Rows
          Cmp Offset_Row, EAx
          JLE @My_Repeat
          @Exit:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R7, Output
         (* OffSet_Row := 0 *)
          Mov R8, #0
          LdR R6, [ R7, Output_Type.Image ]
          LdRB R9, Data
          LdR R2, [ R6, Image_Type.Image_Area ]
          LdRH R3, [ R6, Image_Type.X_Area ]
          LdRH R4, [ R6, Image_Type.Y_Area ]
          LdR R5, [ R7, Output_Type.Internal_Column ]
         (* Repeat *)
          .LRepeat:
         (* Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) *)
          LdR R1, [ R7, Output_Type.Internal_Row ]
          Add R1, R1, R8
          Cmp R1, R4
          BHi .LSkip
          Sub R1, R1, #1
          Cmp R5, R3
          BHi .LSkip
          MlA R0, R1, R3, R5
          Sub R0, R0, #1
          StRB R9, [ R2, R0 ]
          .LSkip:
         (* Inc( OffSet_Row ) *)
          Add R8, R8, #1
         (* Until ( OffSet_Row > Total_Rows ) or Skip_Extras *)
          LdRB R0, Skip_Extras
          LdR R1, Total_Rows
          Cmp R0, #0
          BEq .LExit
          Cmp R8, R1
          BLE .LRepeat
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X7, Output
         (* OffSet_Row := 0 *)
          Mov W8, #0
          LdR W5, [ X7, Output_Type.Internal_Column ]
          LdR W10, [ X7, Output_Type.Internal_Row ]
          LdR X6, [ X7, Output_Type.Image ]!  (* Bypass possible alignment problem *)
          LdRB W11, Skip_Extras
          LdR W12, Total_Rows
          LdRH W3, [ X6, Image_Type.X_Area ]
          LdRH W4, [ X6, Image_Type.Y_Area ]
          LdR X2, [ X6, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
          LdRB W9, Data
         (* Repeat *)
          .LRepeat:
         (* Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) *)
          Add W1, W10, W8
          Cmp W1, W4
          B.Hi .LSkip
          Sub W1, W1, #1
          Cmp W5, W3
          B.Hi .LSkip
          MAdd W0, W1, W3, W5
          Sub W0, W0, #1
          StRB W9, [ X2, X0 ]
          .LSkip:
         (* Inc( OffSet_Row ) *)
          Add W8, W8, #1
         (* Until ( OffSet_Row > Total_Rows ) or Skip_Extras *)
          CBZ W11, .LExit
          Cmp W8, W12
          B.LE .LRepeat
          .LExit:
        End [ 'X0', 'W1', 'X2', 'W3', 'W4', 'W5', 'X6', 'X7', 'W8', 'W9', 'W10', 'W11', 'W12' ];
       {$Else}
        OffSet_Row := 0;
        Repeat
          Output.Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data );
          Inc( OffSet_Row );
        Until ( OffSet_Row > Total_Rows ) or Skip_Extras;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        Output.Adjust_Column( AList[ Output.Pass ], BList[ Output.Pass ] );
       {$Else}
        Case Output.Pass of
          0:
            Begin
              Output.Put_Pixel( Output.Internal_Row, Output.Internal_Column, Data );
              If Blend_Pixels
                then
                  For OffSet_Row := 1 to 7 do
                    Output.Put_Pixel( Output.Internal_Row + OffSet_Row, Output.Internal_Column, Data );
              Output.Adjust_Column( 8, 5 );
            End;
          1:
            Begin
              Output.Put_Pixel( Output.Internal_Row, Output.Internal_Column, Data );
              If Blend_Pixels
                then
                  For OffSet_Row := 1 to 3 do
                    Output.Put_Pixel( Output.Internal_Row + OffSet_Row, Output.Internal_Column, Data );
              Output.Adjust_Column( 8, 3 );
            End;
          2:
            Begin
              Output.Put_Pixel( Output.Internal_Row, Output.Internal_Column, Data );
              If Blend_Pixels
                then
                  Output.Put_Pixel( Succ( Output.Internal_Row ), Output.Internal_Column, Data );
              Output.Adjust_Column( 4, 2 );
            End;
          3:
            Begin
              Output.Put_Pixel( Output.Internal_Row, Output.Internal_Column, Data );
              Output.Adjust_Column( 2, 0 );
            End;
          else
            Add_Error := True;
        End; {case}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Output type - Start.

    This method initializes the output
    type.

***************************************)

    Constructor Output_Type.Start;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Start starting' );
       {$EndIf}
       { Initialize elements }
        Pass := 0;
        Image_Height := 0;
        Internal_Row := 0;
        Internal_Column := 0;
        Internal_Limit := 0;
        Internal_Location := 0;
        Image := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Start finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Output type - Initialize Image.

    This function initializes the Image output
    structure so that the information can be put
    in the proper location.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Output_Type.Initialize_Image( Image_Pointer: Pointer; New_Image_Height: Word ): Integer_Type;
      Const
        Title = 'Output_Type.Initialize_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Image_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdGif8.' + Title + ':  Image Pointer is nil', Invalid_Pointer );
             {$EndIf}
              Initialize_Image := Invalid_Pointer;
              Exit;
            End;
       { Set up the image variables }
        Image := Image_Pointer;
        Internal_Limit := Image^.X_Area * Image^.Y_Area;
        Pass := 0;
        Internal_Location := 0;
        Internal_Row := 1;
        Internal_Column := 1;
        Image_Height := New_Image_Height;
       { Set the return code }
        Initialize_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Output type - Put pixel.

    This procedure puts the given pixel
    element on the image if it's in the
    valid range.

***************************************)

    Procedure Output_Type.Put_Pixel( Row, Column: Word_Type; Data: Image_Element );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Output_Type.Put_Pixel';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Row <= Image^.Y_Area
          then
            Image^.Internal_Plot_Pixel( Column, Row, Data );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Output type - Adjust column.

    This procedure alters the column and row if
    necessary, so that the next picture element
    goes in the proper place.

*************************************************)

    Procedure Output_Type.Adjust_Column( Increment_Amount, New_Row: Word_Type );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Adjust_Column starting' );
       {$EndIf}
        Inc( Internal_Column );
        If Internal_Column > Image^.X_Area
          then
            Begin
              Internal_Column := 1;
              Inc( Internal_Row, Increment_Amount );
              If Internal_Row > Image_Height
                then
                  Begin
                    Internal_Row := New_Row;
                    Inc( Pass );
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Adjust_Column finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
       { Inc( Internal_Column ) }
        Inc dword ptr [ ESi ].Output_Type.Internal_Column
       { If Internal_Column > Image^.X_Area then }
        Mov EDi, [ ESi ].Output_Type.Image
        MovZX EAx, word ptr [ EDi ].Image_Type.X_Area
        Cmp [ ESi ].Output_Type.Internal_Column, EAx
        JBE !Skip1
       { Internal_Column := 1 }
        Mov [ ESi ].Output_Type.Internal_Column, 1
       { Inc( Internal_Row, Increment_Amount ) }
        Mov EBx, Increment_Amount
        Add [ ESi ].Output_Type.Internal_Row, EBx
       { If Internal_Row > Image_Height then }
        Mov EAx, [ ESi ].Output_Type.Image_Height
        Cmp [ ESi ].Output_Type.Internal_Row, EAx
        JBE !Skip1
       { Internal_Row := New_Row }
        Mov EAx, New_Row
        Mov [ ESi ].Output_Type.Internal_Row, EAx
       { Inc( Pass ) }
        Inc byte ptr [ ESi ].Output_Type.Pass
        !Skip1:
      End;
     {$Else}
      Begin
        Asm
          Push EAx
          Push EBx
          Push ESi
          Push EDi
          Mov ESi, Self
          Mov EDi, [ ESi ].Output_Type.Image
         { Inc( Internal_Column ) }
          Inc [ ESi ].Output_Type.Internal_Column
         { If Internal_Column > Image^.X_Area then }
          MovZX EAx, [ EDi ].Image_Type.X_Area
          Cmp [ ESi ].Output_Type.Internal_Column, EAx
          JBE @Skip1
         { Internal_Column := 1; Inc( Internal_Row, Increment_Amount ) }
          Mov EBx, Increment_Amount
          Mov [ ESi ].Output_Type.Internal_Column, 1
         { If Internal_Row > Image_Height then }
          Mov EAx, [ ESi ].Output_Type.Image_Height
          Add [ ESi ].Output_Type.Internal_Row, EBx
          Cmp [ ESi ].Output_Type.Internal_Row, EAx
          JBE @Skip1
         { Internal_Row := New_Row }
          Mov EAx, New_Row
         { Inc( Pass ) }
          Inc [ ESi ].Output_Type.Pass
          Mov [ ESi ].Output_Type.Internal_Row, EAx
          @Skip1:
          Pop EDi
          Pop ESi
          Pop EBx
          Pop EAx
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Self
       { Inc( Internal_Column ) }
        Inc [ Es:Di ].Output_Type.Internal_Column
       { If Internal_Column > Image^.X_Area then }
        Push Ds
        LDs Si, [ Es:Di ].Output_Type.Image
        Mov Ax, [ Ds:Si ].Image_Type.X_Area
        Pop Ds
        Cmp [ Es:Di ].Output_Type.Internal_Column, Ax
        JBE @Over1
       { Internal_Column := 1 }
        Mov [ Es:Di ].Output_Type.Internal_Column, 1
       { Inc( Internal_Row, Increment_Amount ) }
        Mov Ax, Increment_Amount
        Add [ Es:Di ].Output_Type.Internal_Row, Ax
       { If Internal_Row > Image_Height then }
        Mov Ax, [ Es:Di ].Output_Type.Image_Height
        Cmp [ Es:Di ].Output_Type.Internal_Row, Ax
        JBE @Over1
       { Internal_Row := New_Row }
        Mov Ax, New_Row
        Mov [ Es:Di ].Output_Type.Internal_Row, Ax
       { Inc( Output.Pass ) }
        Inc [ Es:Di ].Output_Type.Pass
        @Over1:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Adjust_Column starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          Mov R8, [ RSi ].Output_Type.Image
         { Inc( Internal_Column ) }
          Inc [ RSi ].Output_Type.Internal_Column
         { If Internal_Column > Image^.X_Area then }
          MovZX EAx, [ R8 ].Image_Type.X_Area
          Cmp [ RSi ].Output_Type.Internal_Column, EAx
          JBE @Skip1
         { Internal_Column := 1; Inc( Internal_Row, Increment_Amount ) }
          Mov EBx, Increment_Amount
          Mov [ RSi ].Output_Type.Internal_Column, 1
         { If Internal_Row > Image_Height then }
          Mov EAx, [ RSi ].Output_Type.Image_Height
          Add [ RSi ].Output_Type.Internal_Row, EBx
          Cmp [ RSi ].Output_Type.Internal_Row, EAx
          JBE @Skip1
         { Internal_Row := New_Row }
          Mov EAx, New_Row
         { Inc( Pass ) }
          Inc [ RSi ].Output_Type.Pass
          Mov [ RSi ].Output_Type.Internal_Row, EAx
          @Skip1:
        End [ 'RAx', 'RBx', 'RSi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Inc( Internal_Column ) *)
          LdR R0, __Self
          LdR R1, [ R0, Output_Type.Internal_Column ]
          Add R1, R1, #1
          StR R1, [ R0, Output_Type.Internal_Column ]
         (* If Internal_Column > Image^.X_Area then *)
          LdR R2, [ R0, Output_Type.Image ]
          LdRH R3, [ R2, Image_Type.X_Area ]
          Cmp R1, R3
          BLE .LSkip
         (* Internal_Column := 1 *)
          Mov R4, #1
          StR R4, [ R0, Output_Type.Internal_Column ]
         (* Inc( Internal_Row, Increment_Amount ) *)
          LdR R4, Increment_Amount
          LdR R5, [ R0, Output_Type.Internal_Row ]
          Add R5, R5, R4
          StR R5, [ R0, Output_Type.Internal_Row ]
         (* If Internal_Row > Image_Height then *)
          LdR R4, [ R0, Output_Type.Image_Height ]
          Cmp R5, R4
          BLE .LSkip
         (* Internal_Row := New_Row *)
          LdR R4, New_Row
          StR R4, [ R0, Output_Type.Internal_Row ]
         (* Inc( Pass ) *)
          LdRB R5, [ R0, Output_Type.Pass ]
          Add R5, R5, #1
          StRB R5, [ R0, Output_Type.Pass ]
          .LSkip:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Inc( Internal_Column ) *)
          LdR X0, __Self
          LdR W1, [ X0, Output_Type.Internal_Column ]
          Add W1, W1, #1
          StR W1, [ X0, Output_Type.Internal_Column ]
         (* If Internal_Column > Image^.X_Area then *)
          LdR X2, [ X0, Output_Type.Image ]!  (* Avoid possible alignment probem *)
          LdR X0, __Self
          LdRH W3, [ X2, Image_Type.X_Area ]
          Cmp W1, W3
          B.LE .LSkip
         (* Internal_Column := 1 *)
          Mov W1, #1
         (* Inc( Internal_Row, Increment_Amount ) *)
          LdR W4, Increment_Amount
          LdR W5, [ X0, Output_Type.Internal_Row ]
          StR W1, [ X0, Output_Type.Internal_Column ]
          Add W5, W5, W4
         (* If Internal_Row > Image_Height then *)
          LdR W4, [ X0, Output_Type.Image_Height ]
          StR W5, [ X0, Output_Type.Internal_Row ]
          Cmp W5, W4
          B.LE .LSkip
         (* Internal_Row := New_Row *)
          LdR W4, New_Row
         (* Inc( Pass ) *)
          LdRB W5, [ X0, Output_Type.Pass ]
          StR W4, [ X0, Output_Type.Internal_Row ]
          Add W5, W5, #1
          StRB W5, [ X0, Output_Type.Pass ]
          .LSkip:
        End [ 'X0', 'W1', 'X2', 'W3', 'W4', 'W5' ];
       {$Else}
        Inc( Internal_Column );
        If Internal_Column > Image^.X_Area
          then
            Begin
              Internal_Column := 1;
              Inc( Internal_Row, Increment_Amount );
              If Internal_Row > Image_Height
                then
                  Begin
                    Internal_Row := New_Row;
                    Inc( Pass );
                  End;
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Adjust_Column finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode image.

    This function is the main routine
    used to decode an image from a GIF
    file.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Decode_Image( Var Infile: File; Var Output: Output_Type; BitMask: Word;
                           Add_Image: Add_Image_Type ): Integer_Type;
      Var
        Max_Code,
        Out_Count,
        Free_Code,
        Quit_Code,
        Clear_Code,
        First_Free: Word_Type;
        Bits_Stream: Bits_Stream_Type;
        Code_Size,
        Initial_Code_Size: Byte;

     (* This sub-procedure initialzes all the variables to their origional values
        so that the decoder can start fresh again. *)
      Procedure Initialize_All;
        Const
          Title = 'Decode_Image.Initialize_All';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Code_Size := Initial_Code_Size;
          Clear_Code := 1 shl Code_Size;
          Quit_Code := Succ( Clear_Code );
          First_Free := Succ( Quit_Code );
          Free_Code := First_Free;
          Inc( Code_Size );
          Max_Code := 1 shl Code_Size;
          Out_Count := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Decode_Image';
      Var
        My_Result: Integer_Type;
        Count: Integer;
        Code,
        In_Code,
        Old_Code,
        Current_Code: Word;
        Prefix: Array[ 0 .. Buffer_Size ] of Word;
        Out_Code: Array[ 0 .. Out_Buffer_Size ] of Byte;
        Suffix: array[ 0 .. Buffer_Size ] of Byte;
        Final_Code: Byte;
        Done,
        Add_Error,
        Over_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize structures }
        FillChar( Prefix, SizeOf( Prefix ), #0 );
        FillChar( Suffix, SizeOf( Suffix ), #0 );
        FillChar( Out_Code, SizeOf( Out_Code ), #0 );
       { Initialize variables }
        Old_Code := 0;
        Final_Code := 0;
       { Read the initial code }
        My_Result := File_Read( Infile, Initial_Code_Size, SizeOf( Initial_Code_Size ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Decode_Image := My_Result;
              Exit;
            End;
        If  not ( Initial_Code_Size in [ 2 .. 8 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Initial_Code_Size!' );
             {$EndIf}
              Decode_Image := Out_Of_Range;
              Exit;
            End;
       { Start the process }
        Bits_Stream.Start;
        Initialize_All;
        Add_Error := False;
        Done := False;
        Repeat
          Over_Error := False;
          My_Result := Get_Stream_Bits( Infile, Bits_Stream, Code_Size, Code, Done );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, Get_Stream_Bits error', My_Result );
               {$EndIf}
                Decode_Image := My_Result;
                Exit;
              End;
          If Code <> Quit_Code
            then
              If Code = Clear_Code
                then
                  Begin
                    Initialize_All;
                    My_Result := Get_Stream_Bits( Infile, Bits_Stream, Code_Size, Code, Done );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Get_Stream_Bits error', My_Result );
                         {$EndIf}
                          Decode_Image := My_Result;
                          Exit;
                        End;
                    Current_Code := Code;
                    Old_Code := Code;
                    Final_Code := Code and BitMask;
                    Add_Image( Output, Final_Code, Add_Error );
                  End
                else
                  Begin
                    Current_Code := Code;
                    In_Code := Code;
                    If Code >= Free_Code
                      then
                        Begin
                          Current_Code := Old_Code;
                          Out_Code[ Out_Count ] := Final_Code;
                          Inc( Out_Count );
                        End;
                    If Current_Code > BitMask
                      then
                        Repeat
                          Over_Error := Out_Count > Out_Buffer_Size;
                          If Over_Error
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, Title + ': Over Error occured!' );
                               {$EndIf}
                              End
                            else
                              Begin
                                Out_Code[ Out_Count ] := Suffix[ Current_Code ];
                                Inc( Out_Count );
                                Current_Code := Prefix[ Current_Code ];
                              End;
                        Until ( Current_Code <= BitMask ) or Over_Error;
                    Over_Error := Out_Count > Out_Buffer_Size;
                    If Over_Error
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Over Error occured!' );
                         {$EndIf}
                        End
                      else
                        Begin
                          Final_Code := Current_Code and BitMask;
                          Out_Code[ Out_Count ] := Final_Code;
                          Count := Out_Count;
                          Inc( Out_Count );
                          Repeat
                            Add_Image( Output, Out_Code[ Count ], Add_Error );
                            Dec( Count )
                          Until ( Count < 0 ) or Add_Error;
                          Out_Count := 0;
                          Over_Error := Free_Code > Buffer_Size;
                          If Over_Error or Add_Error
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, Title + ': Over or Add error occured!' );
                               {$EndIf}
                              End
                            else
                              Begin
                                Suffix[ Free_Code ] := Final_Code;
                                Prefix[ Free_Code ] := Old_Code;
                                Old_Code := In_Code;
                                Inc( Free_Code );
                                If Free_Code >= Max_Code
                                  then
                                    If Code_Size < 12
                                      then
                                        Begin
                                          Inc( Code_Size );
                                          Max_Code := 1 shl Code_Size;
                                        End;
                              End;
                        End;
                  End;
        Until Done or ( My_Result <> 0 ) or Over_Error or Add_Error;
       { Check for possible errors }
        If My_Result = 0
          then
            If Over_Error
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Final result is Buffer Overflow!' );
                 {$EndIf}
                  My_Result := Buffer_Overflow;
                End
              else
                If Add_Error
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Final result is Frame Overflow!' );
                     {$EndIf}
                      My_Result := Frame_Overflow;
                    End
                  else
                    If not Done
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': Final result is Finishing Error!' );
                         {$EndIf}
                          My_Result := Finishing_Error;
                        End;
       { Set the return code }
        Decode_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read GIF frame.

    This function gathers the image
    information and attempts to read in
    the image from the GIF file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Read_GIF_Frame( Var Infile: File; Var Image: Pointer; Color_Array: Color_Array_Type;
                             Total_Colors: Word;  Bits_Per_Pixel: Byte; Var Picture: Picture_Core_Type;
                             Var X, Y: Integer; Background_Color: LongInt ): Integer_Type;
      Const
        Title = 'Read_GIF_Frame';
        Bit_Mask: Array[ 1 .. 8 ] of Byte = ( $1, $3, $7, $F, $1F, $3F, $7F, $FF );
      Var
        Use_Procedure: Add_Image_Type;
        Temp: LongInt;
        Image_Data: GIF_Image_Header;
        Output: Output_Type;
        My_Result: Integer_Type;
        Interlaced,
        Local_Color_Map,
        Need_To_Allocate: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        FillChar( Image_Data, SizeOf( Image_Data ), #0 );
       { Initialize the output object }
        Output.Start;
       { Determine if need to allocate image }
        Need_To_Allocate := Image = Nil;
       { Read in the image data }
        My_Result := File_Read( Infile, Image_Data, SizeOf( Image_Data ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_GIF_Frame := My_Result;
              Exit;
            End;
       { Decode the image data }
        Y := Succ( Image_Data.Top );
        X := Succ( Image_Data.Left );
        Local_Color_Map := ( Image_Data.Flags and $80 ) <> 0;
        If Local_Color_Map
          then
            Begin
              Bits_Per_Pixel := Succ( Image_Data.Flags and 7 );
              Total_Colors := 1 shl Bits_Per_Pixel;
            End;
        Interlaced := ( Image_Data.Flags and $40 ) <> 0;
       { Allocate memory if needed }
        If Need_To_Allocate
          then
            Image := Allocate_Biggest_Possible_Buffer( Image_Data.Width, Image_Data.Height );
        If Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No Image!' );
             {$EndIf}
              Read_GIF_Frame := Out_Of_Memory;
              Exit;
            End;
       { Initialize the image }
        My_Result := Output.Initialize_Image( Image, Image_Data.Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Initialize_Image error', My_Result );
             {$EndIf}
              Read_GIF_Frame := My_Result;
              Exit;
            End;
        If Local_Color_Map
          then
            Begin
             { Read in the color map }
              My_Result := Read_Color_Map( Infile, Color_Array, Total_Colors, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Read_Color_Map error', My_Result );
                   {$EndIf}
                    Read_GIF_Frame := My_Result;
                    Exit;
                  End;
            End;
        If Picture.Transparent
          then
            Color_Array[ Picture.Transparent_Color ] := 0;
       { Fill the image }
        FillChar( Output.Image^.Image_Area^, Output.Internal_Limit, Background_Color );
        My_Result := File_Position( Infile, Temp );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
             {$EndIf}
              Read_GIF_Frame := My_Result;
              Exit;
            End;
       { Determine the procedure to use }
        If Interlaced
          then
           {$IfDef FreePascal}
            Use_Procedure := @Add_To_Image_Interlaced
           {$Else}
            Use_Procedure := Add_To_Image_Interlaced
           {$EndIf}
          else
           {$IfDef FreePascal}
            Use_Procedure := @Add_To_Image_Normal;
           {$Else}
            Use_Procedure := Add_To_Image_Normal;
           {$EndIf}
       { Decode the image frame }
        My_Result := Decode_Image( Infile, Output, Bit_Mask[ Bits_Per_Pixel ], Use_Procedure );
        If My_Result <> 0
          then
            Begin
              My_Result := File_Seek( Infile, Temp );
              If My_Result = 0
                then
                  My_Result := Dump_Decode_Image( Infile );
            End;
       { Map everything to the colors }
        With Image_Type( Image^ ) do
          Map_To_Color( Image_Area^, X_Area * Y_Area, Color_Array );
       { Set the return code }
        Read_GIF_Frame := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dump GIF frame.

    This function gathers the image
    information and attempts to read in
    the image from the GIF file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Dump_GIF_Frame( Var Infile: File; Total_Colors: Word; Bits_Per_Pixel: Byte ): Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Dump_GIF_Frame';
      Var
        Image_Data: GIF_Image_Header;
        My_Result: Integer_Type;
        Color_Array: Color_Array_Type;
        Local_Color_Map: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the image header }
        My_Result := File_Read( Infile, Image_Data, SizeOf( Image_Data ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Dump_GIF_Frame := My_Result;
              Exit;
            End;
       { Retrieve data from the header }
        Local_Color_Map := ( Image_Data.Flags and $80 ) <> 0;
        If Local_Color_Map
          then
            Begin
              Bits_Per_Pixel := Succ( Image_Data.Flags and 7 );
              Total_Colors := 1 shl Bits_Per_Pixel;
            End;
       { If a local color map exists, get it }
        If Local_Color_Map
          then
            My_Result := Read_Color_Map( Infile, Color_Array, Total_Colors, True );
        If My_Result = 0
          then
            My_Result := Dump_Decode_Image( Infile );
       { Set the return code }
        Dump_GIF_Frame := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize color array.

    This procedure initializes the color
    array in the event that the GIF file
    has no color palattes at all.

***************************************)

    Procedure Initialize_Color_Array( Var Color_Array: Color_Array_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Initialize_Color_Array';
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 0 to 255 do
          Color_Array[ Indexer ] := Succ( Indexer );
       { part of the GIF89a extention }
        Color_Array[ 1 ] := Map_Color( 0, 0, 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read GIF Image.

    As previously defined.

***************************************)

    Function Internal_Read_GIF_Image( Var Infile: File; Var Image: Pointer;
                                      Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_GIF_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: Integer_Type;
        X,
        Y: Integer;
        Gif_Heading: Gif_Header;
        Seperator: Char;
        Continue,
        Semaphore_Okay,
        Global_Color_Map: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Picture_Pointer := Nil;
        Frames := 0;
        Continue := True;
        Semaphore_Okay := False;
       { Check for valid image & Thread }
        If Image = Nil
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
        If My_Result = 0
          then
            Begin
             { Lock the structure }
              Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
              Semaphore_Okay := Picture_Pointer <> Nil;
              If not Semaphore_Okay
                then
                  My_Result := Internal_Error;
            End;
        If ( My_Result = 0 ) and ( Picture_Pointer <> Nil )
          then
            Begin
             { Read in the header }
              With Picture_Pointer^ do
                Begin
                  Transparent := False;
                  Disposal_Method := 0;
                  Last_Image := Nil;
                End;
              My_Result := Read_GIF_Header( Infile, Gif_Heading );
            End;
       { Retrieve info from the header }
        If ( My_Result = 0 ) and ( Picture_Pointer <> Nil )
          then
            With Picture_Pointer^ do
              Begin
                Bits_Per_Pixel := Succ( Gif_Heading.Flags and 7 );
                Total_Colors := 1 shl Bits_Per_Pixel;
                Global_Color_Map := ( Gif_Heading.Flags and $80 ) <> 0;
                If Global_Color_Map
                  then
                    My_Result := Read_Color_Map( Infile, Global_Array, Total_Colors, True )
                  else
                    Initialize_Color_Array( Global_Array );
                If My_Result = 0
                  then
                    My_Result := File_Position( Infile, Restart_Offset );
                Background_Color := Gif_Heading.Background;
                Current_Frame := 1;
              End;
       { Decode the image }
        While ( My_Result = 0 ) and Continue do
          Begin
            My_Result := File_Read( Infile, Seperator, SizeOf( Seperator ) );
            If My_Result = 0
              then
                Case Seperator of
                  ',': { Image }
                    With Picture_Pointer^ do
                      Begin
                        If Image <> Nil
                          then
                            Begin
                              Inc( Frames );
                              My_Result := Dump_GIF_Frame( Infile, Total_Colors, Bits_Per_Pixel );
                              Restart_Total := Frames;
                            End
                          else
                            Begin
                              My_Result := Read_GIF_Frame( Infile, Image, Global_Array, Total_Colors, Bits_Per_Pixel,
                                                           Picture_Pointer^, X, Y, Background_Color );
                              If My_Result = 0
                                then
                                  Picture_Pointer^.Image_Encoding_Style := GIF;
                              Current_Offset := FilePos( Infile );
                            End;
                      End;
                  '!': { Extention }
                    My_Result := Decode_Extention( Infile, Picture_Pointer^ );
                  ';': { Proper end of file }
                    Begin
                      Continue := False;
                      Picture_Pointer^.Image_Encoding_Style := GIF;
                    End;
                  else { Corrupted file }
                    Begin
                      My_Result := Unsupported_Format;
                      Picture_Pointer^.Image_Encoding_Style := GIF;
                    End;
                End; {Case}
          End;
       { Set the return code }
        Internal_Read_GIF_Image := My_Result;
       { Release the structure }
        If Semaphore_Okay
          then
            Begin
              My_Result := Picture_Pointer^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                    Internal_Read_GIF_Image := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal update GIF image.

    As previously defined.

***************************************)

    Function Internal_Update_GIF_Image( Var Infile: File; Image: Pointer;
                                        Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Update_GIF_Image';
      Var
        New_Image: Pointer;
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: Integer_Type;
        X,
        Y: Integer;
        Seperator: Char;
        Continue: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If not Valid_Image( Image )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid image' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdGif8.' + Title + ': Invalid_Image', 1 );
             {$EndIf}
              Internal_Update_GIF_Image := Invalid_Pointer;
              Exit;
            End;
       { Check for valid thread }
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdGif8.' + Title + ': Check_Thread error', My_Result );
             {$EndIf}
              Internal_Update_GIF_Image := My_Result;
              Exit;
            End;
       { Lock the structure }
        Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
        If Picture_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Get_Picture_Pointer_And_Reserve error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdGif8.' + Title + ': Get_Picture_Pointer_And_Reserve error', My_Result );
             {$EndIf}
              Internal_Update_GIF_Image := Internal_Error;
              Exit;
            End;
       { Initialize variables }
        X := 1;
        Y := 1;
        Continue := True;
        New_Image := Nil;
        With Picture_Pointer^ do
          Begin
           { Get info from the file }
            My_Result := File_Seek( Infile, Current_Offset );
           { Decode the info }
            If Last_Image <> Nil
              then
                Case Disposal_Method of
                  2:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Starting disposal method 2' );
                     {$EndIf}
                      Image_Dump_Image( Image, X, Y, Last_Image );
                      Image_Dispose( Last_Image );
                      Disposal_Method := 0;
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Finished disposal method 2' );
                     {$EndIf}
                    End;
                  3:
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Starting disposal method 3' );
                     {$EndIf}
                      Image_Exchange_Image( Image, X, Y, Last_Image );
                      Image_Dispose( Last_Image );
                      Disposal_Method := 0;
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Finished disposal method 3' );
                     {$EndIf}
                    End;
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Disposal Method is', Disposal_Method );
                     {$EndIf}
                    End;
                End; {case}
          End;
       { Decode the chunk }
        While ( My_Result = 0 ) and Continue do
          Begin
            Seperator := ' ';
            My_Result := File_Read( Infile, Seperator, SizeOf( Seperator ) );
            If My_Result = 0
              then
                Case Seperator of
                  ',': { Image }
                    With Picture_Pointer^ do
                      Begin
                        If New_Image <> Nil
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ' exiting, New_Image Uninitialize!' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'PcRdGif8.' + Title + ': New_Image problem', 204 );
                             {$EndIf}
                              Internal_Update_GIF_Image := Internal_Error;
                              My_Result := Picture_Pointer^.Release_Fast;
                              Exit;
                           End;
                        My_Result := Read_GIF_Frame( Infile, New_Image, Global_Array, Total_Colors,
                                                     Bits_Per_Pixel, Picture_Pointer^, X, Y, Background_Color );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Read_GIF_Frame error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'PcRdGif8.' + Title + ': Read_GIF_Frame error', My_Result );
                             {$EndIf}
                              Internal_Update_GIF_Image := My_Result;
                              My_Result := Picture_Pointer^.Release_Fast;
                              Exit;
                            End;
                        Case Disposal_Method of
                          2:
                            Begin
                              Image_Dump_Image( Image, X, Y, New_Image );
                             { Image_Fill( New_Image, 0 ); }
                              Last_Image := New_Image;
                              New_Image := Nil;
                            End;
                          3:
                            Begin
                              Image_Exchange_Image( Image, X, Y, New_Image );
                              Last_Image := New_Image;
                              New_Image := Nil;
                            End
                          else
                            Begin
                              Image_Put_Image( Image, X, Y, New_Image );
                              Image_Dispose( New_Image );
                            End;
                        End; {case}
                        My_Result := File_Position( Infile, Current_Offset );
                        Inc( Current_Frame );
                        Continue := False;
                      End;
                  '!': { Extention }
                    My_Result := Decode_Extention( Infile, Picture_Pointer^ );
                  ';': { Proper end of file }
                    Begin
                      With Picture_Pointer^ do
                        Begin
                          Current_Offset := Restart_Offset;
                          Current_Frame := 1;
                        End;
                      My_Result := File_Seek( Infile, Picture_Pointer^.Current_Offset );
                      Continue := True;
                    End;
                  else { Corrupted animation file }
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Corrupted file!' );
                     {$EndIf}
                      With Picture_Pointer^ do
                        Begin
                          Current_Offset := Restart_Offset;
                          Current_Frame := 1;
                        End;
                      My_Result := File_Seek( Infile, Picture_Pointer^.Current_Offset );
                      My_Result := Unsupported_Format;
                      Continue := False;
                    End;
                End; {Case}
          End;
       { Set the return code }
        Internal_Update_GIF_Image := My_Result;
        If Frames > 0
          then
            Dec( Frames )
          else
            Begin
              Frames := Picture_Pointer^.Restart_Total;
              Picture_Pointer^.Current_Frame := 1;
            End;
       { Release the structure }
        My_Result := Picture_Pointer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Update_GIF_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    If necessary, set up the trace file.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRdGif8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdGif8 initialized' );
   {$EndIf}
  End.


