(*****************************************************************************

  Picture Read FLI TrueColor
    Unit version 1.52

  This unit contains image reading and decoding procedures for the FLI format.

  Features:
    - Reads images in FLI and FLC formats.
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

  Versions
    1.00  - derived from the PicRead unit.
    1.10  - Updated code for alpha blending.
    1.20  - Updated code to support Free Pascal compiler.
    1.21  - Updated code to eliminate minor bug.
    1.22  - Updated code to use Trace unit and other enhancements.
    1.30  - Updated code for Delphi and Windows64.
    1.31  - Updated code to fix elusive Multi-thread memory allocation problem.
    1.40  - Updated code to use PicFliCr unit.
    1.41  - Finished 64-bit AMD assembler code.
    1.42  - Updated code for tracing.
    1.43  - Updated code fo fix bugs.
    1.44  - Minor code tweaks.
    1.45  - Code changes for clarity & faster processing.
    1.46  - Even more assembler optimizations.
    1.47  - Added Arm 32-bit assembler code.
    1.48  - Added Arm 64-bit assembler code.
    1.49  - Optimized Arm 64-bit assembler code.
    1.491 - Minor optimizations.
    1.50  - More optimizations.
    1.51  - Optimizations for AMD 64-bit assembler.
    1.52  - Optimizations for Arm 64-bit assembler.

  Authors:
    Paul Renaud - 2015-2025, 1996-1999, 2001-2003.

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

Unit PcRdFliT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

(***************************************

  Function:  Internal read FLI image.

    This function attempts to read in a
    FLI image from a file and put it in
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

    Function Internal_Read_FLI_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  Internal update FLI image.

    This function attempts to read in
    the changes to an FLI image from a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length.  Image is
    expected to hold the very last FLI
    image that was read in.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Update_FLI_Image( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates alternative assembler code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Implements a few extra features for debugging purposes }
    {$UnDef Debug}
    {$Define noDebug}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ColorBse,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      ImgBaseT,
     {$IfNDef SpeedPascal}
      ImgCoreT,
     {$EndIf}
      ImgSprtT,
      ImagesT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrT,
      PicRdCrC,
      PicFliCr,
      MemLock;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  FLI color.

    This routine reads in the FLI color
    palette and maps it for the system.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function FLI_Color( Var Data; Var Colors: Color_Array_Type; Size: Word; Normal,
                        Transparent: Boolean; Transparent_Color: Byte ): LongInt;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        Color1,
        My_Result: LongInt;
        Color2: Image_Element absolute Color1;
        Count,
        Where,
        Changes,
        Packets,
        Data_Pointer: Word_Type;
        FLI_Color_Packets: Word;
        Red,
        Blue,
        Green: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FLI_Color starting' );
       {$EndIf}
       { Initialize variables }
        Where := 0;
        Packets := 0;
        Data_Pointer := 1;
        Red := 0;
        Blue := 0;
        Green := 0;
        Changes := 0;
        FLI_Color_Packets := 0;
        If Pred( Data_Pointer ) <= Size
          then
            Begin
              FLI_Color_Packets := Get_Word( My_Data[ Data_Pointer ] );
              Inc( Data_Pointer, SizeOf( Word ) );
              If Pred( Data_Pointer ) <= Size
                then
                  My_Result := 0
                else
                  My_Result := Invalid_Structure;
            End
          else
            My_Result := Invalid_Structure;
       { Read in the palette }
        While ( My_Result = 0 ) and ( Packets < FLI_Color_Packets ) do
          Begin
            Inc( Where, My_Data[ Data_Pointer ] );
            Inc( Data_Pointer );
            If Pred( Data_Pointer ) <= Size
              then
                Begin
                  Changes := My_Data[ Data_Pointer ];
                  Inc( Data_Pointer );
                  If Pred( Data_Pointer ) > Size
                    then
                      My_Result := Invalid_Structure;
                End
              else
                My_Result := Invalid_Structure;
            If Changes = 0
              then
                Changes := 256;
            For Count := 1 to Changes do
              If My_Result = 0
                then
                  Begin
                   { Get the red value }
                    Red := My_Data[ Data_Pointer ];
                    Inc( Data_Pointer );
                    If Pred( Data_Pointer ) > Size
                      then
                        My_Result := Invalid_Structure
                      else
                        Begin
                         { Get the green value }
                          Green := My_Data[ Data_Pointer ];
                          Inc( Data_Pointer );
                          If Pred( Data_Pointer ) > Size
                            then
                              My_Result := Invalid_Structure
                            else
                              Begin
                               { Get the blue value }
                                Blue := My_Data[ Data_Pointer ];
                                Inc( Data_Pointer );
                                If Pred( Data_Pointer ) > Size
                                  then
                                    My_Result := Invalid_Structure;
                              End;
                        End;
                   { Adjust the values }
                    If ( My_Result = 0 ) and Normal and ( Red < 64 ) and ( Green < 64 ) and ( Blue < 64 )
                      then
                        Begin
                          Red := Red shl 2;
                          Blue := Blue shl 2;
                          Green := Green shl 2;
                        End;
                   { Map the color }
                    If My_Result = 0
                      then
                        Begin
                          Color1 := Map_Color( Red, Blue, Green, 255 );
                          Colors[ Where ] := Color2;
                          Inc( Where );
                        End;
                  End;
            Inc( Packets );
          End;
       { Set transparent color }
        If ( My_Result = 0 ) and Transparent
          then
            Colors[ Transparent_Color ].Alpha := 0;
       { Set the return code }
        FLI_Color := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'FLI_Color finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Decompress FLI line.

    This routine decompresses only one
    FLI image line form the line buffer
    data.

***************************************)

    Procedure Decompress_FLI_Line( Var Data: Memory_Byte_Type; Var Data_Pointer: Word_Type; Var Line_Buffer;
                                   Line_Buffer_Size: Word_Type; Var Colors: Color_Array_Type );
      Const
        Title = 'Decompress_FLI_Line';
      Var
        Line_Data: DImage_Type absolute Line_Buffer;
        Pixel: Image_Element;
        Count,
        Line_Where: Word_Type;
        Packet_Count,
        Packets_In_Line: Byte;
        Size_Count: ShortInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        Line_Where := 1;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
              For Packet_Count := 1 to Packets_In_Line do
                Begin
                  Size_Count := -ShortInt( Data[ Data_Pointer ] );
                  Inc( Data_Pointer );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            If ( Line_Where + Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := Pred( Line_Buffer_Size - Line_Where );
                            Count := Size_Count;
                            While Count > 0 do
                              Begin
                                Pixel := Colors[ Data[ Data_Pointer ] ];
                                Inc( Data_Pointer );
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End
                        else
                          Begin
                            If ( Line_Where - Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := -Pred( Line_Buffer_Size - Line_Where );
                            Pixel := Colors[ Data[ Data_Pointer ] ];
                            Inc( Data_Pointer );
                            Count := -Size_Count;
                            While Count > 0 do
                              Begin
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End;
                End;
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Line_Where := 1 }
          Mov EAx, 1
          Mov Line_Where, EAx
         { If Line_Where < Line_Buffer_Size then }
          Cmp EAx, Line_Buffer_Size
          JAE !Skip4
         { Packets_In_Line := Data[ Data_Pointer ] }
          Mov EDi, Data_Pointer
          Mov EBx, [ EDi ]
          Mov ESi, Data
          Dec EBx
          Mov Cl, [ ESi + EBx ]
          Mov Packets_In_Line, Cl
         { Inc( Data_Pointer ) }
          Inc dword ptr [ EDi ]
         { For Packet_Count := 1 to Packets_In_Line do }
          Cmp Cl, 0
          JBE !Skip4
          Mov Packet_Count, Cl
          !Repeat5:
         { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
          Mov EDi, Data_Pointer
          Mov EBx, [ EDi ]
          Mov ESi, Data
          Dec EBx
          MovSX EAx, byte ptr [ ESi + EBx ]
          Neg EAx
          Mov Size_Count, Al
         { Inc( Data_Pointer ) }
          Inc dword ptr [ EDi ]
         { If Size_Count <> 0 then }
          Cmp EAx, 0
          JE !Skip9
         { If Size_Count > 0 then }
          JLE !Skip7
         { If ( Line_Where + Size_Count ) > Line_Buffer_Size then }
          Add EAx, Line_Where
          Cmp EAx, Line_Buffer_Size
          JLE !Skip5
         { Size_Count := Pred( Line_Buffer_Size - Line_Where ) }
          Mov EAx, Line_Buffer_Size
          Sub EAx, Line_Where
          Dec EAx
          Mov Size_Count, Al
          !Skip5:
         { Count := Size_Count }
          MovSX ECx, byte ptr Size_Count
         { While Count > 0 do }
          Cmp ECx, 0
          JLE !Skip6
          Mov EDi, Line_Where
          Dec EDi
          !Repeat6:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data_Pointer
          Mov EBx, [ ESi ]
         { Inc( Date_Pointer ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
         { Line_Data[ Line_Where ] := Pixel }
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ); End }
          Loop !Repeat6
          !Skip6:
          Jmp !Skip9
         { else }
          !Skip7:
         { If ( Line_Where - Size_Count ) > Line_Buffer_Size then }
          Mov EBx, Line_Where
          Sub EBx, EAx
          Cmp EBx, Line_Buffer_Size
          JLE !Skip8
         { Size_Count := -Pred( Line_Buffer_Size - Line_Where ) }
          Mov EAx, Line_Buffer_Size
          Sub EAx, Line_Where
          Dec EAx
          Neg EAx
          Mov Size_Count, Al
          !Skip8:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data_Pointer
          Mov EBx, [ ESi ]
         { Inc( Data_Pointer ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
         { Count := -Size_Count }
          MovSX ECx, byte ptr Size_Count
          Mov EAx, [ ESi * 4 + EBx ]
          Neg ECx
         { While Count > 0 do }
          JLE !Skip9
          Mov EDi, Line_Where
          Mov EBx, Line_Buffer
          Dec EDi
          !Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          Mov [ EDi * 4 + EBx ], EAx
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Inc EDi
         { Dec( Count ) }
          Loop !Repeat9
          !Skip9:
          Dec byte ptr Packet_Count
          JG !Repeat5
          !Skip4:
        End;
       {$Else}
        Asm
          PushAD
         { Line_Where := 1 }
          Mov EAx, 1
          Mov Line_Where, EAx
         { If Line_Where < Line_Buffer_Size then }
          Cmp EAx, Line_Buffer_Size
          JAE @Skip4
         { Packets_In_Line := Data[ Data_Pointer ] }
          Mov EDi, Data_Pointer
          Mov EBx, [ EDi ]
          Mov ESi, Data
          Mov Cl, [ ESi + EBx - 1 ]
         { Inc( Data_Pointer ) }
          Inc dword ptr [ EDi ]
          Mov Packets_In_Line, Cl
         { For Packet_Count := 1 to Packets_In_Line do }
          Test Cl, Cl
          JBE @Skip4
          Mov Packet_Count, Cl
          @Repeat5:
         { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
          Mov EDi, Data_Pointer
          Mov ESi, Data
          Mov EBx, [ EDi ]
          MovSX EAx, byte ptr [ ESi + EBx - 1 ]
          Neg EAx
         { Inc( Data_Pointer ) }
          Inc dword ptr [ EDi ]
          Mov Size_Count, Al
         { If Size_Count <> 0 then }
          Test EAx, EAx
          JE @Skip9
         { If Size_Count > 0 then }
          JLE @Skip7
         { If ( Line_Where + Size_Count ) > Line_Buffer_Size then }
          Add EAx, Line_Where
          Mov EBx, Line_Buffer_Size
          Cmp EAx, EBx
          JLE @Skip5
         { Size_Count := Pred( Line_Buffer_Size - Line_Where ) }
          Sub EBx, Line_Where
          Dec EBx
          Mov Size_Count, Bl
          @Skip5:
         { Count := Size_Count }
          MovSX ECx, Size_Count
         { While Count > 0 do }
          Test ECx, ECx
          JLE @Skip6
          Mov EDi, Line_Where
          Dec EDi
          @Repeat6:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data_Pointer
          Mov EBx, [ ESi ]
         { Inc( Date_Pointer ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
         { Line_Data[ Line_Where ] := Pixel }
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ); End }
          Loop @Repeat6
          @Skip6:
          Jmp @Skip9
         { else }
          @Skip7:
         { If ( Line_Where - Size_Count ) > Line_Buffer_Size then }
          Mov EBx, Line_Where
          Sub EBx, EAx
          Cmp EBx, Line_Buffer_Size
          JLE @Skip8
         { Size_Count := -Pred( Line_Buffer_Size - Line_Where ) }
          Mov EAx, Line_Buffer_Size
          Sub EAx, Line_Where
          Dec EAx
          Neg EAx
          Mov Size_Count, Al
          @Skip8:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data_Pointer
          Mov EBx, [ ESi ]
         { Inc( Data_Pointer ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
         { Count := -Size_Count }
          MovSX ECx, Size_Count
          Mov EAx, [ ESi * 4 + EBx ]
          Neg ECx
         { While Count > 0 do }
          JLE @Skip9
          Mov EDi, Line_Where
          Mov EBx, Line_Buffer
          Dec EDi
          @Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          Mov [ EDi * 4 + EBx ], EAx
         { Inc( Line_Where ) }
          Inc Line_Where
          Inc EDi
         { Dec( Count ) }
          Loop @Repeat9
          @Skip9:
          Dec Packet_Count
          JG @Repeat5
          @Skip4:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { Line_Where := 1 }
          Mov EAx, 1
          Mov R8d, Line_Buffer_Size
          Mov R9, Line_Buffer
          Mov R10, Colors
          Mov R11, Data
          Mov R12, Data_Pointer
          Mov Line_Where, EAx
         { If Line_Where < Line_Buffer_Size then }
          Cmp EAx, R8d
          JAE @Skip4
         { Packets_In_Line := Data[ Data_Pointer ] }
          Mov EBx, [ R12 ]
          LEA RBx, [ EBx - 1 ]
          Mov Cl, [ R11 + RBx ]
         { Inc( Data_Pointer ) }
          Inc dword ptr [ R12 ]
          Mov Packets_In_Line, Cl
         { For Packet_Count := 1 to Packets_In_Line do }
          Test Cl, Cl
          JBE @Skip4
          Mov Packet_Count, Cl
          @Repeat5:
         { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
          Mov EBx, [ R12 ]
          LEA RBx, [ EBx - 1 ]
          MovSX EAx, byte ptr [ R11 + RBx ]
          Neg EAx
         { Inc( Data_Pointer ) }
          Inc dword ptr [ R12 ]
          Mov Size_Count, Al
         { If Size_Count <> 0 then }
          Test Ax, Ax
          JE @Skip9
         { If Size_Count > 0 then }
          JLE @Skip7
         { If ( Line_Where + Size_Count ) > Line_Buffer_Size then }
          Add EAx, Line_Where
          Cmp EAx, R8d
          JLE @Skip5
         { Size_Count := Pred( Line_Buffer_Size - Line_Where ) }
          LEA EAx, [ R8d - 1 ]
          Sub EAx, Line_Where
          Mov Size_Count, Al
          @Skip5:
         { Count := Size_Count }
          MovSX RCx, Size_Count
         { While Count > 0 do }
          Test Cx, Cx
          JLE @Skip6
          MovZX RDi, Line_Where
          Dec RDi
          @Repeat6:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov EBx, [ R12 ]
         { Inc( Date_Pointer ) }
          Inc dword ptr [ R12 ]
          LEA RBx, [ EBx - 1 ]
          MovZX RSi, byte ptr [ R11 + RBx ]
         { Line_Data[ Line_Where ] := Pixel }
          Mov EAx, [ RSi * 4 + R10 ]
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ RDi * 4 + R9 ], EAx
          Inc RDi
         { Dec( Count ); End }
          Loop @Repeat6
          @Skip6:
          Jmp @Skip9
         { else }
          @Skip7:
         { If ( Line_Where - Size_Count ) > Line_Buffer_Size then }
          Mov EBx, Line_Where
          Sub EBx, EAx
          Cmp EBx, R8d
          JLE @Skip8
         { Size_Count := -Pred( Line_Buffer_Size - Line_Where ) }
          LEA EAx, [ R8d - 1 ]
          Sub EAx, Line_Where
          Neg EAx
          Mov Size_Count, Al
          @Skip8:
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          Mov EBx, [ R12 ]
         { Inc( Data_Pointer ) }
          Inc dword ptr [ R12 ]
          LEA RBx, [ EBx - 1 ]
          MovZX RSi, byte ptr [ R11 + RBx ]
         { Count := -Size_Count }
          MovSX ECx, Size_Count
          Mov EAx, [ RSi * 4 + R10 ]
          Neg ECx
         { While Count > 0 do }
          JLE @Skip9
          Mov EDi, Line_Where
          LEA RDi, [ EDi - 1 ]
          LEA RDi, [ RDi * 4 + R9 ]
          @Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          StoSD
         { Inc( Line_Where ) }
          Inc Line_Where
         { Dec( Count ) }
          Loop @Repeat9
          @Skip9:
          Dec Packet_Count
          JG @Repeat5
          @Skip4:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12' ];
       {$Else}
       {$IfDef Arm}
        Line_Where := 1;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
             {$IfDef Arm32}
              Asm
               (* For Packet_Count := 1 to Packets_In_Line do *)
                LdR R6, Data
                LdR R7, Line_Buffer
                LdR R8, Line_Where
                Mov R9, #1
                .LRepeat0:
                LdRB R0, Packets_In_Line
                Cmp R9, R0
                BGt .LOut
               (* Size_Count := -ShortInt( Data[ Data_Pointer ] ) *)
                LdR R4, Data_Pointer
                LdR R1, [ R4 ]
                Sub R0, R1, #1
                LdRB R0, [ R6, R0 ]
                RSb R3, R0, #0
                StRB R3, Size_Count
               (* Inc( Data_Pointer ) *)
                Add R1, R1, #1
                StR R1, [ R4 ]
               (* If Size_Count <> 0 then *)
                LdRSB R3, Size_Count
                Cmp R3, #0
                BEq .LDone2
               (* If Size_Count > 0 then *)
                LdR R1, Line_Buffer_Size
                BLE .LSkip
               (* If ( Line_Where + Size_Count ) > Line_Buffer_Size then *)
                Add R0, R3, R8
                Cmp R0, R1
                BLE .LSkip2
               (* Size_Count := Pred( Line_Buffer_Size - Line_Where ) *)
                Sub R0, R1, R8
                Sub R3, R0, #1
                StRB R3, Size_Count
                .LSkip2:
               (* Count := Size_Count *)
               (* While Count > 0 do *)
                Cmp R3, #0
                BLE .LDone2
                LdR R5, Colors
                LdR R1, [ R4 ]
                .LRepeat1:
               (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                Sub R0, R1, #1
                LdRB R0, [ R6, R0 ]
               (* Inc( Data_Pointer ) *)
                Add R1, R1, #1
                LdR R2, [ R5, R0, LSL #2 ]
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub R0, R8, #1
               (* Inc( Line_Where ) *)
                Add R8, R8, #1
                StR R2, [ R7, R0, LSL #2 ]
               (* Dec( Count ) *)
                SubS R3, R3, #1
                BGt .LRepeat1
                StR R1, [ R4 ]
                B .LDone2
               (* Else *)
                .LSkip:
               (* If ( Line_Where - Size_Count ) > Line_Buffer_Size then *)
                Sub R0, R8, R3
                Cmp R0, R1
                BLE .LSkip3
               (* Size_Count := -Pred( Line_Buffer_Size - Line_Where ) *)
                Sub R0, R1, R8
                Sub R0, R0, #1
                RSb R3, R0, #0
                StRB R3, Size_Count
                .LSkip3:
                LdR R5, Colors
               (* Count := -Size_Count *)
               (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                LdR R1, [ R4 ]
                Sub R0, R1, #1
                LdRB R0, [ R6, R0 ]
                LdR R2, [ R5, R0, LSL #2 ]
               (* Inc( Data_Pointer ) *)
                Add R1, R1, #1
                StR R1, [ R4 ]
               (* While Count > 0 do *)
                RSb R3, R3, #0
                LdR R4, Line_Buffer
                Cmp R3, #0
                BLE .LDone2
                .LRepeat2:
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub R0, R8, #1
               (* Inc( Line_Where ) *)
                Add R8, R8, #1
                StR R2, [ R4, R0, LSL #2 ]
               (* Dec( Count ) *)
                SubS R3, R3, #1
                BGt .LRepeat2
                .LDone2:
                Add R9, R9, #1
                B .LRepeat0
                .LOut:
                StR R8, Line_Where
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
             {$Else}
             {$IfDef Arm64}
              Asm
                LdR W4, Line_Buffer_Size
                LdR X5, Colors
                LdR X6, Data
                LdR X7, Line_Buffer
                LdR W8, Line_Where
                Mov W9, #1
                LdRB W10, Packets_In_Line
                LdR X11, Data_Pointer
               (* For Packet_Count := 1 to Packets_In_Line do *)
                .LRepeat0:
                Cmp W9, W10
                B.Gt .LOut
               (* Size_Count := -ShortInt( Data[ Data_Pointer ] ) *)
                LdR W1, [ X11 ]
                Sub W0, W1, #1
                LdRB W0, [ X6, X0 ]
                Neg X3, X0
               (* Inc( Data_Pointer ) *)
                Add W1, W1, #1
                StRB W3, Size_Count
                StR W1, [ X11 ]
               (* If Size_Count <> 0 then *)
                SXtB X3, W3
                Cmp W3, WZR
                B.Eq .LDone2
               (* If Size_Count > 0 then *)
                B.LE .LSkip
               (* If ( Line_Where + Size_Count ) > Line_Buffer_Size then *)
                Add X0, X3, X8
                Cmp X0, X4
                B.LE .LSkip2
               (* Size_Count := Pred( Line_Buffer_Size - Line_Where ) *)
                Sub X0, X4, X8
                Sub X3, X0, #1
                StRB W3, Size_Count
                .LSkip2:
               (* Count := Size_Count *)
               (* While Count > 0 do *)
                Cmp W3, WZR
                B.LE .LDone2
                LdR W1, [ X11 ]
                .LRepeat1:
               (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                Sub X0, X1, #1
                LdRB W0, [ X6, X0 ]
               (* Inc( Data_Pointer ) *)
                Add X1, X1, #1
                LdR W2, [ X5, X0, LSL #2 ]
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub X0, X8, #1
               (* Inc( Line_Where ) *)
                Add X8, X8, #1
                StR W2, [ X7, X0, LSL #2 ]
               (* Dec( Count ) *)
                SubS W3, W3, #1
                B.Gt .LRepeat1
                StR W1, [ X11 ]
                B .LDone2
               (* Else *)
                .LSkip:
               (* If ( Line_Where - Size_Count ) > Line_Buffer_Size then *)
                Sub X0, X8, X3
                Cmp X0, X4
                B.LE .LSkip3
               (* Size_Count := -Pred( Line_Buffer_Size - Line_Where ) *)
                Sub X0, X4, X8
                Sub X0, X0, #1
                Neg X3, X0
                StRB W3, Size_Count
                .LSkip3:
               (* Count := -Size_Count *)
               (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                LdR W1, [ X11 ]
                Sub X0, X1, #1
                LdRB W0, [ X6, X0 ]
                LdR W2, [ X5, X0, LSL #2 ]
               (* Inc( Data_Pointer ) *)
                Add X1, X1, #1
               (* While Count > 0 do *)
                Neg X3, X3
                StR W1, [ X11 ]
                Cmp X3, XZR
                B.LE .LDone2
                .LRepeat2:
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub X0, X8, #1
               (* Inc( Line_Where ) *)
                Add X8, X8, #1
                StR W2, [ X7, X0, LSL #2 ]
               (* Dec( Count ) *)
                SubS W3, W3, #1
                B.Gt .LRepeat2
                .LDone2:
                Add W9, W9, #1
                B .LRepeat0
                .LOut:
                StR W8, Line_Where
              End [ 'X0', 'X1', 'W2', 'X3', 'W4', 'X5', 'X6', 'X7', 'X8', 'W9', 'W10', 'X11' ];
             {$Else}
              Unfinished.
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
            End;
       {$Else}
        Line_Where := 1;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
              For Packet_Count := 1 to Packets_In_Line do
                Begin
                  Size_Count := -ShortInt( Data[ Data_Pointer ] );
                  Inc( Data_Pointer );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            If ( Line_Where + Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := Pred( Line_Buffer_Size - Line_Where );
                            Count := Size_Count;
                            While Count > 0 do
                              Begin
                                Pixel := Colors[ Data[ Data_Pointer ] ];
                                Inc( Data_Pointer );
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End
                        else
                          Begin
                            If ( Line_Where - Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := -Pred( Line_Buffer_Size - Line_Where );
                            Pixel := Colors[ Data[ Data_Pointer ] ];
                            Inc( Data_Pointer );
                            Count := -Size_Count;
                            While Count > 0 do
                              Begin
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End;
                End;
            End;
       {$EndIf} {Arm}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decompress FLI skip line.

    This function decompresses a single
    line of a partial frame update.  It
    returns true if successful, other-
    wise false.

***************************************)

    Function Decompress_FLI_Skip_Line( Var Data: Memory_Byte_Type; Var Where: Word_Type; Var Line_Buffer;
                                       Line_Buffer_Size, Size: Word_Type; Var Colors: Color_Array_Type ): Boolean;
      Const
        Title = 'Decompress_FLI_Skip_Line';
      Var
        Line_Data: DImage_Type absolute Line_Buffer;
        Pixel: Image_Element;
        Line_Where: Word_Type;
        Okay: Boolean;
        Count,
        Size_Count: ShortInt;
        Packet_Count,
        Packets_In_Line: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Line_Where := 1;
        Okay := ( Line_Where < Line_Buffer_Size ) and ( Where <= Size );
        If Okay
          then
            Begin
              Packets_In_Line := Data[ Where ];
              Inc( Where );
              Okay := Pred( Where ) <= Size;
            End;
       {$IfNDef Optimize}
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Inc( Line_Where, Data[ Where ] );
            Inc( Where );
            Okay := Pred( Where ) <= Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size );
                End;
            If Okay
              then
                If Size_Count > 0
                  then
                    Begin
                      If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and ( Pred( Where + Size_Count ) <= Size )
                        then
                          Begin
                            Count := 0;
                            While Count < Size_Count do
                              Begin
                                Pixel := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Inc( Count );
                              End;
                          End
                        else
                          Begin
                            Count := 0;
                            While Okay and ( Count < Size_Count ) do
                              Begin
                                If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size )
                                  then
                                    Begin
                                      Pixel := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel;
                                      Inc( Line_Where );
                                    End
                                  else
                                    Okay := False;
                                Inc( Count );
                              End;
                          End;
                    End
                  else
                    If Size_Count < 0
                      then
                        Begin
                          Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size );
                          If Okay
                            then
                              Begin
                                Pixel := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Count := -Size_Count;
                                While Count > 0 do
                                  Begin
                                    Line_Data[ Line_Where ] := Pixel;
                                    Inc( Line_Where );
                                    Dec( Count );
                                  End;
                              End
                        End;
            If Okay
              then
                Okay := Where <= Size;
            Inc( Packet_Count );
          End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Packet_Count := 0 }
          Mov byte ptr Packet_Count, 0
         { While Okay and ( Packet_Count < Packets_In_Line ) do }
          Cmp Okay, 0
          JE !Skip2
          !Repeat5:
          Mov Al, Packet_Count
          Cmp Al, Packets_In_Line
          JAE !Skip2
         { Inc( Line_Where, Data[ Where ] ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Mov EDi, Data
          Dec EBx
          MovZX EAx, byte ptr [ EDi + EBx ]
          Add Line_Where, EAx
         { Okay := Where <= Size }
          Mov EAx, Size
          Cmp [ ESi ], EAx
          JLE !Skip3
          Mov Okay, 0
          Jmp !Skip2
          !Skip3:
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
         { If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
          Mov EBx, [ ESi ]
         { Inc Where }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          Mov Al, [ ESi + EBx ]
          Mov Size_Count, Al
         { Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) }
          Mov EAx, Line_Where
          Mov Okay, 0
          Cmp EAx, Line_Buffer_Size
          JGE !Skip2
          Cmp EBx, Size
          JG !Skip2
          Mov Okay, 1
         { If Okay then }
         { If Size_Count > 0 then }
          MovSX ECx, byte ptr Size_Count
          Cmp ECx, 0
          JLE !Skip4
         { If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and ( Pred( Where + Size_Count ) <= Size ) then }
          Mov EAx, Line_Where
          Add EAx, ECx
          Dec EAx
          Cmp EAx, Line_Buffer_Size
          JG !Skip5
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Add EBx, ECx
          Dec EBx
          Cmp EBx, Size
          JG !Skip5
         { Count := Size_Count }
         { While Count > 0 do }
          Cmp ECx, 0
          JLE !Skip9
          Mov EDi, Line_Where
          Dec EDi
          !Repeat6:
         { Pixel := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
         { Line_Data[ Line_Where ] := Pixel }
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ); End }
          Loop !Repeat6
          Jmp !Skip9
         { else }
          !Skip5:
         { Count := Size_Count }
         { While ( Count > 0 ) and Okay do }
          Cmp ECx, 0
          JLE !Skip9
          !Repeat7:
         { If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size ) then }
          Mov EDi, Line_Where
          Cmp EDi, Line_Buffer_Size
          JG !Skip7
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Cmp EBx, Size
          JG !Skip7
         { Pixel := Colors[ Data[ Where ] ] }
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Dec EBx
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel }
          Mov EBx, Line_Buffer
          Dec EDi
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
         { Dec( Count ) }
          Loop !Repeat7
          Jmp !Skip9
         { else }
          !Skip7:
         { Okay := False }
          Mov Okay, 0
          Jmp !Skip2
         { else }
          !Skip4:
         { If Size_Count < 0 then }
          Cmp ECx, 0
          JGE !Skip9
         { Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) }
          Mov EAx, Line_Where
          Mov Okay, 0
          Sub EAx, ECx
          Mov ESi, Where
          Dec EAx
          Mov EBx, [ ESi ]
          Cmp EAx, Line_Buffer_Size
          JG !Skip2
          Cmp EBx, Size
          JG !Skip2
          Mov Okay, 1
         { If Okay then }
         { Pixel := Colors[ Data[ Where ] ] }
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
         { Count := -Size_Count }
          Mov EAx, [ ESi * 4 + EBx ]
          Neg ECx
         { While Count > 0 do }
          JLE !Skip9
          Mov EDi, Line_Where
          Mov EBx, Line_Buffer
          Dec EDi
          !Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          Mov [ EDi * 4 + EBx ], EAx
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Inc EDi
         { Dec( Count ) }
          Loop !Repeat9
          !Skip9:
         { If Okay then }
          Cmp Okay, 0
          JE !Skip2
         { Okay := Where <= Size }
          Mov ESi, Where
          Mov EAx, Size
          Cmp [ ESi ], EAx
          JLE !Skip10
          Mov Okay, 0
          Jmp !Skip2
          !Skip10:
         { Inc( Packet_Count ) }
          Inc byte ptr Packet_Count
          Jmp !Repeat5
          !Skip2:
        End;
       {$Else}
        Asm
          PushAD
         { Packet_Count := 0 }
          Mov Packet_Count, 0
         { While Okay and ( Packet_Count < Packets_In_Line ) do }
          Cmp Okay, False
          JE @Skip2
          @Repeat5:
          Mov Al, Packet_Count
          Cmp Al, Packets_In_Line
          JAE @Skip2
         { Inc( Line_Where, Data[ Where ] ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Mov EDi, Data
          Dec EBx
          MovZX EAx, byte ptr [ EDi + EBx ]
          Add Line_Where, EAx
         { Okay := Where <= Size }
          Mov EAx, Size
          Cmp [ ESi ], EAx
          SetLE Okay
          JNLE @Skip2
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
         { If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
          Mov EBx, [ ESi ]
         { Inc Where }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovSX ECx, byte ptr [ ESi + EBx - 1 ]
          Mov Size_Count, Cl
         { Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) }
          Mov EAx, Line_Where
          Mov Okay, False
          Cmp EAx, Line_Buffer_Size
          JGE @Skip2
          Cmp EBx, Size
          JG @Skip2
          Mov Okay, True
         { If Okay then }
         { If Size_Count > 0 then }
          Test ECx, ECx
          JLE @Skip4
         { If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and ( Pred( Where + Size_Count ) <= Size ) then }
          Mov EAx, Line_Where
          LEA EAx, [ EAx + ECx - 1 ]
          Cmp EAx, Line_Buffer_Size
          JG @Skip5
          Mov ESi, Where
          Mov EBx, [ ESi ]
          LEA EBx, [ EBx + ECx - 1 ]
          Cmp EBx, Size
          JG @Skip5
         { Count := Size_Count }
         { While Count > 0 do }
          Test ECx, ECx
          JLE @Skip9
          Mov EDi, Line_Where
          Dec EDi
          @Repeat6:
         { Pixel := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
         { Line_Data[ Line_Where ] := Pixel }
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ); End }
          Loop @Repeat6
          Jmp @Skip9
         { else }
          @Skip5:
         { Count := Size_Count }
         { While ( Count > 0 ) and Okay do }
          Test ECx, ECx
          JLE @Skip9
          @Repeat7:
         { If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size ) then }
          Mov EDi, Line_Where
          Cmp EDi, Line_Buffer_Size
          JG @Skip7
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Cmp EBx, Size
          JG @Skip7
         { Pixel := Colors[ Data[ Where ] ] }
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel }
          Mov EBx, Line_Buffer
          Dec EDi
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
         { Dec( Count ) }
          Loop @Repeat7
          Jmp @Skip9
         { else }
          @Skip7:
         { Okay := False }
          Mov Okay, False
          Jmp @Skip2
         { else }
          @Skip4:
         { If Size_Count < 0 then }
          Test ECx, ECx
          JGE @Skip9
         { Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) }
          Mov EAx, Line_Where
          Mov Okay, False
          Sub EAx, ECx
          Mov ESi, Where
          Dec EAx
          Mov EBx, [ ESi ]
          Cmp EAx, Line_Buffer_Size
          JG @Skip2
          Cmp EBx, Size
          JG @Skip2
          Mov Okay, True
         { If Okay then }
         { Pixel := Colors[ Data[ Where ] ] }
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
         { Count := -Size_Count }
          Mov EAx, [ ESi * 4 + EBx ]
          Neg ECx
         { While Count > 0 do }
          JLE @Skip9
          Mov EDi, Line_Where
          Mov EBx, Line_Buffer
          Dec EDi
          @Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          Mov [ EDi * 4 + EBx ], EAx
         { Inc( Line_Where ) }
          Inc Line_Where
          Inc EDi
         { Dec( Count ) }
          Loop @Repeat9
          @Skip9:
         { If Okay then }
          Cmp Okay, False
          JE @Skip2
         { Okay := Where <= Size }
          Mov ESi, Where
          Mov EAx, Size
          Cmp [ ESi ], EAx
          JLE @Skip10
          Mov Okay, False
          Jmp @Skip2
          @Skip10:
         { Inc( Packet_Count ) }
          Inc Packet_Count
          Jmp @Repeat5
          @Skip2:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { Packet_Count := 0 }
          Mov Packet_Count, 0
          Mov R8, Data
          Mov R9, Colors
          Mov R10d, Line_Buffer_Size
          Mov R11, Where
         { While Okay and ( Packet_Count < Packets_In_Line ) do }
          @Main_Loop:
          Cmp Okay, False
          JE @All_Done
          Mov Al, Packet_Count
          Cmp Al, Packets_In_Line
          JAE @All_Done
         { Inc( Line_Where, Data[ Where ] ) }
          Mov EBx, [ R11 ]
          LEA RBx, [ EBx ]
         { Inc( Where ) }
          Inc dword ptr [ R11 ]
          MovZX EAx, byte ptr [ R8 + RBx - 1 ]
         { Okay := Pred( Where ) <= Size }
          Mov EDx, [ R11 ]
          Add Line_Where, EAx
          Dec EDx
          Cmp EDx, Size
          SetLE Okay
         { If Okay then }
          JNLE @Over2
         { Size_Count := ShortInt( Data[ Where ] ) }
          MovSXD RBx, dword ptr [ R11 ]
         { Inc( Where ) }
          Inc dword ptr [ R11 ]
          Mov Dl, [ R8 + RBx - 1 ]
         { Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) }
          Mov Okay, False
          Mov EAx, Line_Where
          Mov Size_Count, Dl
          Cmp EAx, R10d
          JNL @Over2
          Mov EBx, [ R11 ]
          Dec EBx
          Cmp EBx, Size
          JNLE @Over2
          Mov Okay, True
          @Over2:
          Mov RDi, Line_Buffer
          MovZX RBx, Line_Where
          LEA RDi, [ RDi + RBx * 4 - 4 ]
         { If Okay then }
          Cmp Okay, False
          JE @Over8
         { If Size_Count > 0 then }
          Cmp Size_Count, 0
          JNG @Part3
         { If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and ( Pred( Where + Size_Count ) <= Size ) then }
          MovSX EBx, Size_Count
          Mov EAx, Line_Where
          Mov EDx, [ R11 ]
          LEA EAx, [ EAx + EBx - 1 ]
          LEA EDx, [ EDx + EBx - 1 ]
          Cmp EAx, R10d
          JNLE @Part2
          Cmp EDx, Size
          JNLE @Part2
         { Count := 0 }
          XOr RCx, RCx
         { While Count < Size_Count do }
          @While_Loop1:
          Cmp Cl, Size_Count
          JNL @Done2
         { Pixel := Colors[ Data[ Where ] ] }
          Mov EBx, [ R11 ]
         { Inc( Where ) }
          Inc dword ptr [ R11 ]
          LEA RBx, [ EBx - 1 ]
          MovZX RSi, byte ptr [ R8 + RBx ]
          Mov EAx, [ RSi * 4 + R9 ]
         { Line_Data[ Line_Where ] := Pixel }
          StoSD
         { Inc( Line_Where ) }
          Inc Line_Where
         { Inc( Count ) }
          Inc Cl
          Jmp @While_Loop1
         {Else}
          @Part2:
         { Count := 0 }
          XOr RCx, RCx
         { While Okay and ( Count < Size_Count ) do }
          Cmp Okay, False
          JE @Done2
          @While_Loop2:
          Cmp Cl, Size_Count
          JNL @Done2
         { If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size ) then }
          Mov EAx, Line_Where
          Mov EBx, [ R11 ]
          Cmp EAx, R10d
          JNLE @Over1
          Cmp EBx, Size
          JNLE @Over1
         { Pixel := Colors[ Data[ Where ] ] }
         { Inc( Where ) }
          LEA RBx, [ EBx - 1 ]
          Inc dword ptr [ R11 ]
          MovZX RSi, byte ptr [ R8 + RBx ]
          Mov EAx, [ RSi * 4 + R9 ]
         { Line_Data[ Line_Where ] := Pixel }
          StoSD
         { Inc( Line_Where ) }
          Inc Line_Where
          Jmp @Done3
         { else Okay := False }
          @Over1:
          Mov Okay, False
          Jmp @Done2
          @Done3:
         { Inc( Count ) }
          Inc Cl
          Jmp @While_Loop2
          @Done2:
          Jmp @Over8
         { else }
          @Part3:
         { If Size_Count < 0 then }
          Cmp Size_Count, 0
          JGE @Over8
         { Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) }
          MovSX EBx, Size_Count
          Mov EAx, Line_Where
          Mov Okay, False
          Sub EAx, EBx
          Dec EAx
          Mov EDx, dword ptr [ R11 ]
          Cmp EAx, R10d
          JNLE @Over9
          Cmp EDx, Size
          JNLE @Over9
          Mov Okay, True
          @Over9:
         { If Okay then }
          Cmp Okay, False
          JE @Over8
         { Pixel := Colors[ Data[ Where ] ] }
          Mov EBx, [ R11 ]
         { Inc( Where ) }
          Inc dword ptr [ R11 ]
          LEA RBx, [ EBx - 1 ]
         { Count := -Size_Count }
          Mov Cl, Size_Count
          MovZX RSi, byte ptr [ R8 + RBx ]
          Neg Cl
          Mov EAx, [ RSi * 4 + R9 ]
         { While Count > 0 do }
          Test Cl, Cl
          JNG @Over8
          @Repeat9:
         { Line_Data[ Line_Where ] := Pixel }
          StoSD
         { Inc( Line_Where ) }
          Inc Line_Where
         { Dec( Count ) }
          Dec Cl
          JG @Repeat9
          @Over8:
         { If Okay then }
          Cmp Okay, False
          JE @Over4
         { Okay := Where <= Size }
          Mov EAx, dword ptr [ R11 ]
          Cmp EAx, Size
          SetLE Okay
          @Over4:
         { Inc( Packet_Count ) }
          Inc Packet_Count
          Jmp @Main_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Arm}
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
           {$IfDef Arm32}
            Asm
             (* Line_Where := Line_Where + Data[ Where ] *)
              LdR R4, Where
              LdR R6, Data
              LdR R3, [ R4 ]
              LdR R2, Line_Where
              Sub R1, R3, #1
              LdRB R0, [ R6, R1 ]
              Add R2, R2, R0
             (* Inc( Where ) *)
              Add R3, R3, #1
              StR R2, Line_Where
              StR R3, [ R4 ]
             (* Okay := Pred( Where ) <= Size *)
              LdR R1, Size
              Sub R0, R3, #1
              Cmp R0, R1
              MovLE R0, True
              MovGt R0, False
              StRB R0, Okay
             (* If Okay then *)
              BGt .LOver1
             (* Size_Count := ShortInt( Data[ Where ] ) *)
              Sub R1, R3, #1
              LdRSB R8, [ R6, R1 ]
              StRB R8, Size_Count
             (* Inc( Where ) *)
              Add R3, R3, #1
             (* Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) *)
              LdR R6, Line_Buffer_Size
              StR R3, [ R4 ]
              Cmp R2, R6
              MovLt R0, True
              MovGE R0, False
              BGE .LOver2
              LdR R2, Size
              Sub R3, R3, #1
              Cmp R3, R2
              MovGt R0, False
              .LOver2:
              StRB R0, Okay
              .LOver1:
            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R6', 'R8' ];
           {$Else}
           {$IfDef Arm64}
            Asm
             (* Line_Where := Line_Where + Data[ Where ] *)
              LdR X4, Where
              LdR X6, Data
              LdR W3, [ X4 ]
              LdR W2, Line_Where
              Sub X1, X3, #1
              LdRB W0, [ X6, X1 ]
              Add W2, W2, W0
             (* Inc( Where ) *)
              Add W3, W3, #1
              StR W2, Line_Where
              StR W3, [ X4 ]
             (* Okay := Pred( Where ) <= Size *)
              LdR W1, Size
              Sub W0, W3, #1
              Cmp W0, W1
              CSet W0, LE
              StRB W0, Okay
             (* If Okay then *)
              B.Gt .LOver1
             (* Size_Count := ShortInt( Data[ Where ] ) *)
              Sub X1, X3, #1
              LdRSB W5, [ X6, X1 ]
             (* Inc( Where ) *)
              Add X3, X3, #1
              StRB W5, Size_Count
             (* Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) *)
              LdR W6, Line_Buffer_Size
              StR W3, [ X4 ]
              Cmp X2, X6
              CSet W0, Lt
              B.GE .LOver2
              LdR W2, Size
              Sub X3, X3, #1
              Cmp X3, X2
              B.LE .LOver2
              Mov W0, False
              .LOver2:
              StRB W0, Okay
              .LOver1:
            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6' ];
           {$Else}
            Unfinished.
           {$EndIf} {Arm64}
           {$EndIf} {Arm63}
            If Okay
              then
                If Size_Count > 0
                  then
                    Begin
                      If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and
                         ( Pred( Where + Size_Count ) <= Size )
                        then
                          Begin
                           {$IfDef Arm32}
                            Asm
                             (* Count := 0 *)
                              Mov R3, #0
                             (* While Count < Size_Count do *)
                              LdR R4, Where
                              LdR R5, Colors
                              LdR R6, Data
                              LdR R7, Line_Buffer
                              LdRSB R8, Size_Count
                              LdR R9, Line_Where
                              LdR R2, [ R4 ]
                              .LRepeat:
                              Cmp R3, R8
                              BGE .LOut
                             (* Pixel := Colors[ Data[ Where ] ] *)
                              Sub R1, R2, #1
                              LdRB R0, [ R6, R1 ]
                             (* Inc( Where ) *)
                              Add R2, R2, #1
                              LdR R0, [ R5, R0, LSL #2 ]
                             (* Line_Data[ Line_Where ] := Pixel *)
                              Sub R1, R9, #1
                             (* Inc( Line_Where ) *)
                              Add R9, R9, #1
                              StR R0, [ R7, R1, LSL #2 ]
                             (* Inc( Count ) *)
                              Add R3, R3, #1
                              B .LRepeat
                              .LOut:
                              StR R2, [ R4 ]
                              StR R9, Line_Where
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* Count := 0 *)
                              Mov W3, #0
                             (* While Count < Size_Count do *)
                              LdR X4, Where
                              LdR X5, Colors
                              LdR X6, Data
                              LdR X7, Line_Buffer
                              LdRSB W8, Size_Count
                              LdR W9, Line_Where
                              LdR W2, [ X4 ]
                              .LRepeat:
                              Cmp W3, W8
                              B.GE .LOut
                             (* Pixel := Colors[ Data[ Where ] ] *)
                              Sub X1, X2, #1
                              LdRB W0, [ X6, X1 ]
                             (* Inc( Where ) *)
                              Add W2, W2, #1
                              LdR W0, [ X5, X0, LSL #2 ]
                             (* Line_Data[ Line_Where ] := Pixel *)
                              Sub X1, X9, #1
                             (* Inc( Line_Where ) *)
                              Add W9, W9, #1
                              StR W0, [ X7, X1, LSL #2 ]
                             (* Inc( Count ) *)
                              Add W3, W3, #1
                              B .LRepeat
                              .LOut:
                              StR W2, [ X4 ]
                              StR W9, Line_Where
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
                           {$Else}
                            Unfinished.
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                          End
                        else
                          Begin
                            Count := 0;
                            While Okay and ( Count < Size_Count ) do
                              Begin
                                If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size )
                                  then
                                    Begin
                                     {$IfDef Arm32}
                                      Asm
                                        LdR R2, Line_Where
                                        LdR R4, Where
                                        LdR R5, Colors
                                        LdR R6, Data
                                        LdR R1, [ R4 ]
                                        LdR R7, Line_Buffer
                                       (* Pixel := Colors[ Data[ Where ] ] *)
                                        Sub R0, R1, #1
                                        LdRB R0, [ R6, R0 ]
                                       (* Inc( Where ) *)
                                        Add R1, R1, #1
                                        LdR R0, [ R5, R0, LSL #2 ]
                                       (* Line_Data[ Line_Where ] := Pixel *)
                                        Sub R3, R2, #1
                                       (* Inc( Line_Where ) *)
                                        Add R2, R2, #1
                                        StR R0, [ R7, R3, LSL #2 ]
                                        StR R1, [ R4 ]
                                        StR R2, Line_Where
                                      End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                     {$Else}
                                     {$IfDef Arm64}
                                      Asm
                                        LdR W2, Line_Where
                                        LdR X4, Where
                                        LdR X5, Colors
                                        LdR X6, Data
                                        LdR W1, [ X4 ]
                                        LdR X7, Line_Buffer
                                       (* Pixel := Colors[ Data[ Where ] ] *)
                                        Sub X0, X1, #1
                                        LdRB W0, [ X6, X0 ]
                                       (* Inc( Where ) *)
                                        Add W1, W1, #1
                                        LdR W0, [ X5, X0, LSL #2 ]
                                       (* Line_Data[ Line_Where ] := Pixel *)
                                        Sub X3, X2, #1
                                       (* Inc( Line_Where ) *)
                                        Add X2, X2, #1
                                        StR W0, [ X7, X3, LSL #2 ]
                                        StR W1, [ X4 ]
                                        StR W2, Line_Where
                                      End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
                                     {$Else}
                                      Unfinished.
                                     {$EndIf} {Arm64}
                                     {$EndIf} {Arm32}
                                    End
                                  else
                                    Okay := False;
                                Inc( Count );
                              End;
                          End;
                    End
                  else
                    Begin
                     {$IfDef Arm32}
                      Asm
                       (* If Size_Count < 0 then *)
                        LdRSB R2, Size_Count
                        Cmp R2, #0
                        BGE .LDone
                       (* Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) *)
                        LdR R1, Line_Where
                        LdR R3, Line_Buffer_Size
                        Sub R1, R1, R2
                        Sub R1, R1, #1
                        Cmp R1, R3
                        MovLE R0, True
                        MovGt R0, False
                        BGt .LOver1
                        LdR R4, Where
                        LdR R1, Size
                        LdR R2, [ R4 ]
                        Cmp R2, R1
                        MovGt R0, False
                        .LOver1:
                        StRB R0, Okay
                       (* If Okay then *)
                        Cmp R0, #0
                        BEq .LDone
                       (* Pixel := Colors[ Data[ Where ] ] *)
                        LdR R5, Colors
                        LdR R6, Data
                        LdR R1, [ R4 ]
                        Sub R1, R1, #1
                        LdRB R0, [ R6, R1 ]
                       (* Inc( Where ) *)
                        Add R1, R1, #2
                        LdR R2, [ R5, R0, LSL #2 ]
                       (* Count := -Size_Count *)
                        LdRSB R3, Size_Count
                        StR R1, [ R4 ]
                       (* While Count > 0 do *)
                        RSb R3, R3, #0
                        LdR R4, Line_Buffer
                        Cmp R3, #0
                        BLE .LDone
                        LdR R5, Line_Where
                        .LRepeat:
                       (* Line_Data[ Line_Where ] := Pixel *)
                        Sub R1, R5, #1
                        StR R2, [ R4, R1, LSL #2 ]
                       (* Inc( Line_Where ) *)
                        Add R5, R5, #1
                       (* Dec( Count ) *)
                        SubS R3, R3, #1
                        BGt .LRepeat
                        StR R5, Line_Where
                        .LDone:
                      End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                     {$Else}
                     {$IfDef Arm64}
                      Asm
                        LdRSB X7, Size_Count
                        LdR W8, Line_Where
                       (* If Size_Count < 0 then *)
                        Cmp X7, XZR
                        B.GE .LDone
                       (* Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) *)
                        LdR W3, Line_Buffer_Size
                        Sub X1, X8, X7
                        Sub X1, X1, #1
                        Cmp X1, X3
                        CSet X0, LE
                        B.Gt .LOver1
                        LdR X4, Where
                        LdR W1, Size
                        LdR W2, [ X4 ]
                        Cmp X2, X1
                        B.LE .LOver1
                        Mov W0, False
                        .LOver1:
                        StRB W0, Okay
                       (* If Okay then *)
                        CBZ W0, .LDone
                       (* Pixel := Colors[ Data[ Where ] ] *)
                        LdR X5, Colors
                        LdR X6, Data
                        LdR W1, [ X4 ]
                        Sub X1, X1, #1
                        LdRB W0, [ X6, X1 ]
                       (* Inc( Where ) *)
                        Add X1, X1, #2
                        LdR W2, [ X5, X0, LSL #2 ]
                       (* Count := -Size_Count *)
                        StR W1, [ X4 ]
                       (* While Count > 0 do *)
                        Neg X3, X7
                        LdR X4, Line_Buffer
                        Cmp X3, XZR
                        B.LE .LDone
                        .LRepeat:
                       (* Line_Data[ Line_Where ] := Pixel *)
                        Sub X1, X8, #1
                       (* Inc( Line_Where ) *)
                        Add W8, W8, #1
                        StR W2, [ X4, X1, LSL #2 ]
                       (* Dec( Count ) *)
                        SubS X3, X3, #1
                        B.Gt .LRepeat
                        StR W8, Line_Where
                        .LDone:
                      End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'W8' ];
                     {$Else}
                      Unfinished.
                     {$EndIf} {Arm64}
                     {$EndIf} {Arm32}
                    End;
            If Okay
              then
                Okay := Where <= Size;
            Inc( Packet_Count );
          End;
       {$Else}
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Pred( Where ) <= Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size );
                End;
            If Okay
              then
                If Size_Count > 0
                  then
                    Begin
                      If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and ( Pred( Where + Size_Count ) <= Size )
                        then
                          Begin
                            Count := 0;
                            While Count < Size_Count do
                              Begin
                                Pixel := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Line_Data[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Inc( Count );
                              End;
                          End
                        else
                          Begin
                            Count := 0;
                            While Okay and ( Count < Size_Count ) do
                              Begin
                                If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size )
                                  then
                                    Begin
                                      Pixel := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel;
                                      Inc( Line_Where );
                                    End
                                  else
                                    Okay := False;
                                Inc( Count );
                              End;
                          End;
                    End
                  else
                    If Size_Count < 0
                      then
                        Begin
                          Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size );
                          If Okay
                            then
                              Begin
                                Pixel := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Count := -Size_Count;
                                While Count > 0 do
                                  Begin
                                    Line_Data[ Line_Where ] := Pixel;
                                    Inc( Line_Where );
                                    Dec( Count );
                                  End;
                              End
                        End;
            If Okay
              then
                Okay := Where <= Size;
            Inc( Packet_Count );
          End;
       {$EndIf} {Arm}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       { Set the return value }
        Decompress_FLI_Skip_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Word decompress FLI line.

    This procedure decompresses a
    single line of a frame update.

***************************************)

    Procedure Word_Decompress_FLI_Line( Var Data: Memory_Byte_Type; Var Where: LongInt; Var Line_Buffer;
                                        Line_Buffer_Size: LongInt; Var Colors: Color_Array_Type );
      Const
        Title = 'Word_Decompress_FLI_Line';
      Var
        Line_Data: DImage_Type absolute Line_Buffer;
        Hold,
        Count,
        Line_Where: LongInt;
        Pixel1,
        Pixel2: Image_Element;
        Packet_Count,
       {$IfDef Delphi}
        Packets_In_Line: SmallInt;
       {$Else}
        Packets_In_Line: Integer;
       {$EndIf} {Delphi}
        Stuff: Word;
        Last_Byte: Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Line_Where := 1;
        Okay := Line_Where < Line_Buffer_Size;
        Packets_In_Line := $FF;
        Last_Byte := 0;
       {$IfNDef Optimize}
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; {case}
        Until Packets_In_Line <> $FF;
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            Hold := LongInt( Size_Count * 2 );
                            If ( Line_Where + Hold ) <= Line_Buffer_Size
                              then
                                Begin
                                  Count := Hold;
                                  While Count > 0 do
                                    Begin
                                      Pixel1 := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Dec( Count )
                                    End;
                                End
                              else
                                Begin
                                  Count := Hold;
                                  While Okay and ( Count > 0 ) do
                                    Begin
                                      Pixel1 := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Okay := Line_Where < Line_Buffer_Size;
                                      Dec( Count );
                                    End;
                                End;
                          End
                        else
                          Begin
                            Hold := LongInt( -Size_Count * 2 );
                            Okay := ( Line_Where + Hold ) <= Line_Buffer_Size;
                            If Okay
                              then
                                Begin
                                  Pixel1 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Pixel2 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Count := Hold;
                                  While Count > 0 do
                                    Begin
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Line_Data[ Line_Where ] := Pixel2;
                                      Inc( Line_Where );
                                      Dec( Count, 2 );
                                    End;
                                End;
                          End;
                End;
            Inc( Packet_Count );
          End;
        If Okay and ( Last_Byte <> 0 )
          then
            Begin
              Line_Data[ Line_Where ] := Colors[ Last_Byte ];
              Inc( Line_Where );
            End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
         { Repeat }
          !Small_Repeat:
         { Stuff := Get_Word( Data[ Where ] ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where, SizeOf( Word ) ) }
          Add dword ptr [ ESi ], 2
          Dec EBx
          Mov ESi, Data
          Mov Ax, [ ESi + EBx ]
          Mov Stuff, Ax
         { Case Stuff and $C000 of }
          And Ax, $C000
         { 0: Packets_In_Line := Integer( Stuff ) }
          Test Ax, Ax
          JNZ !Over1
          Mov Ax, Stuff
          Mov Packets_In_Line, Ax
          Jmp !Over2
          !Over1:
         { $8000: Last_Byte := Stuff and $FF }
          Cmp Ax, $8000
          JNE !Over2
          Mov Ax, Stuff
          Mov Last_Byte, Al
         { End case }
          !Over2:
         { Until Packets_In_Line <> $FF }
          Cmp Packets_In_Line, $FF
          JE !Small_Repeat
         { Packet_Count := Packets_In_Line }
          Mov Ax, Packets_In_Line
         { While Okay and ( Packet_Count > 0 ) do }
          Test Ax, Ax
          Mov Packet_Count, Ax
          JLE !Skip10
          Cmp Okay, 0
          JE !Skip11
          !Repeat1:
          Mov EDi, Line_Where
         { Line_Where := Line_Where + Data[ Where ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZx EAx, byte ptr [ ESi + EBx ]
          Add EDi, EAx
         { Okay := Line_Where < Line_Buffer_Size }
          Mov Line_Where, EDi
          Cmp EDi, Line_Buffer_Size
          JL !Skip3
          Mov Okay, 0
          Jmp !Skip11
          !Skip3:
         { If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
          Mov ESi, Where
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Inc EBx
          MovSx ECx, byte ptr [ ESi + EBx ]
         { If Size_Count <> 0 then }
          Test ECx, ECx
          JZ !Skip9
         { If Size_Count > 0 then }
          JL !Skip4
         { Hold := Size_Count * 2 }
          SAL ECx, 1
         { If ( Line_Where + Hold ) <= Line_Buffer_Size then }
          Mov EAx, ECx
          Add EAx, EDi
          Cmp EAx, Line_Buffer_Size
          JG !Skip1
         { Count := Hold }
         { While Count > 0 do }
          Test ECx, ECx
          JLE !Skip9
          Dec EDi
          !Repeat4:
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ) }
          Loop !Repeat4
          Jmp !Skip9
         { else }
          !Skip1:
         { Count := Hold }
         { While Okay and ( Count > 0 ) do }
          Test ECx, ECx
          JLE !Skip9
          Dec EDi
          !Repeat5:
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EAx, Line_Buffer_Size
          Inc EDi
          Cmp Line_Where, EAx
          JL !Skip2
          Mov Okay, 0
          Jmp !Skip11
          !Skip2:
         { Dec( Count ) }
          Loop !Repeat5
          Jmp !Skip9
         { else }
          !Skip4:
         { Hold := -Size_Count * 2 }
          Neg ECx
          SAL ECx, 1
         { Okay := ( Line_Where + Hold ) <= Line_Buffer_Size }
          Mov EAx, EDi
          Add EAx, ECx
          Cmp EAx, Line_Buffer_Size
          JLE !Skip8
          Mov Okay, 0
          Jmp !Skip11
          !Skip8:
         { If Okay then }
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Pixel2 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZX ESi, byte ptr [ ESi + EBx ]
          Mov EBx, Colors
          Dec EDi
          Mov EDx, [ ESi * 4 + EBx ]
         { Count := Hold }
         { While Count > 0 do }
          Mov EBx, Line_Buffer
          !Repeat9:
          Test ECx, ECx
          JLE !Skip9
         { Line_Data[ Line_Where ] := Pixel1 }
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Line_Data[ Line_Where ] := Pixel2 }
         { Inc( Line_Where ) }
          Inc dword ptr Line_Where
          Mov [ EDi * 4 + EBx ], EDx
          Inc EDi
         { Dec( Count, 2 ) }
          Sub ECx, 2
          Jmp !Repeat9
          !Skip9:
         { Dec( Packet_Count ) }
          Dec word ptr Packet_Count
          JG !Repeat1
          !Skip10:
         { If Okay and ( Last_Byte <> 0 ) then }
          Cmp Okay, 0
          JE !Skip11
          Cmp byte ptr Last_Byte, 0
          JE !Skip11
         { Pixel1 := Colors[ Last_Byte ] }
          MovZX ESi, byte ptr Last_Byte
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EDi, Line_Where
          Mov EBx, Colors
          Dec EDi
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
          Mov [ EDi * 4 + EBx ], EAx
          !Skip11:
        End;
       {$Else}
        Asm
          PushAD
         { Repeat }
          @Small_Repeat:
         { Stuff := Get_Word( Data[ Where ] ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where, SizeOf( Word ) ) }
          Add dword ptr [ ESi ], 2
          Mov ESi, Data
          Mov Ax, [ ESi + EBx - 1 ]
          Mov Stuff, Ax
         { Case Stuff and $C000 of }
          And Ax, $C000
         { 0: Packets_In_Line := Integer( Stuff ) }
          Test Ax, Ax
          JNZ @Over1
          Mov Ax, Stuff
          Mov Packets_In_Line, Ax
          Jmp @Over2
          @Over1:
         { $8000: Last_Byte := Stuff and $FF }
          Cmp Ax, $8000
          JNE @Over2
          Mov Ax, Stuff
          Mov Last_Byte, Al
         { End case }
          @Over2:
         { Until Packets_In_Line <> $FF }
          Cmp Packets_In_Line, $FF
          JE @Small_Repeat
         { Packet_Count := Packets_In_Line }
          Mov Ax, Packets_In_Line
         { While Okay and ( Packet_Count > 0 ) do }
          Test Ax, Ax
          Mov Packet_Count, Ax
          JLE @Skip10
          Cmp Okay, False
          JE @Skip11
          @Repeat1:
         { Line_Where := Line_Where + Data[ Where ] }
          Mov ESi, Where
          Mov EDi, Line_Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Dec EBx
          MovZx EAx, byte ptr [ ESi + EBx ]
          Add EDi, EAx
         { Okay := Line_Where < Line_Buffer_Size }
          Mov Line_Where, EDi
          Cmp EDi, Line_Buffer_Size
          JL @Skip3
          Mov Okay, False
          Jmp @Skip11
          @Skip3:
         { If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
          Mov ESi, Where
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovSx ECx, byte ptr [ ESi + EBx + 1 ]
         { If Size_Count <> 0 then }
          Test ECx, ECx
          JZ @Skip9
         { If Size_Count > 0 then }
          JL @Skip4
         { Hold := Size_Count * 2 }
          SAL ECx, 1
         { If ( Line_Where + Hold ) <= Line_Buffer_Size then }
          LEA EAx, [ EDi + ECx ]
          Cmp EAx, Line_Buffer_Size
          JG @Skip1
         { Count := Hold }
         { While Count > 0 do }
          Test ECx, ECx
          JLE @Skip9
          Dec EDi
          @Repeat4:
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Dec( Count ) }
          Loop @Repeat4
          Jmp @Skip9
         { else }
          @Skip1:
         { Count := Hold }
         { While Okay and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip9
          Dec EDi
          @Repeat5:
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EBx, Line_Buffer
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EAx, Line_Buffer_Size
          Inc EDi
          Cmp Line_Where, EAx
          JL @Skip2
          Mov Okay, False
          Jmp @Skip11
          @Skip2:
         { Dec( Count ) }
          Loop @Repeat5
          Jmp @Skip9
         { else }
          @Skip4:
         { Hold := -Size_Count * 2 }
          Neg ECx
          SAL ECx, 1
         { Okay := ( Line_Where + Hold ) <= Line_Buffer_Size }
          LEA EAx, [ EDi + ECx ]
          Cmp EAx, Line_Buffer_Size
          JLE @Skip8
          Mov Okay, False
          Jmp @Skip11
          @Skip8:
         { If Okay then }
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Pixel2 := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
         { Inc( Where ) }
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX ESi, byte ptr [ ESi + EBx - 1 ]
          Mov EBx, Colors
          Dec EDi
          Mov EDx, [ ESi * 4 + EBx ]
         { Count := Hold }
         { While Count > 0 do }
          Mov EBx, Line_Buffer
          @Repeat9:
          Test ECx, ECx
          JLE @Skip9
         { Line_Data[ Line_Where ] := Pixel1 }
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EAx
          Inc EDi
         { Line_Data[ Line_Where ] := Pixel2 }
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ EDi * 4 + EBx ], EDx
          Inc EDi
         { Dec( Count, 2 ) }
          Sub ECx, 2
          Jmp @Repeat9
          @Skip9:
         { Dec( Packet_Count ) }
          Dec Packet_Count
          JG @Repeat1
          @Skip10:
         { If Okay and ( Last_Byte <> 0 ) then }
          Cmp Okay, False
          JE @Skip11
          Cmp byte ptr Last_Byte, 0
          JE @Skip11
         { Pixel1 := Colors[ Last_Byte ] }
          MovZX ESi, Last_Byte
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov EDi, Line_Where
          Mov EBx, Colors
          Dec EDi
          Mov EAx, [ ESi * 4 + EBx ]
          Mov EBx, Line_Buffer
          Mov [ EDi * 4 + EBx ], EAx
          @Skip11:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
         { Repeat }
          Mov R8, Data
          Mov R9, Colors
          Mov R10d, Line_Buffer_Size
          @Small_Repeat:
         { Stuff := Get_Word( Data[ Where ] ) }
          Mov RSi, Where
          MovSXD RBx, [ RSi ]
         { Inc( Where, SizeOf( Word ) ) }
          Add dword ptr [ RSi ], 2
          Mov Ax, [ R8 + RBx - 1 ]
          Mov Stuff, Ax
         { Case Stuff and $C000 of }
          And Ax, $C000
         { 0: Packets_In_Line := Integer( Stuff ) }
          JNZ @Over1
          Mov Ax, Stuff
          Mov Packets_In_Line, Ax
          Jmp @Over2
          @Over1:
         { $8000: Last_Byte := Stuff and $FF }
          Cmp Ax, $8000
          JNE @Over2
          Mov Ax, Stuff
          Mov Last_Byte, Al
         { End case }
          @Over2:
         { Until Packets_In_Line <> $FF }
          Cmp Packets_In_Line, $FF
          JE @Small_Repeat
         { Packet_Count := Packets_In_Line }
          Mov Ax, Packets_In_Line
         { While Okay and ( Packet_Count > 0 ) do }
          Test Ax, Ax
          Mov Packet_Count, Ax
          JLE @Skip10
          Cmp Okay, False
          JE @Skip11
          @Repeat1:
         { Line_Where := Line_Where + Data[ Where ] }
          Mov RSi, Where
          Mov EDi, Line_Where
          Mov EBx, [ RSi ]
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          LEA RBx, [ EBx - 1 ]
          MovZX EAx, byte ptr [ R8 + RBx ]
          LEA RDi, [ EDi + EAx ]
         { Okay := Line_Where < Line_Buffer_Size }
          Mov Line_Where, EDi
          Cmp EDi, R10d
          JL @Skip3
          Mov Okay, False
          Jmp @Skip11
          @Skip3:
         { If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
          Mov RSi, Where
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          MovSX RCx, byte ptr [ R8 + RBx + 1 ]
         { If Size_Count <> 0 then }
          Test Cx, Cx
          JE @Skip9
         { If Size_Count > 0 then }
          JL @Skip4
         { Hold := Size_Count * 2 }
          SAL RCx, 1
         { If ( Line_Where + Hold ) <= Line_Buffer_Size then }
          LEA EAx, [ ECx + EDi ]
          Cmp EAx, R10d
          JG @Skip1
         { Count := Hold }
         { While Count > 0 do }
          Test ECx, ECx
          JLE @Skip9
          Dec RDi
          @Repeat4:
         { Pixel1 := Colors[ Data[ Where ] ] }
          Mov RSi, Where
          XOr RBx, RBx
          Mov EBx, [ RSi ]
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          MovZX RSi, byte ptr [ R8 + RBx - 1 ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov RBx, Line_Buffer
          Mov EAx, [ RSi * 4 + R9 ]
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ RDi * 4 + RBx ], EAx
          Inc RDi
         { Dec( Count ) }
          Loop @Repeat4
          Jmp @Skip9
         { else }
          @Skip1:
         { Count := Hold }
         { While Okay and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip9
          Dec RDi
          @Repeat5:
         { Pixel1 := Colors[ Data[ Where ] ] }
          XOr RBx, RBx
          Mov RSi, Where
          Mov EBx, [ RSi ]
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          MovZX RSi, byte ptr [ R8 + RBx - 1 ]
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov RBx, Line_Buffer
          Mov EAx, [ RSi * 4 + R9 ]
         { Inc( Line_Where ) }
          Inc Line_Where
          Mov [ RDi * 4 + RBx ], EAx
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EAx, R10d
          Inc RDi
          Cmp Line_Where, EAx
          JL @Skip2
          Mov Okay, False
          Jmp @Skip11
          @Skip2:
         { Dec( Count ) }
          Loop @Repeat5
          Jmp @Skip9
         { else }
          @Skip4:
         { Hold := -Size_Count * 2 }
          Neg ECx
          SAL ECx, 1
         { Okay := ( Line_Where + Hold ) <= Line_Buffer_Size }
          LEA EAx, [ EDi + ECx ]
          Cmp EAx, R10d
          JLE @Skip8
          Mov Okay, False
          Jmp @Skip11
          @Skip8:
         { If Okay then }
         { Pixel1 := Colors[ Data[ Where ] ] }
          XOr RBx, RBx
          Mov RSi, Where
          Mov EBx, [ RSi ]
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          MovZX RSi, byte ptr [ R8 + RBx - 1 ]
          XOr RBx, RBx
          Mov EAx, [ RSi * 4 + R9 ]
         { Pixel2 := Colors[ Data[ Where ] ] }
          Mov RSi, Where
          Mov EBx, [ RSi ]
         { Inc( Where ) }
          Inc dword ptr [ RSi ]
          MovZX RSi, byte ptr [ R8 + RBx - 1 ]
          Dec RDi
          Mov EDx, [ RSi * 4 + R9 ]
         { Count := Hold }
         { While Count > 0 do }
          Mov RBx, Line_Buffer
          @Repeat9:
          Test ECx, ECx
          JLE @Skip9
         { Line_Data[ Line_Where ] := Pixel1 }
          Mov [ RDi * 4 + RBx ], EAx
         { Inc( Line_Where ) }
          Inc Line_Where
          Inc RDi
         { Line_Data[ Line_Where ] := Pixel2 }
          Mov [ RDi * 4 + RBx ], EDx
         { Inc( Line_Where ) }
          Inc Line_Where
          Inc RDi
         { Dec( Count, 2 ) }
          Sub ECx, 2
          Jmp @Repeat9
          @Skip9:
         { Dec( Packet_Count ) }
          Dec Packet_Count
          JG @Repeat1
          @Skip10:
         { If Okay and ( Last_Byte <> 0 ) then }
          Cmp Okay, False
          JE @Skip11
          Cmp byte ptr Last_Byte, 0
          JE @Skip11
         { Pixel1 := Colors[ Last_Byte ] }
          MovZX RSi, Last_Byte
         { Line_Data[ Line_Where ] := Pixel1 }
          MovZX RDi, Line_Where
          XOr RBx, RBx
          Dec RDi
          Mov EAx, [ RSi * 4 + R9 ]
          Mov EBx, Line_Buffer
          Mov [ RDi * 4 + RBx ], EAx
          @Skip11:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Repeat *)
          LdR R0, Where
          LdR R3, Data
          .LSRepeat:
         (* Stuff := Get_Word( Data[ Where ] ) *)
          LdR R1, [ R0 ]
         (* Inc( Where, SizeOf( Word ) ) *)
          Add R2, R1, #2
          StR R2, [ R0 ]
          Sub R2, R1, #1
          LdRH R4, [ R3, R2 ]
          StRH R4, Stuff
         (* Case Stuff and $C000 of *)
          AndS R4, R4, #0xC000
         (* 0: Packets_In_Line := Integer( Stuff ) *)
          BNE .LOver1
          LdRH R4, Stuff
          StRH R4, Packets_In_Line
          B .LOver2
          .LOver1:
         (* $8000: Last_Byte := Stuff and $FF *)
          Cmp R4, #0x8000
          BNE .LOver2
          LdRH R4, Stuff
          StRB R4, Last_Byte
         (* End case *)
          .LOver2:
         (* Until Packets_In_Line <> $FF *)
          LdRB R4, Packets_In_Line
          Cmp R4, #0xFF
          BEq .LSRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
        Packet_Count := Packets_In_Line;
        While Okay and ( Packet_Count > 0 ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            Hold := Size_Count * 2;
                            If ( Line_Where + Hold ) <= Line_Buffer_Size
                              then
                                Asm
                                 (* Count := Hold *)
                                  LdR R3, Hold
                                 (* While Count > 0 do *)
                                  LdR R4, Where
                                  LdR R5, Colors
                                  Cmp R3, #0
                                  BLE .LDone
                                  LdR R6, Data
                                  LdR R7, Line_Buffer
                                  LdR R8, Line_Where
                                  LdR R1, [ R4 ]
                                  .LRepeat:
                                 (* Pixel1 := Colors[ Data[ Where ] ] *)
                                  Sub R0, R1, #1
                                  LdRB R0, [ R6, R0 ]
                                 (* Inc( Where ) *)
                                  Add R1, R1, #1
                                  LdR R2, [ R5, R0, LSL #2 ]
                                 (* Line_Data[ Line_Where ] := Pixel1 *)
                                  Sub R0, R8, #1
                                 (* Inc( Line_Where ) *)
                                  Add R8, R8, #1
                                  StR R2, [ R7, R0, LSL #2 ]
                                 (* Dec( Count ) *)
                                  SubS R3, R3, #1
                                  BGt .LRepeat
                                  StR R1, [ R4 ]
                                  StR R8, Line_Where
                                  .LDone:
                                End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ]
                              else
                                Asm
                                 (* Count := Hold *)
                                  LdR R3, Hold
                                  LdR R4, Where
                                  LdR R8, Line_Where
                                  LdR R1, [ R4 ]
                                 (* While Okay and ( Count > 0 ) do *)
                                  LdRB R0, Okay
                                  Cmp R3, #0
                                  BLE .LOut
                                  Cmp R0, False
                                  BEq .LOut
                                  LdR R5, Colors
                                  LdR R6, Data
                                  LdR R7, Line_Buffer
                                  LdR R9, Line_Buffer_Size
                                  .LRepeat:
                                 (* Pixel1 := Colors[ Data[ Where ] ] *)
                                  Sub R0, R1, #1
                                  LdRB R0, [ R6, R0 ]
                                 (* Inc( Where ) *)
                                  Add R1, R1, #1
                                  LdR R2, [ R5, R0, LSL #2 ]
                                 (* Line_Data[ Line_Where ] := Pixel1 *)
                                  Sub R0, R8, #1
                                 (* Inc( Line_Where ) *)
                                  Add R8, R8, #1
                                  StR R2, [ R7, R0, LSL #2 ]
                                 (* Okay := Line_Where < Line_Buffer_Size *)
                                  Cmp R8, R9
                                  MovLt R0, True
                                  MovGE R0, False
                                  StRB R0, Okay
                                  BGE .LOut
                                 (* Dec( Count ) *)
                                  SubS R3, R3, #1
                                  BGt .LRepeat
                                  .LOut:
                                  StR R1, [ R4 ]
                                  StR R8, Line_Where
                                End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
                          End
                        else
                          Begin
                            Hold := -Size_Count;
                            Okay := ( Line_Where + Hold ) <= Line_Buffer_Size;
                            If Okay
                              then
                                Begin
                                  Pixel1 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Pixel2 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Asm
                                   (* Count := Hold *)
                                    LdR R3, Hold
                                   (* While Count > 0 do *)
                                    LdR R5, Line_Where
                                    Cmp R3, #0
                                    BLE .LOut
                                    LdR R1, Pixel1
                                    LdR R2, Pixel2
                                    LdR R4, Line_Buffer
                                    .LRepeat:
                                   (* Line_Data[ Line_Where ] := Pixel1 *)
                                    Sub R0, R5, #1
                                    StR R1, [ R4, R0, LSL #2 ]
                                   (* Inc( Line_Where ) *)
                                    Add R5, R5, #1
                                   (* Line_Data[ Line_Where ] := Pixel2 *)
                                    Sub R0, R5, #1
                                    StR R2, [ R4, R0, LSL #2 ]
                                   (* Inc( Line_Where ) *)
                                    Add R5, R5, #1
                                   (* Dec( Count ) *)
                                    SubS R3, R3, #1
                                    BGt .LRepeat
                                    .LOut:
                                    StR R5, Line_Where
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                End;
                          End;
                End;
            Dec( Packet_Count );
          End;
        If Okay and ( Last_Byte <> 0 )
          then
            Begin
              Line_Data[ Line_Where ] := Colors[ Last_Byte ];
              Inc( Line_Where );
            End;
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Repeat *)
          LdR X0, Where
          LdR X3, Data
          .LSRepeat:
         (* Stuff := Get_Word( Data[ Where ] ) *)
          LdR W1, [ X0 ]
         (* Inc( Where, SizeOf( Word ) ) *)
          Add W2, W1, #2
          Sub W5, W1, #1
          StR W2, [ X0 ]
          LdRH W4, [ X3, X5 ]
          StRH W4, Stuff
         (* Case Stuff and $C000 of *)
          AndS W5, W4, #0xC000
         (* 0: Packets_In_Line := Integer( Stuff ) *)
          B.NE .LOver1
          StRH W4, Packets_In_Line
          B .LOver2
          .LOver1:
         (* $8000: Last_Byte := byte( Stuff ) *)
          Cmp W5, #0x8000
          B.NE .LOver2
          StRB W4, Last_Byte
         (* End case *)
          .LOver2:
         (* Until Packets_In_Line <> $FF *)
          LdRB W4, Packets_In_Line
          Cmp W4, #0xFF
          B.Eq .LSRepeat
        End [ 'X0', 'W1', 'W2', 'X3', 'W4', 'W5' ];
        Packet_Count := Packets_In_Line;
        While Okay and ( Packet_Count > 0 ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            Hold := Size_Count * 2;
                            If ( Line_Where + Hold ) <= Line_Buffer_Size
                              then
                                Begin
{revised}
                                  Asm
                                   (* Count := Hold *)
                                    LdR W3, Hold
                                   (* While Count > 0 do *)
                                    LdR X4, Where
                                    LdR X5, Colors
                                    Cmp W3, WZR
                                    B.LE .LDone
                                    LdR X6, Data
                                    LdR W8, Line_Where
                                    LdR X7, Line_Buffer
                                    Sub X0, X8, #1
                                    LdR W1, [ X4 ]
                                    Add X7, X7, X0, LSL #2
                                    .LRepeat:
                                   (* Pixel1 := Colors[ Data[ Where ] ] *)
                                    Sub X0, X1, #1
                                    LdRB W0, [ X6, X0 ]
                                   (* Inc( Where ) *)
                                    Add W1, W1, #1
                                    LdR W2, [ X5, X0, LSL #2 ]
                                   (* Line_Data[ Line_Where ] := Pixel1; Inc( Line_Where ) *)
                                    Add W8, W8, #1
                                    StR W2, [ X7 ], #4
                                   (* Dec( Count ) *)
                                    SubS W3, W3, #1
                                    B.Gt .LRepeat
                                    StR W1, [ X4 ]
                                    StR W8, Line_Where
                                    .LDone:
                                  End [ 'X0', 'X1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
{revised}
                                End
                              else
                                Begin
{revised}
                                  Asm
                                   (* Count := Hold *)
                                    LdR W3, Hold
                                    LdR X4, Where
                                    LdR W8, Line_Where
                                    LdR W1, [ X4 ]
                                   (* While Okay and ( Count > 0 ) do *)
                                    LdRB W0, Okay
                                    Cmp W3, WZR
                                    B.LE .LOut
                                    Cmp W0, False
                                    B.Eq .LOut
                                    LdR X5, Colors
                                    LdR X6, Data
                                    LdR X7, Line_Buffer
                                    Sub X0, X8, #1
                                    LdR W9, Line_Buffer_Size
                                    Add X7, X7, X0, LSL #2
                                    .LRepeat:
                                   (* Pixel1 := Colors[ Data[ Where ] ] *)
                                    Sub X0, X1, #1
                                    LdRB W0, [ X6, X0 ]
                                   (* Inc( Where ) *)
                                    Add W1, W1, #1
                                    LdR W2, [ X5, X0, LSL #2 ]
                                   (* Line_Data[ Line_Where ] := Pixel1; Inc( Line_Where ) *)
                                    Add W8, W8, #1
                                    StR W2, [ X7 ], #4
                                   (* Okay := Line_Where < Line_Buffer_Size *)
                                    Cmp W8, W9
                                    CSet W0, Lt
                                    StRB W0, Okay
                                    B.GE .LOut
                                   (* Dec( Count ) *)
                                    SubS W3, W3, #1
                                    B.Gt .LRepeat
                                    .LOut:
                                    StR W1, [ X4 ]
                                    StR W8, Line_Where
                                  End [ 'X0', 'X1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'X8', 'W9' ];
{revised}
                                End;
                          End
                        else
                          Begin
                            Hold := -Size_Count;
                            Okay := ( Line_Where + Hold ) <= Line_Buffer_Size;
                            If Okay
                              then
                                Begin
                                  Pixel1 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Pixel2 := Colors[ Data[ Where ] ];
                                  Inc( Where );
{revised}
                                  Asm
                                   (* Count := Hold *)
                                    LdR W3, Hold
                                   (* While Count > 0 do *)
                                    LdR W5, Line_Where
                                    Cmp W3, WZR
                                    B.LE .LOut
                                    LdR W1, Pixel1
                                    LdR W2, Pixel2
                                    LdR X4, Line_Buffer
                                    Sub X0, X5, #1
                                    Add X4, X4, X0, LSL #2
                                    .LRepeat:
                                   (* Line_Data[ Line_Where ] := Pixel1 *)
                                   (* Inc( Line_Where ) *)
                                   (* Line_Data[ Line_Where ] := Pixel2 *)
                                    StP W1, W2, [ X4 ], #8
                                   (* Inc( Line_Where ) *)
                                    Add W5, W5, #2
                                   (* Dec( Count ) *)
                                    SubS W3, W3, #1
                                    B.Gt .LRepeat
                                    .LOut:
                                    StR W5, Line_Where
                                  End [ 'X0', 'W1', 'W2', 'W3', 'X4', 'X5' ];
{revised}
                                End;
                          End;
                End;
            Dec( Packet_Count );
          End;
        If Okay and ( Last_Byte <> 0 )
          then
            Begin
              Line_Data[ Line_Where ] := Colors[ Last_Byte ];
              Inc( Line_Where );
            End;
       {$Else}
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; {case}
        Until Packets_In_Line <> $FF;
        Packet_Count := Packets_In_Line;
        While Okay and ( Packet_Count > 0 ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                  If Size_Count <> 0
                    then
                      If Size_Count > 0
                        then
                          Begin
                            Hold := LongInt( Size_Count * 2 );
                            If ( Line_Where + Hold ) <= Line_Buffer_Size
                              then
                                Begin
                                  Count := Hold;
                                  While Count > 0 do
                                    Begin
                                      Pixel1 := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Dec( Count )
                                    End;
                                End
                              else
                                Begin
                                  Count := Hold;
                                  While Okay and ( Count > 0 ) do
                                    Begin
                                      Pixel1 := Colors[ Data[ Where ] ];
                                      Inc( Where );
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Okay := Line_Where < Line_Buffer_Size;
                                      Dec( Count );
                                    End;
                                End;
                          End
                        else
                          Begin
                            Hold := -Size_Count;
                            Okay := ( Line_Where + Hold ) <= Line_Buffer_Size;
                            If Okay
                              then
                                Begin
                                  Pixel1 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Pixel2 := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Count := Hold;
                                  While Count > 0 do
                                    Begin
                                      Line_Data[ Line_Where ] := Pixel1;
                                      Inc( Line_Where );
                                      Line_Data[ Line_Where ] := Pixel2;
                                      Inc( Line_Where );
                                      Dec( Count );
                                    End;
                                End;
                          End;
                End;
            Dec( Packet_Count );
          End;
        If Okay and ( Last_Byte <> 0 )
          then
            Begin
              Line_Data[ Line_Where ] := Colors[ Last_Byte ];
              Inc( Line_Where );
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Copy FLI.

    This function copies a frame of un-
    compressed data to the Image.  It
    returns true if successful, other-
    wise false.

***************************************)

    Function Copy_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type; My_Size: Word_Type ): Boolean;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        Total_Amount: LongInt;
        Pixel: Image_Element;
        Row,
        Count,
        Line_Where,
        Data_Pointer: Word_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Copy_FLI starting' );
       {$EndIf}
       { Initialize variables }
        Data_Pointer := 1;
        Line_Where := 1;
        Okay := Data_Pointer <= My_Size;
       {$IfNDef Optimize}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
                  Count := Total_Amount;
                  While Count > 0 do
                    Begin
                      Pixel := Colors[ My_Data[ Data_Pointer ] ];
                      Inc( Data_Pointer );
                      Image_Area^[ Line_Where ] := Pixel;
                      Inc( Line_Where );
                      Dec( Count );
                    End;
                End
              else
                Begin
                  Row := 0;
                  While Okay and ( Row < Y_Area ) do
                    Begin
                      If Pred( Data_Pointer + X_Area ) <= My_Size
                        then
                          Begin
                            Count := X_Area;
                            While Count > 0 do
                              Begin
                                Pixel := Colors[ My_Data[ Data_Pointer ] ];
                                Inc( Data_Pointer );
                                Image_Area^[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End
                        else
                          Begin
                            Count := X_Area;
                            While ( Count > 0 ) and Okay do
                              Begin
                                Pixel := Colors[ My_Data[ Data_Pointer ] ];
                                Okay := Data_Pointer <= My_Size;
                                Inc( Data_Pointer );
                                Image_Area^[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End;
                      Inc( Row );
                    End;
                End;
          End;
       {$Else}
       {$IfDef Intel32}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
                 {$IfDef SpeedPascal}
                  Asm
                   { Count := Total_Amount }
                    Mov ECx, Total_Amount
                   { While Count > 0 do }
                    JECxZ !Skip1
                    Mov ESi, Image
                    ClD
                    Mov EDi, [ ESi ].Image_Type.Image_Area
                    !Repeat1:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    Mov ESi, Data
                    Dec EBx
                    MovZX ESi, byte ptr [ EBx + ESi ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc dword ptr Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop !Repeat1
                    !Skip1:
                  End;
                 {$Else}
                  Asm
                    PushAD
                   { Count := Total_Amount }
                    Mov ECx, Total_Amount
                   { While Count > 0 do }
                    JECxZ @Skip1
                    Mov ESi, Image
                    ClD
                    Mov EDi, [ ESi ].Image_Type.Image_Area
                    @Repeat1:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    Mov ESi, Data
                    MovZX ESi, byte ptr [ ESi + EBx - 1 ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat1
                    @Skip1:
                    PopAD
                  End;
                 {$EndIf} {SP}
                End
              else
                Begin
                 {$IfDef SpeedPascal}
                  Asm
                   { Row := 0 }
                    Mov Row, 0
                   { While Okay and ( Row < Y_Area ) do }
                    Cmp Okay, 0
                    JE !Out4
                    Mov ESi, Image
                    Mov EDi, [ ESi ].Image_Type.Image_Area
                    ClD
                    !Repeat4:
                    MovZx EAx, word ptr [ ESi ].Image_Type.Y_Area
                    Cmp Row, EAx
                    JGE !Out4
                   { If Pred( Data_Pointer + X_Area ) <= My_Size then }
                    Mov EAx, Data_Pointer
                    MovZx ECx, word ptr [ ESi ].Image_Type.X_Area
                    Add EAx, ECx
                    Dec EAx
                    Cmp EAx, My_Size
                    JG !Part2
                   { Count := X_Area }
                   { While Count > 0 do }
                    JECxZ !Skip3
                    !Repeat2:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    Mov ESi, Data
                    Dec EBx
                    MovZX ESi, byte ptr [ EBx + ESi ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc dword ptr Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop !Repeat2
                    Jmp !Skip3
                   { else }
                    !Part2:
                   { Count := X_Area }
                   { While Count > 0 do }
                    JECxZ !Skip3
                    !Repeat3:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    Mov ESi, Data
                   { Okay := Data_Pointer <= My_Size }
                    Cmp EBx, My_Size
                    JLE !Skip4
                    Mov Okay, 0
                    Jmp !Out4
                    !Skip4:
                    Dec EBx
                    MovZX ESi, byte ptr [ EBx + ESi ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc dword ptr Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop !Repeat3
                    !Skip3:
                   { Inc( Row ) }
                    Inc dword ptr Row
                    Mov ESi, Image
                    Jmp !Repeat4
                    !Out4:
                  End;
                 {$Else}
                  Asm
                    PushAD
                   { Row := 0 }
                    Mov Row, 0
                   { While Okay and ( Row < Y_Area ) do }
                    Cmp Okay, 0
                    JE @Out4
                    Mov ESi, Image
                    Mov EDi, [ ESi ].Image_Type.Image_Area
                    ClD
                    @Repeat4:
                    MovZx EAx, [ ESi ].Image_Type.Y_Area
                    Cmp Row, EAx
                    JGE @Out4
                   { If Pred( Data_Pointer + X_Area ) <= My_Size then }
                    Mov EAx, Data_Pointer
                    MovZx ECx, [ ESi ].Image_Type.X_Area
                    LEA EAx, [ EAx + ECx - 1 ]
                    Cmp EAx, My_Size
                    JG @Part2
                   { Count := X_Area }
                   { While Count > 0 do }
                    JECxZ @Skip3
                    Mov EDx, Data
                    @Repeat2:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    MovZX ESi, byte ptr [ EDx + EBx - 1 ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat2
                    Jmp @Skip3
                   { else }
                    @Part2:
                   { Count := X_Area }
                   { While Count > 0 do }
                    JECxZ @Skip3
                    @Repeat3:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                   { Okay := Data_Pointer <= My_Size }
                    Cmp EBx, My_Size
                    JLE @Skip4
                    Mov Okay, False
                    Jmp @Out4
                    @Skip4:
                    MovZX ESi, byte ptr [ EDx + EBx - 1 ]
                    Mov EBx, Colors
                    Mov EAx, [ ESi * 4 + EBx ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat3
                    @Skip3:
                   { Inc( Row ) }
                    Inc Row
                    Mov ESi, Image
                    Jmp @Repeat4
                    @Out4:
                    PopAD
                  End;
                 {$EndIf} {SP}
                End;
          End;
       {$Else}
       {$IfDef AMD64}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
                  Asm
                   { Count := Total_Amount }
                    MovSXD RCx, Total_Amount
                   { While Count > 0 do }
                    Mov RSi, Image
                    JRCxZ @Skip1
                    Mov RDi, [ RSi ].Image_Type.Image_Area
                    Mov R8, Colors
                    Mov R9, Data
                    ClD
                    @Repeat1:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    LEA RBx, [ EBx - 1 ]
                    MovZX RSi, byte ptr [ RBx + R9 ]
                    Mov EAx, [ RSi * 4 + R8 ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat1
                    @Skip1:
                  End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi', 'R8', 'R9' ];
                End
              else
                Begin
                  Asm
                   { Row := 0 }
                    Mov Row, 0
                   { While Okay and ( Row < Y_Area ) do }
                    Cmp Okay, False
                    JE @Out4
                    Mov RSi, Image
                    Mov R10, Colors
                    Mov RDi, [ RSi ].Image_Type.Image_Area
                    MovZX R8, [ RSi ].Image_Type.Y_Area
                    MovZX R9, [ RSi ].Image_Type.X_Area
                    Mov R11, Data
                    Mov R12d, My_Size
                    ClD
                    @Repeat4:
                    Cmp Row, R8d
                    JGE @Out4
                   { If Pred( Data_Pointer + X_Area ) <= My_Size then }
                    Mov EAx, Data_Pointer
                    Mov RCx, R9
                    LEA RAx, [ EAx + ECx - 1 ]
                    Cmp EAx, R12d
                    JG @Part2
                   { Count := X_Area }
                   { While Count > 0 do }
                    JRCxZ @Skip3
                    XOr RBx, RBx
                    @Repeat2:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                    MovZX RSi, byte ptr [ RBx + R11 - 1 ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                    Mov EAx, [ RSi * 4 + R10 ]
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat2
                    Jmp @Skip3
                   { else }
                    @Part2:
                   { Count := X_Area }
                   { While Count > 0 do }
                    JRCxZ @Skip3
                    XOr RBx, RBx
                    @Repeat3:
                   { Pixel := Colors[ My_Data[ Data_Pointer ] ] }
                    Mov EBx, Data_Pointer
                   { Okay := Data_Pointer <= My_Size }
                    Cmp EBx, R12d
                    JLE @Skip4
                    Mov Okay, False
                    Jmp @Out4
                    @Skip4:
                    MovZX RSi, byte ptr [ RBx + R11 - 1 ]
                   { Inc( Data_Pointer ) }
                    Inc Data_Pointer
                    Mov EAx, [ RSi * 4 + R10 ]
                   { Image_Area^[ Line_Where ] := Pixel }
                   { Inc( Line_Where ) }
                    StoSD
                   { Dec( Count ) }
                    Loop @Repeat3
                    @Skip3:
                   { Inc( Row ) }
                    Inc Row
                    Jmp @Repeat4
                    @Out4:
                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12' ];
                End;
          End;
       {$Else}
       {$IfDef Arm32}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
{$IfDef Old}
                  Count := Total_Amount;
                  While Count > 0 do
                    Begin
                      Pixel := Colors[ My_Data[ Data_Pointer ] ];
                      Inc( Data_Pointer );
                      Image_Area^[ Line_Where ] := Pixel;
                      Inc( Line_Where );
                      Dec( Count );
                    End;
{$Else}
{Untested beta code}
Write( 'PcRdFliT-a ' );
                  Asm
                   (* Count := Total_Amount *)
                    LdR R3, Total_Amount
                    Cmp R3, #0
                    BLE .LDone
                   (* While Count > 0 do *)
                    LdR R1, Image
                    LdR R4, Data_Pointer
                    LdR R5, Colors
                    LdR R6, My_Data
                    LdR R7, [ R1, Image_Type.Image_Area ]
                    LdR R8, Line_Where
                    .LRepeat:
                   (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                    Sub R0, R4, #1
                    LdRB R0, [ R6, R0 ]
                   (* Inc( Data_Pointer ) *)
                    Add R4, R4, #1
                    LdR R2, [ R5, R0, LSL #2 ]
                   (* Image_Area^[ Line_Where ] := Pixel *)
                    Sub R0, R8, #1
                   (* Inc( Line_Where ) *)
                    Add R8, R8, #1
                    StR R2, [ R7, R0, LSL #2 ]
                   (* Dec( Count ) *)
                    SubS R3, R3, #1
                    BGt .LRepeat
                    StR R4, Data_Pointer
                    StR R8, Line_Where
                    .LDone:
                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ]
{$EndIf}
                End
              else
                Begin
                  Row := 0;
                  While Okay and ( Row < Y_Area ) do
                    Begin
                      Asm
                       (* If Pred( Data_Pointer + X_Area ) <= My_Size then *)
                        LdR R0, Image
                        LdR R4, Data_Pointer
                        LdRH R3, [ R0, Image_Type.X_Area ]
                        LdR R2, My_Size
                        Add R1, R3, R4
                        LdR R5, Colors
                        Sub R1, R1, #1
                        LdR R6, My_Data
                        LdR R7, [ R0, Image_Type.Image_Area ]
                        LdR R8, Line_Where
                        Cmp R1, R2
                        BGt .LNext
                       (* Count := X_Area *)
                       (* While Count > 0 do *)
                        Cmp R3, #0
                        BLE .LOut1
                        .LRepeat1:
                       (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                        Sub R0, R4, #1
                        LdRB R0, [ R6, R0 ]
                       (* Inc( Data_Pointer ) *)
                        Add R4, R4, #1
                        LdR R2, [ R5, R0, LSL #2 ]
                       (* Image_Area^[ Line_Where ] := Pixel *)
                        Sub R0, R8, #1
                       (* Inc( Line_Where ) *)
                        Add R8, R8, #1
                        StR R2, [ R7, R0, LSL #2 ]
                       (* Dec( Count ) *)
                        SubS R3, R3, #1
                        BGt .LRepeat1
                        .LOut1:
                       (* Else *)
                        B .LOut2
                        .LNext:
                       (* Count := X_Area *)
                        LdR R1, My_Size
                       (* While ( Count > 0 ) and Okay do *)
                        Cmp R3, #0
                        BLE .LOut2
                        .LRepeat2:
                        LdRB R0, Okay
                        Cmp R0, False
                        BEq .LOut2
                       (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                        Sub R0, R4, #1
                        LdRB R0, [ R6, R0 ]
                        LdR R2, [ R5, R0, LSL #2 ]
                       (* Okay := Data_Pointer <= My_Size *)
                        Cmp R4, R1
                        MovLE R0, True
                        MovGt R0, False
                        StRB R0, Okay
                       (* Inc( Data_Pointer ) *)
                        Add R4, R4, #1
                       (* Image_Area^[ Line_Where ] := Pixel *)
                        Sub R0, R8, #1
                        StR R2, [ R7, R0, LSL #2 ]
                       (* Inc( Line_Where ) *)
                        Add R8, R8, #1
                       (* Dec( Count ) *)
                        SubS R3, R3, #1
                        BGt .LRepeat2
                        .LOut2:
                        StR R4, Data_Pointer
                        StR R8, Line_Where
                      End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
                      Inc( Row );
                    End;
                End;
          End;
       {$Else}
       {$IfDef Arm64}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
{$IfDef Old}
                  Count := Total_Amount;
                  While Count > 0 do
                    Begin
                      Pixel := Colors[ My_Data[ Data_Pointer ] ];
                      Inc( Data_Pointer );
                      Image_Area^[ Line_Where ] := Pixel;
                      Inc( Line_Where );
                      Dec( Count );
                    End;
{$Else}
{Untested beta code}
Write( 'PcRdFliT-b ' );
                  Asm
                   (* Count := Total_Amount *)
                    LdR W3, Total_Amount
                   (* While Count > 0 do *)
                    LdR X1, Image
                    LdR W4, Data_Pointer
                    Cmp W3, WZR
                    B.LE .LDone
                    LdR X5, Colors
                    LdR X6, Data
                    LdR X7, [ X1, Image_Type.Image_Area ]!
                    LdR W8, Line_Where
                    .LRepeat:
                   (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                    Sub X0, X4, #1
                    LdRB W0, [ X6, X0 ]
                   (* Inc( Data_Pointer ) *)
                    Add W4, W4, #1
                    LdR W2, [ X5, X0, LSL #2 ]
                   (* Image_Area^[ Line_Where ] := Pixel *)
                    Sub X0, X8, #1
                   (* Inc( Line_Where ) *)
                    Add W8, W8, #1
                    StR W2, [ X7, X0, LSL #2 ]
                   (* Dec( Count ) *)
                    SubS W3, W3, #1
                    B.Gt .LRepeat
                    StR W4, Data_Pointer
                    StR W8, Line_Where
                    .LDone:
                  End [ 'X0', 'X1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'X8' ]
{$EndIf}
                End
              else
                Begin
                  Row := 0;
                  While Okay and ( Row < Y_Area ) do
                    Begin
                      Asm
                       (* If Pred( Data_Pointer + X_Area ) <= My_Size then *)
                        LdR X0, Image
                        LdR W4, Data_Pointer
                        LdRH W3, [ X0, Image_Type.X_Area ]
                        LdR W2, My_Size
                        Add W1, W3, W4
                        LdR X5, Colors
                        Sub W1, W1, #1
                        LdR X6, Data
                        LdR X7, [ X0, Image_Type.Image_Area ]!  (* Bypass alignment problem *)
                        LdR W8, Line_Where
                        Cmp W1, W2
                        B.Gt .LNext
                       (* Count := X_Area *)
                       (* While Count > 0 do *)
                        Cmp W3, WZR
                        B.LE .LOut1
                        .LRepeat1:
                       (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                        Sub X0, X4, #1
                        LdRB W0, [ X6, X0 ]
                       (* Inc( Data_Pointer ) *)
                        Add W4, W4, #1
                        LdR W2, [ X5, X0, LSL #2 ]
                       (* Image_Area^[ Line_Where ] := Pixel *)
                        Sub X0, X8, #1
                       (* Inc( Line_Where ) *)
                        Add W8, W8, #1
                        StR W2, [ X7, X0, LSL #2 ]
                       (* Dec( Count ) *)
                        SubS W3, W3, #1
                        B.Gt .LRepeat1
                        .LOut1:
                       (* Else *)
                        B .LOut2
                        .LNext:
                       (* Count := X_Area *)
                        LdR W1, My_Size
                       (* While ( Count > 0 ) and Okay do *)
                        Cmp W3, WZR
                        B.LE .LOut2
                        .LRepeat2:
                        LdRB W0, Okay
                        CBZ W0, .LOut2
                       (* Pixel := Colors[ My_Data[ Data_Pointer ] ] *)
                        Sub X0, X4, #1
                        LdRB W0, [ X6, X0 ]
                        LdR W2, [ X5, X0, LSL #2 ]
                       (* Okay := Data_Pointer <= My_Size *)
                        Cmp W4, W1
                        CSet W0, Lt
                        StRB W0, Okay
                       (* Inc( Data_Pointer ) *)
                        Add W4, W4, #1
                       (* Image_Area^[ Line_Where ] := Pixel *)
                        Sub X0, X8, #1
                        StR W2, [ X7, X0, LSL #2 ]
                       (* Inc( Line_Where ) *)
                        Add W8, W8, #1
                       (* Dec( Count ) *)
                        SubS W3, W3, #1
                        B.Gt .LRepeat2
                        .LOut2:
                        StR W4, Data_Pointer
                        StR W8, Line_Where
                      End [ 'X0', 'W1', 'W2', 'W3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
                      Inc( Row );
                    End;
                End;
          End;
       {$Else}
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Begin
                  Count := Total_Amount;
                  While Count > 0 do
                    Begin
                      Pixel := Colors[ My_Data[ Data_Pointer ] ];
                      Inc( Data_Pointer );
                      Image_Area^[ Line_Where ] := Pixel;
                      Inc( Line_Where );
                      Dec( Count );
                    End;
                End
              else
                Begin
                  Row := 0;
                  While Okay and ( Row < Y_Area ) do
                    Begin
                      If Pred( Data_Pointer + X_Area ) <= My_Size
                        then
                          Begin
                            Count := X_Area;
                            While Count > 0 do
                              Begin
                                Pixel := Colors[ My_Data[ Data_Pointer ] ];
                                Inc( Data_Pointer );
                                Image_Area^[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End
                        else
                          Begin
                            Count := X_Area;
                            While ( Count > 0 ) and Okay do
                              Begin
                                Pixel := Colors[ My_Data[ Data_Pointer ] ];
                                Okay := Data_Pointer <= My_Size;
                                Inc( Data_Pointer );
                                Image_Area^[ Line_Where ] := Pixel;
                                Inc( Line_Where );
                                Dec( Count );
                              End;
                          End;
                      Inc( Row );
                    End;
                End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       { Set the return value }
        Copy_FLI := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Copy_FLI finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Byte decode FLI.

    This function decodes a portion of a
    FLI frame.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Byte_Decode_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                              My_Size, Line_Buffer_Size: Word ): LongInt;
      Const
        Title = 'Byte_Decode_FLI';
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        My_Result: LongInt;
        Row,
        Line_Count,
        My_Pointer,
        Data_Pointer,
        Changing_Line: Word_Type;
        Junk: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Data_Pointer := 1;
        Changing_Line := 0;
        Row := Succ( Get_Word( My_Data[ Data_Pointer ] ) );
        Inc( Data_Pointer, SizeOf( Word ) );
        If Data_Pointer < My_Size
          then
            Begin
              Changing_Line := Get_Word( My_Data[ Data_Pointer ] );
              Inc( Data_Pointer, SizeOf( Word ) );
              If Data_Pointer < My_Size
                then
                  My_Result := 0
                else
                  My_Result := Invalid_Structure;
            End
          else
            My_Result := Invalid_Structure;
        With My_Image^ do
          Begin
            My_Pointer := Get_Offset( 1, Row );
            Line_Count := 0;
            While ( My_Result = 0 ) and ( Line_Count < Changing_Line ) do
              Begin
                If Row <= Y_Area
                  then
                    Junk := Decompress_FLI_Skip_Line( My_Data, Data_Pointer, Image_Area^[ My_Pointer ],
                                                      Line_Buffer_Size, My_Size, Colors );
                Inc( My_Pointer, X_Area );
                Inc( Row );
                If Pred( Data_Pointer ) > My_Size
                  then
                    My_Result := Invalid_Structure;
                Inc( Line_Count );
              End;
          End;
       { Set the return code }
        Byte_Decode_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode frame FLI.

    This routine decodes a complete FLI
    frame.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Decode_Frame_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                               Size, Line_Buffer_Size: Word_Type ): LongInt;
      Const
        Title = 'Decode_Frame_FLI';
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        My_Result: LongInt;
        Row,
        Row_Limit,
        Data_Pointer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Data_Pointer := 1;
        If Data_Pointer <= Size
          then
            My_Result := 0
          else
            My_Result := Invalid_Structure;
        Row := 1;
        With My_Image^ do
          Begin
            Row_Limit := Y_Area;
            While ( My_Result = 0 ) and ( Row <= Row_Limit ) do
              Begin
                If Row <= Y_Area
                 then
                   Decompress_FLI_Line( My_Data, Data_Pointer, Image_Area^[ Get_Offset( 1, Row ) ],
                                        Line_Buffer_Size, Colors );
                If Pred( Data_Pointer ) > Size
                  then
                    My_Result := Invalid_Structure;
                Inc( Row );
              End;
          End;
       { Set the return code }
        Decode_Frame_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Word decode FLI.

    This function decodes an FLI word
    generated image.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Word_Decode_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                              Size, Line_Buffer_Size: LongInt ): LongInt;
      Const
        Title = 'Word_Decode_FLI';
        Word_Size = 2;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        Row,
        My_Result,
        Line_Count,
        Data_Pointer,
        Changing_Lines: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Row := 1;
        Data_Pointer := 1;
        Changing_Lines := Get_Word( My_Data[ Data_Pointer ] );
        Inc( Data_Pointer, Word_Size );
        If Data_Pointer < Size
          then
            My_Result := 0
          else
            My_Result := Invalid_Structure;
        Line_Count := 0;
        While ( My_Result = 0 ) and ( Line_Count < Changing_Lines ) do
          Begin
            While ( Get_Word( My_Data[ Data_Pointer ] ) and $C000 ) = $C000 do
              Begin
                Inc( Row, Abs( Get_Integer( My_Data[ Data_Pointer ] ) ) );
                Inc( Data_Pointer, Word_Size );
              End;
            With My_Image^ do
              If Row <= Y_Area
                then
                  Word_Decompress_FLI_Line( My_Data, Data_Pointer, Image_Area^[ Get_Offset( 1, Row ) ],
                                            Line_Buffer_Size, Colors );
            Inc( Row );
            Inc( Line_Count );
          End;
        If ( My_Result = 0 ) and ( Pred( Data_Pointer ) > Size )
          then
            My_Result := Invalid_Structure;
       { Set the return code }
        Word_Decode_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read and decode FLI chunk.

    This routine reads in a FLI chunk
    and decodes it into the image.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Read_And_Decode_FLI_Chunk( Var Infile: File; Image: Pointer; Line_Buffer_Size: Word;
                                        Var Picture: Picture_Type ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Read_And_Decode_FLI_Chunk';
      Var
        Data: Pointer;
        New_Size: Maximum_Size;
        My_Result: LongInt;
        Chunk_Heading: Chunk_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := File_Read( Infile, Chunk_Heading, SizeOf( Chunk_Heading ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error ', My_Result );
             {$EndIf}
              Read_And_Decode_FLI_Chunk := My_Result;
              Exit;
            End;
       { Determine block size }
        New_Size := Chunk_Heading.Block_Size - SizeOf( Chunk_Heading );
       { Attempt memory allocation }
        If BlockAvail < Succ( New_Size )
          then
            Data := Nil
          else
            GetMem_Lock( Data, Succ( New_Size ) );
       { Check allocation }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Read_And_Decode_FLI_Chunk := Out_Of_Memory;
              Exit;
            End;
       {$IfDef Debug}
        FillChar( Data^, Succ( New_Size ), #0 );
       {$EndIf}
       { Read in the chunk }
        My_Result := File_Read( Infile, Data^, New_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error ', My_Result );
             {$EndIf}
              Read_And_Decode_FLI_Chunk := My_Result;
              Exit;
            End;
       { Decode the chunk }
        With Picture do
          Case Chunk_Heading.Chunk_Type of
            FLC_Delta:
              My_Result := Word_Decode_FLI( Data^, Image, Global_Array, New_Size, Line_Buffer_Size );
            FLI_Delta:
              My_Result := Byte_Decode_FLI( Data^, Image, Global_Array, New_Size, Line_Buffer_Size );
            FLI_BRun:
              My_Result := Decode_Frame_FLI( Data^, Image, Global_Array, New_Size, Line_Buffer_Size );
            FLI_Copy:
              If Copy_FLI( Data^, Image, Global_Array, New_Size )
                then
                  My_Result := 0
                else
                  My_Result := Internal_Error;
            FLC_Color256:
              My_Result := FLI_Color( Data^, Global_Array, New_Size, False, Transparent, Transparent_Color );
            FLI_Color64:
              My_Result := FLI_Color( Data^, Global_Array, New_Size, True, Transparent, Transparent_Color );
            FLI_Black:
              Image_Fill( Image, Black );
            FLC_Mini: {Ignore the mini frame}
              My_Result := 0;
            else
              Begin
                My_Result := Invalid_Block;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Invalid_Block' );
               {$EndIf}
              End;
          End; {case}
       { Release the chunk buffer }
        FreeMem_Lock( Data, Succ( New_Size ) );
       { Set the return code }
        Read_And_Decode_FLI_Chunk := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read FLI frame.

    This routine reads in a FLI frame
    from the FLI file.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Read_FLI_Frame( Var Infile: File; Image: Pointer; Width: Word; Var Picture: Picture_Type ): LongInt;
      Const
        Title = 'Read_FLI_Frame';
      Var
        My_Image: ^Image_Type absolute Image;
        Line_Buffer: Pointer;
        Count,
        My_Result,
        New_Where,
        My_Error_Code,
        Current_Where,
        Temp_Position,
        Line_Buffer_Size: LongInt;
        Frame_Heading: Frame_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Current_Where := 0;
        If Image <> Nil
          then
            Begin
             { Read header }
              My_Error_Code := File_Position( Infile, Current_Where );
              If My_Error_Code = 0
                then
                  My_Error_Code := File_Read( Infile, Frame_Heading, SizeOf( Frame_Heading ) );
            End
          else
            My_Error_Code := Invalid_Pointer;
        If My_Error_Code = 0
          then
            Begin
             { Determine buffer size }
              New_Where := Current_Where + Frame_Heading.Size;
              Line_Buffer_Size := Succ( Width );
             { Allocate block }
              If Line_Buffer_Size <= BlockAvail
                then
                  GetMem_Lock( Line_Buffer, Line_Buffer_Size )
                else
                  Line_Buffer := Nil;
             { Check allocation }
              If Line_Buffer <> Nil
                then
                  Begin
                   { Read in the frame heading data }
                    Case Frame_Heading.Identifier of
                      $A1:
                        My_Error_Code := 0;
                      $F100: { Prefix block }
                        Begin
                          My_Error_Code := File_Position( Infile, Temp_Position );
                          If My_Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': File_Position error', My_Error_Code );
                               {$EndIf}
                                Read_FLI_Frame := My_Error_Code;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'PcRdFliT.' + Title + ': File_Position error', My_Error_Code );
                               {$EndIf}
                                Exit;
                              End;
                          My_Error_Code := File_Seek( Infile, Frame_Heading.Size -
                                                              SizeOf( Frame_Header_Type ) + Temp_Position );
                        End;
                      $F1FA:
                        Begin
                          My_Error_Code := My_Image^.Reserve_Fast;
                          If My_Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': My_Image^.Reserve_Fast error', My_Error_Code );
                               {$EndIf}
                                Read_FLI_Frame := My_Error_Code;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'PcRdFliT.' + Title + ': My_Image^.Reserve_Fast error', My_Error_Code );
                               {$EndIf}
                                Exit;
                              End;
                          Count := 0;
                          While ( My_Error_Code = 0 ) and ( Count < Frame_Heading.Chunks ) do
                            Begin
                              My_Error_Code := Read_And_Decode_FLI_Chunk( Infile, Image, Line_Buffer_Size, Picture );
                              Inc( Count );
                            End;
                          My_Result := My_Image^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': My_Image^.Release_Fast error', My_Result );
                               {$EndIf}
                                Read_FLI_Frame := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'PcRdFliT.' + Title + ': My_Image^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End;
                    End; {case}
                   { Dispose of the buffer }
                    FreeMem_Lock( Line_Buffer, Line_Buffer_Size );
                  End
                else
                  My_Error_Code := Out_Of_Memory;
             { Move the file position to the specified place }
              My_Result := File_Position( Infile, Current_Where );
              If ( My_Result <> 0 ) or ( Current_Where < New_Where )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FilePos error', My_Result );
                   {$EndIf}
                    My_Result := File_Seek( Infile, New_Where );
                    My_Error_Code := My_Result;
                  End;
            End;
       { Set the return code }
        Read_FLI_Frame := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read FLI image.

    As previously defined.

***************************************)

    Function Internal_Read_FLI_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Read_FLI_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result,
        My_Error_Code: LongInt;
        Ring_Frame: Word;
        FLI_Heading: FLI_Header;
        Semaphore_Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Picture_Pointer := Nil;
        Ring_Frame := 900;
        Semaphore_Okay := False;
       { Check for proper thread }
        If Image = Nil
          then
            My_Error_Code := Threads.Check_Thread( Thread )
          else
            My_Error_Code := Invalid_Pointer;
        If My_Error_Code = 0
          then
            Begin
             { Lock the structure }
              Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
              Semaphore_Okay := Picture_Pointer <> Nil;
              If not Semaphore_Okay
                then
                  My_Error_Code := Internal_Error;
            End;
       { Read header }
        If My_Error_Code = 0
          then
            My_Error_Code := File_Read( Infile, FLI_Heading, SizeOf( FLI_Heading ) );
        If My_Error_Code = 0
          then
            With FLI_Heading, Picture_Pointer^ do
              Begin
               { Check header }
                Case Identifier of
                  $AF11:
                    Image_Encoding_Style := FLI;
                  $AF12:
                    Image_Encoding_Style := FLC;
                  else
                    Begin
                      If ( Total_Frames >= 4001 ) or ( Flags <> 0 ) or ( Depth <> 8 )
                        then
                          My_Error_Code := Invalid_Format;
                      Image_Encoding_Style := FLC;
                    End;
                End; {case}
                If My_Error_Code = 0
                  then
                    Begin
                      Frames := Total_Frames;
                      Last_Width := Width;
                      Last_Height := Height;
                      If Identifier <> $AF11
                        then
                          Image_Speed := Speed
                        else
                          If Image_Speed > 14
                            then
                              Image_Speed := Speed div 14
                            else
                              Image_Speed := 1;
                      Ring_Frame := Flags and $1;
                      If Ring_Frame <> 0
                        then
                          Begin
                            Dec( Frames );
                            My_Error_Code := File_Position( Infile, Restart_Offset );
                          End;
                      Transparent := Identifier2 = $5929;
                      If Transparent
                        then
                          Transparent_Color := Extra[ 100 ];
                    End;
              End;
        If My_Error_Code = 0
          then
            Begin
             { Alocate Buffer }
              With Picture_Pointer^ do
                Image := Allocate_Biggest_Possible_Buffer( Last_Width, Last_Height );
              If Image = Nil
                then
                  My_Error_Code := Out_Of_Memory
                else
                  Image_Fill( Image, Clear );
            End;
       { Read frame }
        If My_Error_Code = 0
          then
            With Picture_Pointer^ do
              My_Error_Code := Read_FLI_Frame( Infile, Image, Last_Width, Picture_Pointer^ );
        If Semaphore_Okay
          then
            Begin
              If Ring_Frame = 0
                then
                  My_Error_Code := File_Position( Infile, Picture_Pointer^.Restart_Offset );
              Picture_Pointer^.Restart_Total := Frames;
              My_Result := Picture_Pointer^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                    My_Error_Code := My_Result;
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PcRdFliT.' + Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Internal_Read_FLI_Image := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal update FLI image.

    As previously defined.

***************************************)

    Function Internal_Update_FLI_Image( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Update_FLI_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: LongInt;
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
              Internal_Update_FLI_Image := Invalid_Pointer;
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
              Internal_Update_FLI_Image := My_Result;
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
              Internal_Update_FLI_Image := Internal_Error;
              Exit;
            End;
        With Picture_Pointer^ do
          Begin
           { Read frame }
            My_Result := Read_FLI_Frame( Infile, Image, Last_Width, Picture_Pointer^ );
            If Frames > 0
              then
                Dec( Frames )
              else
                Begin
                 { Restart the animation }
                  Frames := Restart_Total;
                  My_Result := File_Seek( Infile, Restart_Offset );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': File_Seek error', My_REsult );
                       {$EndIf}
                      End;
                End;
           { Set the return code }
            Internal_Update_FLI_Image := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Internal_Update_FLI_Image := My_Result;
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PcRdFliT.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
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

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRdFliT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdFliT initialized' );
   {$EndIf}
  End.


