(*****************************************************************************

  Picture Read GIF TrueColor
    Unit version 2.48

  This unit a image reading and decoding procedures for the PicRead unit.
  It will allow you to read in images of the GIF file format.

  Features:
    - Reads images in GIF formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read,
      even if it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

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
    1.10 - Updated code for alpha blending.
    1.20 - Updated code to support Free Pascal compiler.
    1.21 - Updated code to eliminate several bugs.
    2.00 - Updated code to use Trace unit and other enhancements.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Updated code to fix minor errors.
    2.20 - Updated code for Linux.
    2.30 - Updated unit to use PicGifCr unit.
    2.31 - Updated code to fix bug.
    2.40 - Updated code to reduce code size.
    2.41 - Updated code for tracing.
    2.42 - Minor updates & Tweaks.
    2.43 - Alterations, Added Arm32 code.
    2.44 - Added Arm 32-bit assembler code.
    2.45 - Added Arm 64-bit assembler code.
    2.46 - Minor optimizations for AMD 64-bit code.
    2.47 - Optimizations for faster performance.
    2.48 - More optimizations for better performance.

  Authors:
    Paul Renaud - 2020-2025, 2015-2018, 1996-1999, 2001-2003.

  Dedication:
    To Saint Anthony.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit PcRdGifT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

(***************************************

  Blend_Pixels.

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

    Function Internal_Read_GIF_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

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

    Function Internal_Update_GIF_Image( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternative faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generate additional debugging code }
    {$Define ErrorDialog}

    Uses
      ColorBse,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      ImagesT,
      ImgBaseT,
      ImgCoreT,
      ImgSprtT,
     {$IfDef Delphi}
      Semaphor,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrC,
      PicRdCrT,
      PicGifCr;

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
      Internal_Error = 2004;

     { This defines the size of the buffers }
      Buffer_Size = 4095;

     { This defines the size of the out buffer }
      Out_Buffer_Size = 1048;

     { This defines the transparent color }
      Transparent: Image_Element = ( Blue: 0; Green: 0; Red: 0; Alpha: 0 );

    Type
     { Defines the object type that handles output }
      Output_Type = Object( Output_Core_Type )
                      Image: Image_Pointer_Type;
                      Constructor Start;
                      Procedure Adjust_Column( Increment_Amount, New_Row: Word_Type );
                      Function  Initialize_Image( Image_Pointer: Pointer; New_Image_Height: Word ): LongInt;
                      Procedure Put_Pixel( Row, Column: Word_Type; Data: Image_Element );
                    End;

     { This defines a procedure type pointer }
      Add_Image_Type = Procedure( Var Output: Output_Type; Data: Image_Element; Var Full_Error: Boolean );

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

    Procedure Add_To_Image_Normal( Var Output: Output_Type; Data: Image_Element; Var Add_Error: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal starting' );
       {$EndIf}
       {$IfNDef Optimize}
        If Output.Internal_Location < Output.Internal_Limit
          then
            Begin
              Inc( Output.Internal_Location );
              Output.Image^.Image_Area^[ Output.Internal_Location ] := Data;
            End
          else
            Add_Error := True;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { If Output.Internal_Location < Output.Internal_Limit then }
          Mov ESi, Output
          Mov EAx, [ ESi ].Output_Type.Internal_Limit
          Cmp [ ESi ].Output_Type.Internal_Location, EAx
          JAE !Skip1
         { Inc( Output.Internal_Location ) }
          Inc dword ptr [ ESi ].Output_Type.Internal_Location
         { Output.Image^.Image_Area^[ Output.Internal_Location ] := Data }
          Mov EDi, [ ESi ].Output_Type.Internal_Location
          Mov ESi, [ ESi ].Output_Type.Image
          Mov EAx, Data
          Mov EBx, [ ESi ].Image_Type.Image_Area
          Dec EDi
          Mov [ EBx + EDi * 4 ], EAx
          Jmp !Skip2
         { else }
          !Skip1:
         { Add_Error := True }
          Mov EDi, Add_Error
          Mov byte ptr [ EDi ], 1
          !Skip2:
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDx
          Push ESi
         { If Output.Internal_Location < Output.Internal_Limit then }
          Mov ESi, Output
          Mov EBx, [ ESi ].Output_Type.Internal_Location
          Cmp EBx, [ ESi ].Output_Type.Internal_Limit
          JAE @Skip1
         { Inc( Output.Internal_Location ) }
          Inc [ ESi ].Output_Type.Internal_Location
         { Output.Image^.Image_Area^[ Output.Internal_Location ] := Data }
          Mov ESi, [ ESi ].Output_Type.Image
          Mov EAx, Data
          Mov EDx, [ ESi ].Image_Type.Image_Area
          Mov [ EDx + EBx * 4 ], EAx
          Jmp @Skip2
         { else }
          @Skip1:
         { Add_Error := True }
          Mov EDx, Add_Error
          Mov byte ptr [ EDx ], True
          @Skip2:
          Pop ESi
          Pop EDx
          Pop EBx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { If Output.Internal_Location < Output.Internal_Limit then }
          Mov RSi, Output
          Mov EBx, [ RSi ].Output_Type.Internal_Location
          Cmp EBx, [ RSi ].Output_Type.Internal_Limit
          JAE @Skip1
         { Inc( Output.Internal_Location ) }
          Inc [ RSi ].Output_Type.Internal_Location
         { Output.Image^.Image_Area^[ Output.Internal_Location ] := Data }
          Mov RSi, [ RSi ].Output_Type.Image
          Mov EAx, Data
          Mov RDx, [ RSi ].Image_Type.Image_Area
          Mov [ RDx + RBx * 4 ], EAx
          Jmp @Skip2
         { else }
          @Skip1:
         { Add_Error := True }
          Mov RDx, Add_Error
          Mov byte ptr [ RDx ], True
          @Skip2:
        End [ 'RAx', 'RBx', 'RSi', 'RDx' ];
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
          LdR R0, [ R1, Output_type.Image ]
          LdR R3, Data
          LdR R0, [ R0, Image_Type.Image_Area ]
          Sub R2, R2, #1
          StR R3, [ R0, R2, LSL #2 ]
          B .LDone
          .LOver:
         (*  else Add_Error := True *)
          LdR R1, Add_Error
          Mov R0, True
          StRB R0, [ R1 ]
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Output
          LdR W2, [ X1, Output_Type.Internal_Location ]
          LdR W3, [ X1, Output_Type.Internal_Limit ]
          Cmp W2, W3
          B.Lt .LSkip_Error
          LdR X1, Add_Error
          Mov W0, True
          StRB W0, [ X1 ]
          B .LDone
          .LSkip_Error:
          Add W2, W2, #1
          StR W2, [ X1, Output_Type.Internal_Location ]
          LdR X0, [ X1, Output_Type.Image ]!  (* Bypass alignment problem *)
          LdR W3, Data
          LdR X1, [ X0, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
          Sub X2, X2, #1
          StR W3, [ X1, X2, LSL #2 ]
          .LDone:
        End [ 'X0', 'X1', 'X2', 'W3' ];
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
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_To_Image_Normal finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add to Image interlaced.

    This procedure is used when reading
    interlaced GIF files.  It puts the
    information in the image in the
    proper order.

***************************************)

    Procedure Add_To_Image_Interlaced( Var Output: Output_Type; Data: Image_Element; Var Add_Error: Boolean );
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
         { Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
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
          Mov EDx, Data
          Add RSi, RAx
          Mov [ RSi * 4 + RBx - 4 ], EDx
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
         { Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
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
          Dec EAx
          Mov EDx, Data
          Add ESi, EAx
          Mov [ ESi * 4 + EBx ], EDx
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
         { Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) }
          Mov EDi, Output
          Mov EAx, [ EDi ].Output_Type.Internal_Row
          Mov ESi, [ EDi ].Output_Type.Internal_Column
          Add EAx, OffSet_Row
          Mov EDi, [ EDi ].Output_Type.Image
          MovZX EDx, word ptr [ EDi ].Image_Type.Y_Area
          MovZX ECx, word ptr [ EDi ].Image_Type.X_Area
          Cmp EAx, EDx
          JA @Skip
          Dec EAx
          Cmp ESi, ECx
          Mov EBx, [ EDi ].Image_Type.Image_Area
          JA @Skip
          Mul ECx
          Mov EDx, Data
          Add ESi, EAx
          Mov [ ESi * 4 + EBx - 4 ], EDx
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
          LdR R9, Data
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
          StR R9, [ R2, R0, LSL #2 ]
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
          Mov W8, WZR
          LdR X6, [ X7, Output_Type.Image ]!  (* bypass alignment problem *)
          LdR W9, Data
          LdR X7, Output
          LdRH W3, [ X6, Image_Type.X_Area ]
          LdRH W4, [ X6, Image_Type.Y_Area ]
          LdR X2, [ X6, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
          LdR W5, [ X7, Output_Type.Internal_Column ]
          LdRB W10, Skip_Extras
          LdR W11, Total_Rows
          LdR W12, [ X7, Output_Type.Internal_Row ]
         (* Repeat *)
          Sub X2, X2, #4
          .LRepeat:
         (* Image^.Internal_Plot_Pixel( Output.Internal_Column, Output.Internal_Row + OffSet_Row, Data ) *)
          Add W1, W12, W8
          Cmp W1, W4
          B.Hi .LSkip
          Sub W1, W1, #1
          Cmp W5, W3
          B.Hi .LSkip
          UMAddL X0, W1, W3, X5
          StR W9, [ X2, X0, LSL #2 ]
          .LSkip:
         (* Inc( OffSet_Row ) *)
          Add W8, W8, #1
         (* Until ( OffSet_Row > Total_Rows ) or Skip_Extras *)
          CBZ W10, .LExit
          Cmp W8, W11
          B.LE .LRepeat
          .LExit:
        End [ 'X0', 'W1', 'X2', 'W3', 'W4', 'W5', 'X6', 'X7', 'W8', 'W9', 'W10', 'W11', 'W12' ];
        OffSet_Row := 0;
        Repeat
          Output.Put_Pixel( Output.Internal_Row + OffSet_Row, Output.Internal_Column, Data );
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
                  For Offset_Row := 1 to 7 do
                    Output.Put_Pixel( Output.Internal_Row + OffSet_Row, Output.Internal_Column, Data );
              Output.Adjust_Column( 8, 5 );
            End;
          1:
            Begin
              Output.Put_Pixel( Output.Internal_Row, Output.Internal_Column, Data );
              If Blend_Pixels
                then
                  For Offset_Row := 1 to 3 do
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

    Function Output_Type.Initialize_Image( Image_Pointer: Pointer; New_Image_Height: Word ): LongInt;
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
              Error_Dialog( 'PcRdGifT.' + Title + ':  Image Pointer is nil', Invalid_Pointer );
             {$EndIf}
              Initialize_Image := Invalid_Pointer;
              Exit;
            End;
       { Set up the image variables }
        Image := Image_Pointer;
        Internal_Limit := Image^.X_Area * Image^.Y_Area;
        Pass := 0;
        Internal_Row := 1;
        Internal_Column := 1;
        Internal_Location := 0;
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
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Put_Pixel starting' );
       {$EndIf}
       { If we're in the image... }
        If Row <= Image^.Y_Area
          then { Plot the pixel }
            Image^.Internal_Plot_Pixel( Column, Row, Data );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Put_Pixel finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Output type - Adjust column.

    This procedure alters the column and row if
    necessary, so that the next picture element
    goes in the proper place.

*************************************************)

    Procedure Output_Type.Adjust_Column( Increment_Amount, New_Row: Word_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Output_Type.Adjust_Column starting' );
       {$EndIf}
       { Update the column }
        Inc( Internal_Column );
       { If we've reached the end of the column... }
        If Internal_Column > Image^.X_Area
          then
            Begin
             { Return to the beginning }
              Internal_Column := 1;
             { And go the the next row }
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

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode image.

    This function is the main routine
    used to decode an image from a GIF
    file.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Decode_Image( Var Infile: File; Var Output: Output_Type; BitMask: Word;
                           Add_Image: Add_Image_Type; Var Colors: Color_Array_Type ): LongInt;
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

     (* This sub-procedure initialzes all the variables to their original
        values so that the decoder can start fresh again. *)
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
        My_Result: LongInt;
        Count: Integer;
        Code,
        In_Code,
        Old_Code,
        Current_Code: Word;
        Prefix: Array[ 0 .. Buffer_Size ] of Word;
        Out_Code: Array[ 0 .. Out_Buffer_Size ] of Byte;
        Suffix: Array[ 0 .. Buffer_Size ] of Byte;
        Final_Code: Byte;
        Done,
        Add_Error,
        Over_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Structures }
        FillChar( Prefix, SizeOf( Prefix ), #0 );
        FillChar( Suffix, SizeOf( Suffix ), #0 );
        FillChar( Out_Code, SizeOf( Out_Code ), #0 );
       { Initialize variables }
        Old_Code := 0;
        Final_Code := 0;
       { Read from the buffer }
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
        If not ( Initial_Code_Size in [ 2 .. 8 ] )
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
                    Add_Image( Output, Colors[ Final_Code ], Add_Error );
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
                            Add_Image( Output, Colors[ Out_Code[ Count ] ], Add_Error );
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

    Function Read_GIF_Frame( Var Infile: File; Var Image: Pointer; Colors: Color_Array_Type;
                             Total_Colors: Word; Bits_Per_Pixel: Byte; Var Picture: Picture_Core_Type;
                             Var X, Y: Integer; Background_Color: Byte ): LongInt;
      Const
        Title = 'Read_GIF_Frame';
        Bit_Mask: packed Array[ 1 .. 8 ] of Byte = ( $1, $3, $7, $F, $1F, $3F, $7F, $FF );
      Var
        Use_Procedure: Add_Image_Type;
        Temp,
        My_Result: LongInt;
        Image_Data: GIF_Image_Header;
        Output: Output_Type;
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
              My_Result := Read_Color_Map( Infile, Colors, Total_Colors, True );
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
            Colors[ Picture.Transparent_Color ] := Transparent;
       { Fill the image }
        Output.Image^.Internal_Fill_Image( Colors[ Background_Color ] );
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
            Begin
             {$IfDef FreePascal}
              Use_Procedure := @Add_To_Image_Interlaced;
             {$Else}
              Use_Procedure := Add_To_Image_Interlaced;
             {$EndIf}
            End
          else
            Begin
             {$IfDef FreePascal}
              Use_Procedure := @Add_To_Image_Normal;
             {$Else}
              Use_Procedure := Add_To_Image_Normal;
             {$EndIf}
            End;
       { Decode the image frame }
        My_Result := Decode_Image( Infile, Output, Bit_Mask[ Bits_Per_Pixel ], Use_Procedure, Colors );
        If My_Result <> 0
          then
            Begin
              My_Result := File_Seek( Infile, Temp );
              If My_Result = 0
                then
                  My_Result := Dump_Decode_Image( Infile );
            End;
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

    Function Dump_GIF_Frame( Var Infile: File; Total_Colors: Word; Bits_Per_Pixel: Byte ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Dump_GIF_Frame';
      Var
        My_Result: LongInt;
        Image_Data: GIF_Image_Header;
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
    has no color palettes at all.

***************************************)

    Procedure Initialize_Color_Array( Var Color_Array: Color_Array_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Color: LongInt;
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Color_Array starting' );
       {$EndIf}
        For Indexer := 0 to 255 do
          Begin
            Color := Map_Color( Indexer, Indexer, Indexer, 255 );
            Color_Array[ Indexer ] := Image_Element( Color );
          End;
       { part of the GIF89a extention }
        Color := Map_Color( 0, 0, 0, 255 );
        Color_Array[ 1 ] := Image_Element( Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Color_Array finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read GIF Image.

    As previously defined.

***************************************)

    Function Internal_Read_GIF_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Read_GIF_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: LongInt;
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
             { Read in and check the header }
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
                              My_Result := File_Position( Infile, Current_Offset );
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
                    Internal_Read_GIF_Image := My_Result;;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal update GIF image.

    As previously defined.

***************************************)

    Function Internal_Update_GIF_Image( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Update_GIF_Image';
      Var
        New_Image: Pointer;
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: LongInt;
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
              Error_Dialog( 'PcRdGifT.' + Title + ': Invalid_Image', 1 );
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
              Error_Dialog( 'PcRdGifT.' + Title + ': Check_Thread error', My_Result );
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
              Error_Dialog( 'PcRdGifT.' + Title + ': Get_Picture_Pointer_And_Reserve error', My_Result );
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
                              Error_Dialog( 'PcRdGifT.' + Title + ': New_Image problem', 204 );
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
                              Error_Dialog( 'PcRdGifT.' + Title + ': Read_GIF_Frame error', My_Result );
                             {$EndIf}
                              Internal_Update_GIF_Image := My_Result;
                              My_Result := Picture_Pointer^.Release_Fast;
                              Exit;
                            End;
                        Case Disposal_Method of
                          2:
                            Begin
                              Image_Dump_Image( Image, X, Y, New_Image );
                             { Image_Fill( New_Image, LongInt( Transparent ); }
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

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRdGifT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdGifT initialized' );
   {$EndIf}
  End.


