(*****************************************************************************

  Picture Read/Write FLI 8
    Unit version 1.14

  This unit contains image reading and writing procedures for the FLI format.

  Features:
    - Reads images in FLI and FLC formats.
    - Complete code recovers from almost every error circumstance.
    - Automatically allocates the right size Image to accomidate as much of
      the image as possible.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.
    - Writes images in FLC format.

  Limitations:
    - Some of the units can use a lot of stack space.
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - Combined units PcRdFli8 and PcWrFli8.
    1.01 - Updated code for tracing.
    1.02 - Minor code improvments.
    1.03 - Altered code for faster performance.
    1.04 - Minor tweaks for clarity & faster performance.
    1.05 - Minor updates to assembler code to improve performance.
    1.10 - Added Arm assembler code.
    1.11 - Optimized Arm 64-bit assembler code.
    1.12 - Added optimizations for AMD 64-bit assembler.
    1.13 - More optimizations
    1.14 - Even more assembler optimizations.

  Authors:
    Paul Renaud - 2015-2025, 1996-1999, 2001-2003.

  Dedication:
    To my nephew Rowan.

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
    Windows (32/64).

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

Unit PcRWFli8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

    Uses
      MiscBase;

    Const
     { This switch generates additional optimized FLI code }
      Optimize: Boolean = True;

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

    Function Internal_Read_FLI_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;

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

    Function Internal_Update_FLI_Image( Var Infile: File; Image: Pointer;
                                        Var Frames: Integer; Thread: Word ): Integer_Type;

(***************************************

  Function:  Internal write FLI image.

    This function attempts to write out
    a FLI image from a file from the
    given Image.  The record size of the
    file is assumed to be one byte in
    length.  Data and Last_Data are
    required variable pointers,
    initilized to nil and will return
    data for the other calls.  Speed
    holds the speed for the image file.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Internal_Write_FLI_Image( Var Outfile: File; Image: Pointer; Var Data,
                                       Last_Data: Pointer; My_Speed: Word ): Integer_Type;

(***************************************

  Function:  Internal add FLI image.

    This function attempts to write out
    the changes to an FLI image to a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length. Image is
    expected to hold the very next FLI
    image that is to be written out.
    It returns zero if successful,
    otherwise in error code.

***************************************)

    Function Internal_Add_FLI_Image( Var Outfile: File; Image: Pointer; Var Data: Pointer ): Integer_Type;

(***************************************

  Function:  Internal finish FLI image.

    This function attempts to write out
    the end to the FLI image file.  The
    record size of the file is assumed
    to be one byte in length.  In
    addition, the file is closed when
    finished.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Finish_FLI_Image( Var Outfile: File; Var Data, Last_Data: Pointer ): Integer_Type;

{----------------------------------------------------------------------------}

 Implementation

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Implements a few extra features for debugging purposes }
    {$UnDef Debug}
    {$Define noDebug}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      Images8,
      ImgBase8,
      ImgSprt8,
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicFliCr,
      PicRdCr8,
      PicRdCrC,
      PicWrCr8;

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
                        Transparent: Boolean; Transparent_Color: Byte ): Integer_Type;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Result: Integer_Type;
        Where,
        Packets,
        Indexer,
        Data_Pointer: Word_Type;
        Changes,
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
            For Indexer := 1 to Changes do
              If My_Result = 0
                then
                  Begin
                    Red := My_Data[ Data_Pointer ];
                    Inc( Data_Pointer );
                    If Pred( Data_Pointer ) <= Size
                      then
                        Begin
                          Green := My_Data[ Data_Pointer ];
                          Inc( Data_Pointer );
                          If Pred( Data_Pointer ) > Size
                            then
                              My_Result := Invalid_Structure;
                        End
                      else
                        My_Result := Invalid_Structure;
                    If My_Result = 0
                      then
                        Begin
                          Blue := My_Data[ Data_Pointer ];
                          Inc( Data_Pointer );
                          If Pred( Data_Pointer ) > Size
                            then
                              My_Result := Invalid_Structure;
                        End;
                    If ( My_Result = 0 ) and Normal and ( Red < 64 ) and ( Green < 64 ) and ( Blue < 64 )
                      then
                        Begin
                          Red := Red shl 2;
                          Blue := Blue shl 2;
                          Green := Green shl 2;
                        End;
                    If My_Result = 0
                      then
                        Begin
                          Colors[ Where ] := Map_Color( Red, Blue, Green );
                          Inc( Where );
                        End;
                  End;
            Inc( Packets );
          End;
        If ( My_Result = 0 ) and Transparent
          then
            Colors[ Transparent_Color ] := Clear;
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
    FLI image line from the line buffer
    data.

***************************************)

    Procedure Decompress_FLI_Line( Var Data: Memory_Byte_Type; Var Data_Pointer: Word_Type;
                                   Var Colors: Color_Array_Type; Var Line_Buffer; Line_Buffer_Size: Word_Type );
      Const
        Title = 'Decompress_FLI_Line';
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Line_Where: Word_Type;
        Packet_Count,
        Packets_In_Line: Byte;
        Size_Count: ShortInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
       {$IfDef Intel32}
        Line_Where := 0;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
             {$IfDef SpeedPascal}
              Asm
               { External initialize }
               { For Packet_Count := 1 to Packets_In_Line do }
                Mov Al, Packets_In_Line
                ClD
                Test Al, Al
                Mov EDi, Data_Pointer
                JLE !Out
                Mov Packet_Count, Al
                !Major_Loop:
               { Internal initialize }
                Mov ESi, Data
                Add ESi, [ EDi ]
                Dec ESi
               { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
                XOr Al, Al
                Sub Al, [ ESi ]
                Mov Size_Count, Al
               { Inc( Data_Pointer ) }
                Inc dword ptr [ EDi ]
                Inc ESi
               { Okay := Line_Where < Line_Buffer_Size }
                Mov EAx, Line_Where
                Cmp EAx, Line_Buffer_Size
                JGE !Exit
               { If Size_Count > 0 }
                Cmp byte ptr Size_Count, 0
                JL !Negative
                JE !Exit
               { Okay := Pred( Line_Where + Size_Count ) <= Line_Buffer_Size }
                MovSX EAx, byte ptr Size_Count
                Mov EDx, EAx
                Add EAx, Line_Where
                Dec EAx
                Cmp EAx, Line_Buffer_Size
                JGE !Exit
               { For Count := 1 to Size_Count do }
                Mov ECx, EDx
                !Inner_Loop1:
               { Line_Data[ Line_Where ] := Colors[ Data[ Data_Pointer ] ] }
                Mov EDi, Colors
                MovZX EBx, byte ptr [ ESi ]
                Mov Al, [ EDi + EBx ]
                Mov EDi, Line_Buffer
                Mov EBx, Line_Where
                Mov [ EDi + EBx ], Al
               { Inc( Data_Pointer ) }
                Mov EDi, Data_Pointer
                Inc ESi
                Inc dword ptr [ EDi ]
               { Inc( Line_Where ) }
                Inc dword ptr Line_Where
                Loop !Inner_Loop1
                Jmp !Exit
                !Negative:
               { Okay := Pred( Line_Where - Size_Count ) <= Line_Buffer_Size }
                MovSX EDx, byte ptr Size_Count
                Mov EAx, Line_Where
                Neg EDx
                Add EAx, EDx
                Dec EAx
                Cmp EAx, Line_Buffer_Size
                JGE !Exit
               { FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] ) }
                Mov ECx, EDx
                Mov EDi, Colors
                MovZX EBx, byte ptr [ ESi ]
                Mov Al, [ EDi + EBx ]
                Mov EDi, Line_Buffer
                Add EDi, Line_Where
                Rep
                  StoSb
               { Line_Where := Line_Where + Size_Count }
               { Inc( Data_Pointer ) }
                Mov EDi, Data_Pointer
                Add Line_Where, EDx
                Inc dword ptr [ EDi ]
                !Exit:
               { End of for loop }
                Dec byte ptr Packet_Count
                JNZ !Major_Loop
                !Out:
              End;
             {$Else}
              Asm
                PushAD
               { External initialize }
               { For Packet_Count := 1 to Packets_In_Line do }
                Mov Al, Packets_In_Line
                Mov EDi, Data_Pointer
                Test Al, Al
                JLE @Out
                Mov Packet_Count, Al
                ClD
                @Major_Loop:
               { Internal initialize }
                Mov ESi, Data
               { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
                XOr Ax, Ax
                Add ESi, [ EDi ]
               { Inc( Data_Pointer ) }
                Inc dword ptr [ EDi ]
                Sub Al, [ ESi - 1 ]
               { Okay := Line_Where < Line_Buffer_Size }
                Mov EBx, Line_Where
                Mov Size_Count, Al
                Cmp EBx, Line_Buffer_Size
                JGE @Exit
               { If Size_Count > 0 }
                Cmp Size_Count, 0
                JL @Negative
                JE @Exit
               { Okay := Pred( Line_Where + Size_Count ) <= Line_Buffer_Size }
                MovSX EAx, Size_Count
                Mov ECx, EAx
                Add EAx, Line_Where
                Dec EAx
                Cmp EAx, Line_Buffer_Size
                JGE @Exit
               { For Count := 1 to Size_Count do }
                @Inner_Loop1:
               { Line_Data[ Line_Where ] := Colors[ Data[ Data_Pointer ] ] }
                Mov EDi, Colors
                MovZX EBx, byte ptr [ ESi ]
                Mov Al, [ EDi + EBx ]
                Mov EDi, Line_Buffer
                Mov EBx, Line_Where
                Mov [ EDi + EBx ], Al
               { Inc( Data_Pointer ) }
                Mov EDi, Data_Pointer
                Inc ESi
                Inc dword ptr [ EDi ]
               { Inc( Line_Where ) }
                Inc Line_Where
                Loop @Inner_Loop1
                Jmp @Exit
                @Negative:
               { Okay := Pred( Line_Where - Size_Count ) <= Line_Buffer_Size }
                MovSX EDx, Size_Count
                Mov EAx, Line_Where
                Neg EDx
                LEA EAx, [ EAx + EDx - 1 ]
                Cmp EAx, Line_Buffer_Size
                JGE @Exit
               { FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] ) }
                Mov EDi, Colors
                MovZX EBx, byte ptr [ ESi ]
                Mov ECx, EDx
                Mov Al, [ EDi + EBx ]
                Mov EDi, Line_Buffer
                Add EDi, Line_Where
                Rep
                  StoSb
               { Line_Where := Line_Where + Size_Count }
               { Inc( Data_Pointer ) }
                Mov EDi, Data_Pointer
                Add Line_Where, EDx
                Inc dword ptr [ EDi ]
                @Exit:
               { End of for loop }
                Dec Packet_Count
                JNZ @Major_Loop
                @Out:
                PopAD
              End;
             {$EndIf} {SP}
            End;
       {$Else}
       {$IfDef Intel16}
        Line_Where := 0;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
              Asm
                Push Ds
               { External initialize }
               { For Packet_Count := 1 to Packets_In_Line do }
                Mov Al, Packets_In_Line
                ClD
                Test Al, Al
                LEs Di, Data_Pointer
                JLE @Out
                Mov Packet_Count, Al
                @Major_Loop:
               { Internal initialize }
                LDs Si, Data
                Add Si, [ Es:Di ]
                Dec Si
               { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
                XOr Al, Al
                Sub Al, [ Ds:Si ]
               { Inc( Data_Pointer ) }
                Inc word ptr [ Es:Di ]
                Mov Size_Count, Al
                Inc Si
               { Okay := Line_Where < Line_Buffer_Size }
                Mov Ax, Line_Where
                Cmp Ax, Line_Buffer_Size
                JGE @Exit
               { If Size_Count > 0 }
                Mov Al, Size_Count
                Cmp Al, 0
                JL @Negative
                JE @Exit
               { Okay := Pred( Line_Where + Size_Count ) <= Line_Buffer_Size }
                XOr Ax, Ax
                Mov Al, Size_Count
                Mov Dx, Ax
                Add Ax, Line_Where
                Dec Ax
                Cmp Ax, Line_Buffer_Size
                JGE @Exit
               { For Count := 1 to Size_Count do }
                Mov Cx, Dx
                @Inner_Loop1:
               { Line_Data[ Line_Where ] := Colors[ Data[ Data_Pointer ] ] }
                XOr Bx, Bx
                LEs Di, Colors
                Mov Bl, [ Ds:Si ]
                Mov Al, [ Es:Di + Bx ]
                LEs Di, Line_Buffer
                Mov Bx, Line_Where
                Mov [ Es:Di + Bx ], Al
               { Inc( Data_Pointer ) }
                LEs Di, Data_Pointer
                Inc Si
                Inc word ptr [ Es:Di ]
               { Inc( Line_Where ) }
                Inc Line_Where
                Loop @Inner_Loop1
                Jmp @Exit
                @Negative:
               { Okay := Pred( Line_Where - Size_Count ) <= Line_Buffer_Size }
                XOr Dx, Dx
                Mov Ax, Line_Where
                Sub Dl, Size_Count
                Add Ax, Dx
                Dec Ax
                Cmp Ax, Line_Buffer_Size
                JGE @Exit
               { FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] ) }
                Mov Cx, Dx
                XOr Bx, Bx
                LEs Di, Colors
                Mov Bl, [ Ds:Si ]
                Mov Al, [ Es:Di + Bx ]
                LEs Di, Line_Buffer
                Add Di, Line_Where
                Rep
                  StoSB
               { Line_Where := Line_Where + Size_Count }
               { Inc( Data_Pointer ) }
                LEs Di, Data_Pointer
                Add Line_Where, Dx
                Inc word ptr [ Es:Di ]
                @Exit:
               { End of for loop }
                Dec Packet_Count
                JNZ @Major_Loop
                @Out:
                Pop Ds
              End;
            End;
       {$Else}
       {$IfDef AMD64}
        Line_Where := 0;
        If Line_Where < Line_Buffer_Size
          then
            Begin
              Packets_In_Line := Data[ Data_Pointer ];
              Inc( Data_Pointer );
              Asm
               { External initialize }
               { For Packet_Count := 1 to Packets_In_Line do }
                Mov Al, Packets_In_Line
                Mov RDi, Data_Pointer
                Test Al, Al
                JLE @Out
                Mov Packet_Count, Al
                Mov R8, Colors
                Mov R9, Line_Buffer
                Mov R10, Data
                ClD
                @Major_Loop:
               { Internal initialize }
                Mov EAx, [ RDi ]
                LEA RAx, [ EAx ]
                LEA RSi, [ R10 + RAx ]
               { Size_Count := -ShortInt( Data[ Data_Pointer ] ) }
                Mov Al, [ RSi - 1 ]
                Neg Al
               { Inc( Data_Pointer ) }
                Inc dword ptr [ RDi ]
               { Okay := Line_Where < Line_Buffer_Size }
                Mov EBx, Line_Where
                Mov Size_Count, Al
                Cmp EBx, Line_Buffer_Size
                JGE @Exit
               { If Size_Count > 0 }
                Cmp Size_Count, 0
                JL @Negative
                JE @Exit
               { Okay := Pred( Line_Where + Size_Count ) <= Line_Buffer_Size }
                MovSX RAx, Size_Count
                Mov RCx, RAx
                Add EAx, Line_Where
                Dec EAx
                Cmp EAx, Line_Buffer_Size
                JGE @Exit
               { For Count := 1 to Size_Count do }
                @Inner_Loop1:
               { Line_Data[ Line_Where ] := Colors[ Data[ Data_Pointer ] ] }
                MovZX RBx, byte ptr [ RSi ]
                Mov Al, [ R8 + RBx ]
                Mov EBx, Line_Where
               { Inc( Data_Pointer ) }
                Mov RDi, Data_Pointer
                Mov [ R9 + RBx ], Al
                Inc RSi
                Inc dword ptr [ RDi ]
               { Inc( Line_Where ) }
                Inc Line_Where
                Loop @Inner_Loop1
                Jmp @Exit
                @Negative:
               { Okay := Pred( Line_Where - Size_Count ) <= Line_Buffer_Size }
                MovSX RDx, Size_Count
                Mov EAx, Line_Where
                Neg RDx
                LEA EAx, [ EAx + EDx - 1 ]
                Cmp EAx, Line_Buffer_Size
                JGE @Exit
               { FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] ) }
                Mov EDi, Line_Where
                MovZX RBx, byte ptr [ RSi ]
                LEA RDi, [ EDi ]
                Mov Al, [ R8 + RBx ]
                Mov RCx, RDx
                Add RDi, R9
                Rep
                  StoSB
               { Line_Where := Line_Where + Size_Count }
               { Inc( Data_Pointer ) }
                Mov RDi, Data_Pointer
                Add Line_Where, EDx
                Inc dword ptr [ RDi ]
                @Exit:
               { End of for loop }
                Dec Packet_Count
                JNZ @Major_Loop
                @Out:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
            End;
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
                Cmp R3, #0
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
                LdRB R2, [ R5, R0 ]
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub R0, R8, #1
               (* Inc( Line_Where ) *)
                Add R8, R8, #1
                StRB R2, [ R7, R0 ]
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
                LdRB R2, [ R5, R0 ]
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
                StRB R2, [ R4, R0 ]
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
                Sub X0, X1, #1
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
                LdRB W2, [ X5, X0 ]
               (* Line_Data[ Line_Where ] := Pixel *)
                Sub X0, X8, #1
               (* Inc( Line_Where ) *)
                Add X8, X8, #1
                StRB W2, [ X7, X0 ]
               (* Dec( Count ) *)
                SubS X3, X3, #1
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
                LdRB W2, [ X5, X0 ]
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
                StRB W2, [ X7, X0 ]
               (* Dec( Count ) *)
                SubS X3, X3, #1
                B.Gt .LRepeat2
                .LDone2:
                Add W9, W9, #1
                B .LRepeat0
                .LOut:
                StR W8, Line_Where
              End [ 'X0', 'X1', 'W2', 'X3', 'W4', 'X5', 'X6', 'X7', 'X8', 'W9', 'W10', 'X11' ];
             {$Else}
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
                            Move( Data[ Data_Pointer ], Line_Data[ Line_Where ], Size_Count );
                            Inc( Data_Pointer, Size_Count );
                            Map_To_Color( Line_Data[ Line_Where ], Size_Count, Colors );
                            Inc( Line_Where, Size_Count );
                          End
                        else
                          Begin
                            If ( Line_Where - Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := -Pred( Line_Buffer_Size - Line_Where );
                            FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] );
                            Inc( Line_Where, -Size_Count );
                            Inc( Data_Pointer );
                          End;
                End;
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
                            Move( Data[ Data_Pointer ], Line_Data[ Line_Where ], Size_Count );
                            Inc( Data_Pointer, Size_Count );
                            Map_To_Color( Line_Data[ Line_Where ], Size_Count, Colors );
                            Inc( Line_Where, Size_Count );
                          End
                        else
                          Begin
                            If ( Line_Where - Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := -Pred( Line_Buffer_Size - Line_Where );
                            FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] );
                            Inc( Line_Where, -Size_Count );
                            Inc( Data_Pointer );
                          End;
                End;
            End;
       {$EndIf} {Arm}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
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
                            Move( Data[ Data_Pointer ], Line_Data[ Line_Where ], Size_Count );
                            Inc( Data_Pointer, Size_Count );
                            Map_To_Color( Line_Data[ Line_Where ], Size_Count, Colors );
                            Inc( Line_Where, Size_Count );
                          End
                        else
                          Begin
                            If ( Line_Where - Size_Count ) > Line_Buffer_Size
                              then
                                Size_Count := -Pred( Line_Buffer_Size - Line_Where );
                            FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Data_Pointer ] ] );
                            Inc( Line_Where, -Size_Count );
                            Inc( Data_Pointer );
                          End;
                End;
            End;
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

    Function Decompress_FLI_Skip_Line( Var Data: Memory_Byte_Type; Var Where: Word_Type; Var Colors: Color_Array_Type;
                                       Var Line_Buffer; Line_Buffer_Size, Size: Word_Type ): Boolean;
     {$IfDef Optimize}
     {$IfDef Intel16}
      Assembler;
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Line_Where: Word_Type;
        Packet_Count,
        Packets_In_Line: Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Asm
        ClD
        Push Ds
       { Line_Where := 0 }
        Mov Line_Where, 0
       { Okay := ( Line_Where < Line_Buffer_Size ) and ( Where < Size ) }
        Mov Ax, Line_Where
        Cmp Ax, Line_Buffer_Size
        LEs Di, Where
        JGE @Exit
        Mov Ax, Size
        Cmp [ Es:Di ], Ax
        JGE @Exit
       { Packets_In_Line := Data[ Where ] }
        LDs Si, Data
        XOr Cx, Cx
        Add Si, [ Es:Di ]
        Dec Si
        Mov Cl, [ Ds:Si ]
       { Inc( Where ) }
        Inc word ptr [ Es:Di ]
        Mov Packets_In_Line, Cl
        Inc Si
       { For Packet_Count := 1 to Packets_In_Line do }
        JCxZ @Over
        @Count_Loop:
       { If Where >= Size then exit }
        Mov Ax, Size
        Cmp [ Es:Di ], Ax
        JGE @Exit
       { Line_Where := Line_Where + Data[ Where ] }
        XOr Ax, Ax
        Mov Al, [ Ds:Si ]
        Add Line_Where, Ax
       { Inc( Where ) }
        Inc Si
        Inc word ptr [ Es:Di ]
       { Size_Count := ShortInt( Data[ Where ] ) }
        Mov Al, [ Ds:Si ]
       { Inc( Where ) }
        Inc word ptr [ Es:Di ]
        Mov Size_Count, Al
        Inc Si
       { Okay := ( Line_Where < Line_Buffer_Size ) and ( Where <= Size ) }
        Mov Ax, Line_Where
        Cmp Ax, Line_Buffer_Size
        JGE @Exit
        Mov Ax, Size
        Cmp [ Es:Di ], Ax
        JG @Exit
       { If Size_Count > 0 }
        Mov Al, Size_Count
        Cmp Al, 0
        JL @Negative
        JE @Small_Jump_Point
       { Okay := Pred( Line_Where + Size_Count ) <= Line_Buffer_Size }
        XOr Ax, Ax
        Mov Al, Size_Count
        Mov Dx, Ax
        Add Ax, Line_Where
        Dec Ax
        Cmp Ax, Line_Buffer_Size
        JGE @Exit
       { For Count := 1 to Size_Count do }
        Push Cx
        Mov Cx, Dx
        @Inner_Loop1:
       { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
        XOr Bx, Bx
        Mov Bl, [ Ds:Si ]
        LEs Di, Colors
        Mov Al, [ Es:Di + Bx ]
        LEs Di, Line_Buffer
        Mov Bx, Line_Where
        Mov [ Es:Di + Bx ], Al
       { Inc( Where ) }
        LEs Di, Where
        Inc Si
        Inc word ptr [ Es:Di ]
       { Inc( Line_Where ) }
        Inc Line_Where
        Loop @Inner_Loop1
        Pop Cx
        @Small_Jump_Point:
        Loop @Count_Loop
        @Over:
        Jmp @Exit
        @Negative:
       { Okay := ( Pred( Line_Where - Size_Count ) <= Line_Buffer_Size ) and ( Where <= Size ) }
        XOr Dx, Dx
        Sub Dl, Size_Count
        Mov Ax, Line_Where
        Add Ax, Dx
        Dec Ax
        Cmp Ax, Line_Buffer_Size
        JGE @Exit
        Mov Ax, Size
        Cmp [ Es:Di ], Ax
        JG @Exit
       { FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Where ] ] ) }
        Push Cx
        Mov Cx, Dx
        XOr Bx, Bx
        LEs Di, Colors
        Mov Bl, [ Ds:Si ]
        Mov Al, [ Es:Di + Bx ]
        LEs Di, Line_Buffer
        Add Di, Line_Where
        Rep
          StoSB
        Pop Cx
       { Line_Where := Line_Where - Size_Count }
        Add Line_Where, Dx
       { Inc( Where ) }
        LEs Di, Where
        Inc Si
        Inc word ptr [ Es:Di ]
        Jmp @Small_Jump_Point
        @Exit:
        XOr Ax, Ax
        Pop Ds
      End;
     {$Else}
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Line_Where: Word_Type;
        Size_Count: ShortInt;
        Count,
        Pixel,
        Packet_Count,
        Packets_In_Line: Byte;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_FLI_Skip_Line starting' );
       {$EndIf}
       {$IfDef Arm}
        Line_Where := 1;
        Okay := ( Line_Where < Line_Buffer_Size ) and ( Where <= Size );
        If Okay
          then
            Begin
              Packets_In_Line := Data[ Where ];
              Inc( Where );
              Okay := Pred( Where ) <= Size;
            End;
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
              Add X2, X2, X0
             (* Inc( Where ) *)
              Add X3, X3, #1
              StR W2, Line_Where
              StR W3, [ X4 ]
             (* Okay := Pred( Where ) <= Size *)
              LdR W1, Size
              Sub X0, X3, #1
              Cmp X0, X1
              CSet W0, LE
              StRB W0, Okay
             (* If Okay then *)
              B.Gt .LOver1
             (* Size_Count := ShortInt( Data[ Where ] ) *)
              Sub X1, X3, #1
              LdRSB X8, [ X6, X1 ]
             (* Inc( Where ) *)
              Add X3, X3, #1
              StRB W8, Size_Count
             (* Okay := ( Line_Where < Line_Buffer_Size ) and ( Pred( Where ) <= Size ) *)
              LdR W6, Line_Buffer_Size
              StR W3, [ X4 ]
              Cmp W2, W6
              CSet X0, Lt
              B.GE .LOver2
              LdR W2, Size
              Sub X3, X3, #1
              Cmp X3, X2
              B.LE .LOver2
              Mov W0, False
              .LOver2:
              StRB W0, Okay
              .LOver1:
            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X6', 'X8' ];
           {$Else}
            Unfinished.
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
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
                              LdR R7, Line_Data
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
                              LdRB R0, [ R5, R0 ]
                             (* Line_Data[ Line_Where ] := Pixel *)
                              Sub R1, R9, #1
                             (* Inc( Line_Where ) *)
                              Add R9, R9, #1
                              StRB R0, [ R7, R1 ]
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
                              Mov X3, XZR
                             (* While Count < Size_Count do *)
                              LdR X4, Where
                              LdR X5, Colors
                              LdR X6, Data
                              LdR X7, Line_Buffer
                              LdRSB X8, Size_Count
                              LdR W9, Line_Where
                              LdR W2, [ X4 ]
                              .LRepeat:
                              Cmp X3, X8
                              B.GE .LOut
                             (* Pixel := Colors[ Data[ Where ] ] *)
                              Sub X1, X2, #1
                              LdRB W0, [ X6, X1 ]
                             (* Inc( Where ) *)
                              Add X2, X2, #1
                              LdRB W0, [ X5, X0 ]
                             (* Line_Data[ Line_Where ] := Pixel *)
                              Sub X1, X9, #1
                             (* Inc( Line_Where ) *)
                              Add X9, X9, #1
                              StRB W0, [ X7, X1 ]
                             (* Inc( Count ) *)
                              Add X3, X3, #1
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
                                        LdR R7, Line_Data
                                       (* Pixel := Colors[ Data[ Where ] ] *)
                                        Sub R0, R1, #1
                                        LdRB R0, [ R6, R0 ]
                                       (* Inc( Where ) *)
                                        Add R1, R1, #1
                                        LdRB R0, [ R5, R0 ]
                                       (* Line_Data[ Line_Where ] := Pixel *)
                                        Sub R3, R2, #1
                                       (* Inc( Line_Where ) *)
                                        Add R2, R2, #1
                                        StRB R0, [ R7, R3 ]
                                        StR R1, [ R4 ]
                                        StR R2, Line_Where
                                      End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ]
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
                                        Add X1, X1, #1
                                        LdRB W0, [ X5, X0 ]
                                       (* Line_Data[ Line_Where ] := Pixel *)
                                        Sub X3, X2, #1
                                       (* Inc( Line_Where ) *)
                                        Add X2, X2, #1
                                        StRB W0, [ X7, X3 ]
                                        StR W1, [ X4 ]
                                        StR W2, Line_Where
                                      End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ]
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
                        LdRB R2, [ R5, R0 ]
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
                       (* Inc( Line_Where ) *)
                        Add R5, R5, #1
                        StRB R2, [ R4, R1 ]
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
                        LdRB W2, [ X5, X0 ]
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
                        StRB W2, [ X4, X1 ]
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
        Line_Where := 1;
        Okay := ( Line_Where < Line_Buffer_Size ) and ( Where <= Size );
        If Okay
          then
            Begin
              Packets_In_Line := Data[ Where ];
              Inc( Where );
              Okay := Pred( Where ) <= Size;
            End;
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
                      If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and
                         ( Pred( Where + Size_Count ) <= Size )
                        then
                          Begin
                           {$IfDef AMD64}
                            Asm
                             { For Count := 0 to Size_Count Do }
                              MovZX RCx, Size_Count
                              Mov R8, Where
                              Mov RDx, Colors
                              Mov RSi, Data
                              JRCXZ @Out
                              Mov R9d, Line_Where
                              Mov EBx, [ R8 ]
                              Mov RDi, Line_Buffer
                              LEA R9, [ R9d ]
                              LEA RBx, [ EBx ]
                              @LRepeat:
                             { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
                              MovZX RAx, byte ptr [ RSi + RBx - 1 ]
                             { Inc( Where ) }
                              Inc RBx
                              Mov Al, [ RDx + RAx ]
                              Mov [ RDi + R9 - 1 ], Al
                             { Inc( Line_Where ) }
                              Inc R9
                              Loop @LRepeat
                              @Out:
                              Mov [ R8 ], EBx
                              Mov Line_Where, R9d
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
                           {$Else}
                           {$IfDef Intel32}
                            Count := 0;
                            While Count < Size_Count do
                              Begin
                                Line_Data[ Line_Where ] := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Inc( Line_Where );
                                Inc( Count );
                              End;
                           {$Else}
                            Move( Data[ Where ], Line_Data[ Line_Where ], Size_Count );
                            Inc( Where, Size_Count );
                            Map_To_Color( Line_Data[ Line_Where ], Size_Count, Colors );
                            Inc( Line_Where, Size_Count );
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End
                        else
                          Begin
                            Count := 0;
                            While Okay and ( Count < Size_Count ) do
                              Begin
                                If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size )
                                  then
                                    Line_Data[ Line_Where ] := Colors[ Data[ Where ] ]
                                  else
                                    Okay := False;
                                Inc( Where );
                                Inc( Line_Where );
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
                               {$IfDef AMD64}
                                Asm
                                 { Pixel := Colors[ Data[ Where ] ] }
                                  Mov RBx, Where
                                  Mov RDx, Data
                                  Mov EAx, [ RBx ]
                                  Mov RCx, Colors
                                  MovZX RAx, byte ptr [ RDx + RAx - 1 ]
                                 { Inc( Where ) }
                                  Inc dword ptr [ RBx ]
                                  Mov Al, [ RCx + RAx ]
                                 { Count := -Size_Count }
                                  MovSX RCx, Size_Count
                                  Neg RCx
                                 { FillChar( Line_Data[ Line_Where ], Count, Pixel ) }
                                  JRCxZ @Over
                                  Mov EDi, Line_Where
                                  Mov RDx, RCx
                                  LEA RDi, [ EDi - 1 ]
                                  Add RDi, Line_Buffer
                                  Rep
                                    StoSB
                                 { Inc( Line_Where, Count ) }
                                  Add Line_Where, EDx
                                  @Over:
                                End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RDi' ];
                               {$Else}
                               {$IfDef Intel32}
                               {$IfDef SpeedPascal}
                                Pixel := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Count := -Size_Count;
                                FillChar( Line_Data[ Line_Where ], Count, Pixel );
                                Inc( Line_Where, Count );
                               {$Else}
                                Asm
                                  PushAD
                                 { Pixel := Colors[ Data[ Where ] ] }
                                  Mov EBx, Where
                                  Mov EDx, Data
                                  Mov EAx, [ EBx ]
                                  Mov ECx, Colors
                                  MovZX EAx, byte ptr [ EDx + EAx - 1 ]
                                 { Inc( Where ) }
                                  Inc dword ptr [ EBx ]
                                  Mov Al, [ ECx + EAx ]
                                 { Count := -Size_Count }
                                  MovSX ECx, Size_Count
                                  Neg ECx
                                 { FillChar( Line_Data[ Line_Where ], Count, Pixel ) }
                                  JECxZ @Over
                                  Mov EDi, Line_Where
                                  Mov EDx, ECx
                                  Dec EDi
                                  Add EDi, Line_Buffer
                                  Rep
                                    StoSB
                                 { Inc( Line_Where, Count ) }
                                  Add Line_Where, EDx
                                  @Over:
                                  PopAD
                                End;
                               {$EndIf} {SP}
                               {$Else}
                                FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Where ] ] );
                                Dec( Line_Where, Size_Count );
                                Inc( Where );
                               {$EndIf} {Intel32}
                               {$EndIf} {AMD64}
                              End
                        End;
            If Okay
              then
                Okay := Where <= Size;
            Inc( Packet_Count );
          End;
       {$EndIf} {Arm}
       { Set the return value }
        Decompress_FLI_Skip_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Decompress_FLI_Skip_Line finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$Else}
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Line_Where: Word_Type;
        Count,
        Size_Count: ShortInt;
        Packet_Count,
        Packets_In_Line: Byte;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decompress_FLI_Skip_Line starting' );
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
                      If ( Pred( Line_Where + Size_Count ) <= Line_Buffer_Size ) and
                         ( Pred( Where + Size_Count ) <= Size )
                        then
                          Begin
                            Move( Data[ Where ], Line_Data[ Line_Where ], Size_Count );
                            Inc( Where, Size_Count );
                            Map_To_Color( Line_Data[ Line_Where ], Size_Count, Colors );
                            Inc( Line_Where, Size_Count );
                          End
                        else
                          Begin
                            Count := 0;
                            While Okay and ( Count < Size_Count ) do
                              Begin
                                If ( Line_Where <= Line_Buffer_Size ) and ( Where <= Size )
                                  then
                                    Line_Data[ Line_Where ] := Colors[ Data[ Where ] ]
                                  else
                                    Okay := False;
                                Inc( Where );
                                Inc( Line_Where );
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
                                FillChar( Line_Data[ Line_Where ], -Size_Count, Colors[ Data[ Where ] ] );
                                Dec( Line_Where, Size_Count );
                                Inc( Where );
                              End
                        End;
            If Okay
              then
                Okay := Where <= Size;
            Inc( Packet_Count );
          End;
       { Set the return code }
        Decompress_FLI_Skip_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Decompress_FLI_Skip_Line finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Word decompress FLI line.

    This procedure decompresses a single
    line of a frame update.

***************************************)

    Procedure Word_Decompress_FLI_Line( Var Data: Memory_Byte_Type; Var Where: LongInt;
                                        Var Colors: Color_Array_Type; Var Line_Buffer; Line_Buffer_Size: LongInt );
     {$IfNDef Optimize}
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Hold,
        Count,
        Line_Where: LongInt;
        Packet_Count,
        Packets_In_Line: Integer;
        Stuff: Word;
        Last_Byte: Byte;
        Filler: packed Array[ 1 .. 2 ] of Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Word_Decompress_FLI_Line starting' );
       {$EndIf}
        Line_Where := 1;
        Okay := Line_Where < Line_Buffer_Size;
        Packets_In_Line := $FF;
        Last_Byte := 0;
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; { case }
        Until Packets_In_Line <> $FF;
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Inc( Line_Where, Data[ Where ] );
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
                            Hold := LongInt( Size_Count ) * 2 ;
                            If ( Line_Where + Hold ) <= Line_Buffer_Size
                              then
                                Begin
                                  Move( Data[ Where ], Line_Data[ Line_Where ], Hold );
                                  Map_To_Color( Line_Data[ Line_Where ], Hold, Colors );
                                  Inc( Where, Hold );
                                  Inc( Line_Where, Hold );
                                End
                              else
                                For Count := 1 to Hold do
                                  If Okay
                                    then
                                      Begin
                                        Line_Data[ Line_Where ] := Colors[ Data[ Where ] ];
                                        Inc( Where );
                                        Inc( Line_Where );
                                        Okay := Line_Where < Line_Buffer_Size;
                                      End
                          End
                        else
                          Begin
                            Hold := LongInt( -Size_Count ) * 2;
                            Okay := ( Line_Where + Hold ) <= Line_Buffer_Size;
                            If Okay
                              then
                                Begin
                                  Filler[ 1 ] := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  Filler[ 2 ] := Colors[ Data[ Where ] ];
                                  Inc( Where );
                                  FillWord2( Line_Data[ Line_Where ], Hold, Word( Filler ) );
                                  Inc( Line_Where, Hold );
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
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Word_Decompress_FLI_Line finished, result is', Okay );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Count,
        Line_Where: LongInt;
        Packet_Count,
        Packets_In_Line: Integer;
        Stuff: Word;
        Last_Byte: Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Asm
       { Line_Where := 1 }
        Mov Line_Where, 1
        ClD
       { Okay := Line_Where < Line_Buffer_Size }
        Mov EBx, Line_Where
        Mov Okay, 1
        Cmp EBx, Line_Buffer_Size
        JL !SkipA
        Mov Okay, 0
        !SkipA:
       { Packets_In_Line := $FF }
        Mov Packets_In_Line, $FF
       { Last_Byte := 0 }
        Mov byte ptr Last_Byte, 0
       { Repeat }
        !Small_Repeat:
       { Stuff := Get_Word( Data[ Where ] ) }
       { Inc( Where, SizeOf( Word ] ) }
        Mov ESi, Where
        Mov EBx, [ ESi ]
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
        And Ax, $FF
        Mov Last_Byte, Al
       { End case}
        !Over2:
       { Until Packets_In_Line <> $FF }
        Cmp Packets_In_Line, $FF
        JE !Small_Repeat
        Mov EDi, Line_Buffer
        Add EDi, Line_Where
       { Packet_Count := 0 }
        Mov Packet_Count, 0
        Dec EDi
       { While Okay and ( Packet_Count < Packets_In_Line ) do }
        !Big_Loop:
        Cmp Okay, 0
        JE !End_Loop
        Mov Ax, Packet_Count
        Cmp Ax, Packets_In_Line
        JGE !End_Loop
       { Line_Where := Line_Where + Data[ Where ] }
       { Inc( Where ) }
        Mov ESi, Where
        Mov EBx, [ ESi ]
        Inc dword ptr [ ESi ]
        Dec EBx
        Mov ESi, Data
        MovZX EAx, byte ptr [ ESi + EBx ]
        Add Line_Where, EAx
        Add EDi, EAx
       { Okay := Line_Where < Line_Buffer_Size }
        Mov EBx, Line_Where
        Mov Okay, 1
        Cmp EBx, Line_Buffer_Size
        JL !Skip0
        Mov Okay, 0
        Jmp !Skip
        !Skip0:
       {If Okay then }
       { Size_Count := ShortInt( Data[ Where ] ) }
       { Inc( Where ) }
        Mov ESi, Where
        Mov EBx, [ ESi ]
        Inc dword ptr [ ESi ]
        Mov ESi, Data
        Dec EBx
        Mov Al, [ ESi + EBx ]
        Mov Size_Count, Al
       { If Size_Count <> 0 then }
       { If Size_Count > 0 then }
        Cmp Al, 0
        JE !Skip
        JL !Over
       { Count := LongInt( Size_Count ) }
        MovSX ECx, Al
       { While Okay and ( Count > 0 ) do }
        Cmp ECx, 0
        JLE !Skip
        !Repeat0:
       { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
        Mov ESi, Where
        Mov EBx, [ ESi ]
        Mov ESi, Data
        Dec EBx
        Mov Ax, [ ESi + EBx ]
        Mov ESi, Colors
        MovZX EBx, Al
        Mov Al, [ ESi + EBx ]
        MovZX EBx, Ah
        Mov Ah, [ ESi + EBx ]
        StoSW
       { Inc( Where, 2 ) }
        Mov ESi, Where
        Add dword ptr [ ESi ], 2
       { Inc( Line_Where, 2 ) }
        Add Line_Where, 2
       { Okay := Line_Where < Line_Buffer_Size }
        Mov EBx, Line_Where
        Mov Okay, 1
        Cmp EBx, Line_Buffer_Size
        JL !Skip1
        Mov Okay, 0
        Jmp !Skip
        !Skip1:
       { Dec( Count ) }
        Loop !Repeat0
        Jmp !Skip
       { else }
        !Over:
       { Filler[ 1 ] := Colors[ Data[ Where ] ] }
       { Filler[ 2 ] := Colors[ Data[ Where + 1 ] ] }
       { Inc( Where, 2 ) }
        Mov ESi, Where
        Mov EBx, [ ESi ]
        Add dword ptr [ ESi ], 2
        Mov ESi, Data
        Dec EBx
        Mov Ax, [ ESi + EBx ]
        Mov ESi, Colors
        MovZX EBx, Ah
        Mov Ah, [ ESi + EBx ]
        MovZX EBx, Al
        Mov Al, [ ESi + EBx ]
       { Count := LongInt( -Size_Count ) }
        MovSX ECx, byte ptr Size_Count
        Neg ECx
        Mov EBx, Line_Where
       { While Okay and ( Count > 0 ) do }
        Cmp Okay, 0
        JE !Done1
        Cmp ECx, 0
        JLE !Done1
        !Repeat1:
       { Line_Data[ Line_Where ] := Filler[ 1 ] }
       { Line_Data[ Line_Where + 1 ] := Filler[ 2 ] }
        StoSW
       { Inc( Line_Where, 2 ) }
        Add EBx, 2
       { Okay := Line_Where < Line_Buffer_Size }
        Mov Okay, 1
        Cmp EBx, Line_Buffer_Size
        JL !Skip3
        Mov Okay, 0
        Jmp !Done1
        !Skip3:
       { Dec( Count ) }
        Loop !Repeat1
        !Done1:
        Mov Line_Where, EBx
        !Skip:
       { Inc( Packet_Count ) }
        Inc word ptr Packet_Count
       { End while }
        Jmp !Big_Loop
        !End_Loop:
       { If Okay and ( Last_Byte <> 0 ) then }
        Cmp Okay, 0
        JE !Skip_Last
        MovZX EBx, byte ptr Last_Byte
        Test EBx, EBx
        JZ !Skip_Last
       { Line_Data[ Line_Where ] := Colors[ Last_Byte ] }
        Mov ESi, Colors
        Mov Al, [ ESi + EBx ]
        Mov [ EDi ], Al
        !Skip_Last:
      End;
     {$Else}
      Var
        Line_Where: LongInt;
        Packet_Count,
       {$IfDef Delphi}
        Packets_In_Line: SmallInt;
       {$Else}
        Packets_In_Line: Integer;
       {$EndIf} {D}
        Stuff: Word;
        Last_Byte: Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Begin
        Asm
          PushAD
         { Line_Where := 1 }
          Mov Line_Where, 1
          ClD
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EBx, Line_Where
         { Packets_In_Line := $FF }
          Mov Packets_In_Line, $FF
          Cmp EBx, Line_Buffer_Size
          SetL Okay
         { Last_Byte := 0 }
          Mov Last_Byte, 0
         { Repeat }
          @Small_Repeat:
         { Stuff := Get_Word( Data[ Where ] ) }
         { Inc( Where, SizeOf( Word ] ) }
          Mov ESi, Where
          Mov EDi, Data
          Mov EBx, [ ESi ]
          Mov Ax, [ EDi + EBx - 1 ]
          Add dword ptr [ ESi ], 2
          Mov Stuff, Ax
         { Case Stuff and $C000 of }
          And Ax, $C000
         { 0: Packets_In_Line := Integer( Stuff ) }
          Mov Bx, Stuff
          Test Ax, Ax
          JNZ @Over1
          Mov Packets_In_Line, Bx
          Jmp @Over2
          @Over1:
         { $8000: Last_Byte := Stuff and $FF }
          Cmp Ax, $8000
          JNE @Over2
{     And Bx, $FF }
          Mov Last_Byte, Bl
         { End case}
          @Over2:
         { Until Packets_In_Line <> $FF }
          Cmp Packets_In_Line, $FF
          JE @Small_Repeat
          Mov EDi, Line_Buffer
         { Packet_Count := 0 }
          Mov Packet_Count, 0
          Add EDi, Line_Where
          Dec EDi
         { While Okay and ( Packet_Count < Packets_In_Line ) do }
          @Big_Loop:
          Cmp Okay, False
          JE @End_Loop
          Mov Ax, Packet_Count
          Cmp Ax, Packets_In_Line
          JGE @End_Loop
         { Line_Where := Line_Where + Data[ Where ]; Inc( Where ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          MovZX EAx, byte ptr [ ESi + EBx - 1 ]
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EBx, Line_Where
          Add Line_Where, EAx
          Add EDi, EAx
          Cmp EBx, Line_Buffer_Size
          SetL Okay
          JNL @Skip
         {If Okay then }
         { Size_Count := ShortInt( Data[ Where ] ) }
         { Inc( Where ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Inc dword ptr [ ESi ]
          Mov ESi, Data
          Mov Al, [ ESi + EBx - 1 ]
          Mov Size_Count, Al
         { If Size_Count <> 0 then }
         { If Size_Count > 0 then }
          Test Al, Al
          JE @Skip
          JL @Over
         { Count := LongInt( Size_Count ) }
          MovSX ECx, Al
         { While Okay and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip
          @Repeat0:
         { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Mov ESi, Data
          Mov Ax, [ ESi + EBx - 1 ]
          Mov ESi, Colors
          MovZX EBx, Al
          Mov Al, [ ESi + EBx ]
          MovZX EBx, Ah
          Mov Ah, [ ESi + EBx ]
          StoSW
         { Inc( Where, 2 ) }
          Mov ESi, Where
         { Inc( Line_Where, 2 ) }
          Add Line_Where, 2
          Add dword ptr [ ESi ], 2
         { Okay := Line_Where < Line_Buffer_Size }
          Mov EBx, Line_Where
          Cmp EBx, Line_Buffer_Size
          SetL Okay
          JNL @Skip
         { Dec( Count ) }
          Loop @Repeat0
          Jmp @Skip
         { else }
          @Over:
         { Filler[ 1 ] := Colors[ Data[ Where ] ] }
         { Filler[ 2 ] := Colors[ Data[ Where + 1 ] ] }
         { Inc( Where, 2 ) }
          Mov ESi, Where
          Mov EBx, [ ESi ]
          Add dword ptr [ ESi ], 2
          Mov ESi, Data
          Mov Ax, [ ESi + EBx - 1 ]
          Mov ESi, Colors
          MovZX EBx, Ah
          Mov Ah, [ ESi + EBx ]
          MovZX EBx, Al
          Mov Al, [ ESi + EBx ]
         { Count := LongInt( -Size_Count ) }
          MovSX ECx, Size_Count
          Mov EBx, Line_Where
          Neg ECx
         { While Okay and ( Count > 0 ) do }
          Cmp Okay, False
          JE @Done1
          Test ECx, ECx
          JLE @Done1
          @Repeat1:
         { Line_Data[ Line_Where ] := Filler[ 1 ]; Line_Data[ Line_Where + 1 ] := Filler[ 2 ] }
          StoSW
         { Inc( Line_Where, 2 ) }
          Add EBx, 2
         { Okay := Line_Where < Line_Buffer_Size }
          Cmp EBx, Line_Buffer_Size
          SetL Okay
          JNL @Done1
         { Dec( Count ) }
          Loop @Repeat1
          @Done1:
          Mov Line_Where, EBx
          @Skip:
         { Inc( Packet_Count ) }
          Inc Packet_Count
         { End while }
          Jmp @Big_Loop
          @End_Loop:
         { If Okay and ( Last_Byte <> 0 ) then }
          Cmp Okay, False
          JE @Skip_Last
          MovZX EBx, Last_Byte
          Test EBx, EBx
          JZ @Skip_Last
         { Line_Data[ Line_Where ] := Colors[ Last_Byte ] }
          Mov ESi, Colors
          Mov Al, [ ESi + EBx ]
          Mov [ EDi ], Al
          @Skip_Last:
          PopAD
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Count,
        Line_Where: LongInt;
        Packet_Count,
        Packets_In_Line: Integer;
        Stuff: Word;
        Last_Byte: Byte;
        Filler: packed Array[ 1 .. 2 ] of Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Asm
        Push Ds
       { Line_Where := 1 }
        Mov word ptr Line_Where, 1
        Mov word ptr Line_Where + 2, 0
       { Okay := Line_Where < Line_Buffer_Size }
        Mov Bx, word ptr Line_Where + 2
        Mov Okay, True
        Cmp Bx, word ptr Line_Buffer_Size + 2
        JL @Skip0
        JG @Make_False0
        Mov Bx, word ptr Line_Where
        Cmp Bx, word ptr Line_Buffer_Size
        JB @Skip0
        @Make_False0:
        Mov Okay, False
        @Skip0:
       { Packets_In_Line := $FF }
        Mov Packets_In_Line, $FF
       { Last_Byte := 0 }
        Mov Last_Byte, 0
       { Repeat }
        @Small_Repeat:
       { Stuff := Get_Word( Data[ Where ] ) }
       { Inc( Where, SizeOf( Word ) ) }
        LDs Si, Where
        Mov Bx, [ Ds:Si ]
        Add word ptr [ Ds:Si ], 2
        AdC word ptr [ Ds:Si + 2 ], 0
        LDs Si, Data
        Dec Bx
        Mov Ax, [ Ds:Si + Bx ]
        Mov Stuff, Ax
       { Case Stuff and $C000 of }
        And Ax, $C000
       { 0: Packets_In_Line := Integer( Stuff ) }
        Test Ax, Ax
        JNZ @Skip01
        Mov Ax, Stuff
        Mov Packets_In_Line, Ax
        Jmp @Skip02
        @Skip01:
       { $8000: Last_Byte := Stuff and $FF }
        Cmp Ax, $8000
        JNE @Skip02
        Mov Al, $FF
        And Al, byte ptr Stuff
        Mov Last_Byte, Al
        @Skip02:
       { End case }
       { Until Packets_In_Line <> $FF }
        Cmp Packets_In_Line, $FF
        JE @Small_Repeat;
       { Packet_Count := 0 }
        Mov Packet_Count, 0
        LEs Di, Line_Buffer
        Add Di, word ptr Line_Where
        Dec Di
       { While Okay and ( Packet_Count < Packets_In_Line ) do }
        Cmp Okay, 0
        JE @Out_Of_Loop
        @Big_Loop:
        Mov Ax, Packet_Count
        Cmp Ax, Packets_In_Line
        JGE @Out_Of_Loop
       { Line_Where := Line_Where + Data[ Where ] }
       { Inc( Where ) }
        LDs Si, Where
        Mov Bx, [ Ds:Si ]
        Add word ptr [ Ds:Si ], 1
        AdC word ptr [ Ds:Si + 2 ], 0
        LDs Si, Data
        Dec Bx
        XOr Ah, Ah
        Mov Al, [ Ds:Si + Bx ]
        Add word ptr Line_Where, Ax
        AdC word ptr Line_Where + 2, 0
        Add Di, Ax
       { Okay := Line_Where < Line_Buffer_Size }
        Mov Okay, True
        Mov Bx, word ptr Line_Where + 2
        Cmp Bx, word ptr Line_Buffer_Size + 2
        JL @Skip
        JG @Make_False
        Mov Bx, word ptr Line_Where
        Cmp Bx, word ptr Line_Buffer_Size
        JB @Skip
        @Make_False:
        Mov Okay, False
        Jmp @Out_Of_Loop
        @Skip:
       { Size_Count := ShortInt( Data[ Where ] ) }
       { Inc( Where ) }
        LDs Si, Where
        Mov Bx, [ Ds:Si ]
        Add word ptr [ Ds:Si ], 1
        AdC word ptr [ Ds:Si + 2 ], 0
        Dec Bx
        LDs Si, Data
        Mov Al, [ Ds:Si + Bx ]
        Mov Size_Count, Al
       { If Size_Count <> 0 then }
        Cmp Al, 0
        JE @Skip_All
       { If Size_Count > 0 }
        JL @Skip_Copy
       { Count := LongInt( Size_Count ) }
        CBW
        Mov Cx, Ax
       { While Okay and ( Count > 0 ) do }
        Cmp Cx, 0
        JLE @Skip_All
        Cmp Okay, 0
        JE @Out_Of_Loop
        @Repeat_Dump:
       { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
       { Line_Data[ Line_Where + 1 ] := Colors[ Data[ Where + 1 ] ] }
        LDs Si, Where
        Mov Bx, word ptr [ Ds:Si ]
       { Inc( Where, 2 ) }
        Add word ptr [ Ds:Si ], 2
        AdC word ptr [ Ds:Si + 2 ], 0
        Dec Bx
        LDs Si, Data
        Mov Ax, [ Ds:Si + Bx ]
        XOr Bh, Bh
        LDs Si, Colors
        Mov Bl, Ah
        Mov Ah, [ Ds:Si + Bx ]
        Mov Bl, Al
        Mov Al, [ Ds:Si + Bx ]
        StoSW
       { Inc( Line_Where, 2 ) }
        Add word ptr Line_Where, 2
        AdC word ptr Line_Where + 2, 0
       { Okay := Line_Where < Line_Buffer_Size }
        Mov Bx, word ptr Line_Where + 2
        Mov Okay, True
        Cmp Bx, word ptr Line_Buffer_Size + 2
        JL @Skip1
        JG @Make_False1
        Mov Bx, word ptr Line_Where
        Cmp Bx, word ptr Line_Buffer_Size
        JB @Skip1
        @Make_False1:
        Mov Okay, False
        Jmp @Out_Of_Loop
        @Skip1:
       { Dec( Count ) }
        Loop @Repeat_Dump
        Jmp @Skip_All
       { else}
        @Skip_Copy:
       { Filler[ 1 ] := Colors[ Data[ Where ] ] }
       { Filler[ 2 ] := Colors[ Data[ Where + 1 ] ] }
        LDs Si, Where
        Mov Bx, word ptr [ Ds:Si ]
       { Inc( Where, 2 ) }
        Add word ptr [ Ds:Si ], 2
        AdC word ptr [ Ds:Si + 2 ], 0
        Dec Bx
        LDs Si, Data
        Mov Ax, [ Ds:Si + Bx ]
        XOr Bx, Bx
        LDs Si, Colors
        Mov Bl, Ah
        Mov Ah, [ Ds:Si + Bx ]
        Mov Bl, Al
        Mov Al, [ Ds:Si + Bx ]
        Mov Filler, Ax
       { Count := LongInt( -Size_Count ) }
        Mov Al, Size_Count
        CBW
        Neg Ax
        Mov Cx, Ax
        Mov Ax, Filler
       { While Okay and ( Count > 0 ) do }
        Cmp Cx, 0
        JLE @Skip_All
        Cmp Okay, 0
        JE @Out_Of_Loop
        @Repeat_Copy:
       { Line_Data[ Line_Where ] := Filler[ 1 ] }
       { Line_Data[ Line_Where + 1 ] := Filler[ 2 ] }
        StoSW
       { Inc( Line_Where, 2 ) }
        Add word ptr Line_Where, 2
        AdC word ptr Line_Where + 2, 0
       { Okay := Line_Where < Line_Buffer_Size }
        Mov Bx, word ptr Line_Where + 2
        Mov Okay, True
        Cmp Bx, word ptr Line_Buffer_Size + 2
        JL @Skip2
        JG @Make_False2
        Mov Bx, word ptr Line_Where
        Cmp Bx, word ptr Line_Buffer_Size
        JB @Skip2
        @Make_False2:
        Mov Okay, False
        Jmp @Out_Of_Loop
        @Skip2:
       { Dec( Count ) }
        Loop @Repeat_Copy
        @Skip_All:
       { Inc( Packet_Count ) }
        Inc Packet_Count
        Jmp @Big_Loop
        @Out_Of_Loop:
       { If Okay and ( Last_Byte <> 0 ) then }
        Cmp Okay, 0
        JE @Exit_Routine
        Cmp Last_Byte, 0
        JE @Exit_Routine
       { Line_Data[ Line_Where ] := Colors[ Last_Byte ] }
        LDs Si, Colors
        XOr Bh, Bh
        Mov Bl, Last_Byte
        Mov Al, [ Ds:Si + Bx ]
        StoSB
        @Exit_Routine:
        Pop Ds
      End;
     {$Else}
      Var
        Line_Data: Memory_Byte_Type absolute Line_Buffer;
        Count,
        Line_Where: LongInt;
        Packet_Count,
        Packets_In_Line: Integer;
        Stuff: Word;
        Last_Byte: Byte;
        Filler: packed array [ 1 .. 2 ] of Byte;
        Size_Count: ShortInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Word_Decompress_FLI_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Line_Where := 1;
        Okay := Line_Where < Line_Buffer_Size;
        Packets_In_Line := $FF;
        Last_Byte := 0;
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; { case }
        Until Packets_In_Line <> $FF;
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Line_Where := Line_Where + Data[ Where ];
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            Asm
             { If Okay then }
              Cmp Okay, True
              JNE @Out2
              Mov R8, Line_Buffer
              Mov ECx, Line_Buffer_Size
              Mov R9, Where
              Mov R10, Data
              Mov RSi, Colors
             { Size_Count := ShortInt( Data[ Where ] ) }
              Mov EBx, [ R9 ]
             { Inc( Where ) }
              Inc dword ptr [ R9 ]
              LEA RBx, [ EBx ]
              MovSX EAx, byte ptr [ R10 + RBx - 1 ]
              Mov Size_Count, Al
             { If Size_Count <> 0 then }
             { If Size_Count > 0 then }
              Test Al, Al
              JE @Out2
              JL @Part2
             { Count := LongInt( Size_Count ) * 2  }
              SAL EAx, 1
              Mov Count, EAx
             { Okay := Line_Where <= Line_Buffer_Size }
              Cmp Line_Where, ECx
              SetLE Okay
             { While Okay and ( Count > 0 ) do }
              @Loop1:
              Cmp Okay, True
              JNE @Out2
              Cmp Count, 0
              JLE @Out2
             { Begin }
             { Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] }
              Mov EBx, [ R9 ]
              LEA RBx, [ EBx ]
              MovZX RBx, byte ptr [ R10 + RBx - 1 ]
              Mov Al, [ RSi + RBx ]
              Mov EBx, Line_Where
              LEA RBx, [ EBx ]
             { Inc( Where ) }
              Mov [ R8 + RBx - 1 ], Al
              Inc dword ptr [ R9 ]
             { Inc( Line_Where ) }
              Inc Line_Where
             { Okay := Line_Where <= Line_Buffer_Size }
              Cmp Line_Where, ECx
              SetLE Okay
             { Dec( Count ) }
              Dec Count
              Jmp @Loop1
             {else}
              @Part2:
             { Count := LongInt( -Size_Count ) * 2 }
              Neg EAx
              SAL EAx, 1
             { Okay := Line_Where < Line_Buffer_Size }
              Mov Count, EAx
              Cmp Line_Where, ECx
              SetL Okay
             { Filler[ 1 ] := Colors[ Data[ Where ] ] }
             { Filler[ 2 ] := Colors[ Data[ Where + 1 ] ] }
             { Inc( Where, 2 ) }
              Mov EBx, [ R9 ]
              Add dword ptr [ R9 ], 2
              Mov Ax, [ R10 + RBx - 1 ]
              Mov Bl, Ah
              MovZX RBx, Bl
              Mov Ah, [ RSi + RBx ]
              MovZX RBx, Al
              Mov Al, [ RSi + RBx ]
              Mov word ptr Filler, Ax
             { While Okay and ( Count > 0 ) do }
              @Loop2:
              Cmp Okay, True
              JNE @Out2
              Cmp Count, 0
              JLE @Out2
             { Begin }
             { Line_Data[ Line_Where ] := Filler[ 1 ]; Inc( Line_Where ) }
             { Line_Data[ Line_Where ] := Filler[ 2 ]; Inc( Line_Where ) }
              Mov EBx, Line_Where
              Mov Ax, Filler
              LEA RBx, [ EBx ]
              Inc Line_Where
              Mov [ R8 + RBx - 1 ], Ax
              Inc Line_Where
             { Okay := Line_Where < Line_Buffer_Size }
             { Dec( Count, 2 ) }
              Mov EBx, 2
              Cmp Line_Where, ECx
              SetL Okay
              Sub Count, EBx
             {End}
              Jmp @Loop2
              @Out2:
            End [ 'RAx', 'RBx', 'RCx', 'RSi', 'R8', 'R9', 'R10' ];
            Inc( Packet_Count );
          End;
        If Okay and ( Last_Byte <> 0 )
          then
            Begin
              Line_Data[ Line_Where ] := Colors[ Last_Byte ];
              Inc( Line_Where );
            End;
       {$Else}
       {$IfDef Arm}
        Line_Where := 1;
        Okay := Line_Where < Line_Buffer_Size;
        Packets_In_Line := $FF;
        Last_Byte := 0;
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; { case }
        Until Packets_In_Line <> $FF;
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Inc( Line_Where, Data[ Where ] );
            Inc( Where );
            Okay := Line_Where < Line_Buffer_Size;
            If Okay
              then
                Begin
                  Size_Count := ShortInt( Data[ Where ] );
                  Inc( Where );
                 {$IfDef Arm32}
                  Asm
                   (* If Size_Count <> 0 then *)
                    LdRSB R3, Size_Count
                    LdR R4, Where
                    LdR R5, Colors
                    LdR R6, Data
                    LdR R7, Line_Buffer
                    LdR R8, Line_Where
                    LdR R9, Line_Buffer_Size
                   (* If Size_Count > 0 then *)
                    Cmp R3, #0
                    BEq .LOver2
                    BLE .LOver1
                   (* Count := LongInt( Size_Count ) * 2 *)
                    LSL R3, R3, #1
                   (* Okay := Line_Where <= Line_Buffer_Size *)
                    Cmp R8, R9
                    MovLE R0, True
                    MovGt R0, False
                    StRB R0, Okay
                   (* While Okay and ( Count > 0 ) do *)
                    Cmp R3, #0
                    BLE .LOut1
                    Cmp R0, True
                    BNE .LOut1
                    .LWhile1:
                   (* Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] *)
                    LdR R1, [ R4 ]
                    Sub R0, R1, #1
                    LdRB R0, [ R6, R0 ]
                    LdRB R2, [ R5, R0 ]
                    Sub R0, R8, #1
                    StRB R2, [ R7, R0 ]
                   (* Inc( Where ) *)
                    Add R1, R1, #1
                    StR R1, [ R4 ]
                   (* Inc( Line_Where ) *)
                    Add R8, R8, #1
                   (* Okay := Line_Where <= Line_Buffer_Size *)
                    Cmp R8, R9
                    MovLE R0, True
                    MovGt R0, False
                    StRB R0, Okay
                    BGt .LOut1
                   (* Dec( Count ) *)
                    SubS R3, R3, #1
                    BGt .LWhile1
                    .LOut1:
                    StR R8, Line_Where
                    B .LOver2
                   (* else *)
                    .LOver1:
                   (* Count := -Size_Count *)
                    RSb R3, R3, #0
                   (* Okay := Line_Where < Line_Buffer_Size *)
                    Cmp R8, R9
                    MovLt R0, True
                    MovGE R0, False
                    StRB R0, Okay
                   (* Filler[ 1 ] := Colors[ Data[ Where ] ] *)
                    LdR R1, [ R4 ]
                    Sub R0, R1, #1
                    LdRB R0, [ R6, R0 ]
                    LdRB R2, [ R5, R0 ]
                    StRB R2, Filler
                   (* Inc( Where ) *)
                    Add R1, R1, #1
                   (* Filler[ 2 ] := Colors[ Data[ Where ] ] *)
                    Sub R0, R1, #1
                    LdRB R0, [ R6, R0 ]
                    LdRB R2, [ R5, R0 ]
                   (* Inc( Where ) *)
                    Add R1, R1, #1
                    StRB R2, Filler + 1
                    StR R1, [ R4 ]
                    LdRB R1, Filler
                    LdRB R4, Okay
                   (* While Okay and ( Count > 0 ) do *)
                    Cmp R3, #0
                    BLE .LOut2
                    Cmp R4, True
                    BNE .LOut2
                    .LWhile2:
                   (* Line_Data[ Line_Where ] := Filler[ 1 ] *)
                    Sub R0, R8, #1
                    StRB R1, [ R7, R0 ]
                   (* Inc( Line_Where ) *)
                    Add R8, R8, #1
                   (* Line_Data[ Line_Where ] := Filler[ 2 ] *)
                    Sub R0, R8, #1
                    StRB R2, [ R7, R0 ]
                   (* Inc( Line_Where ) *)
                    Add R8, R8, #1
                   (* Okay := Line_Where < Line_Buffer_Size *)
                    Cmp R8, R9
                    MovLt R4, True
                    MovGE R4, False
                    StRB R4, Okay
                    BGE .LOut2
                   (* Dec( Count ) *)
                    SubS R3, R3, #1
                    BGt .LWhile2
                    .LOut2:
                    StR R8, Line_Where
                    .LOver2:
                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                   (* If Size_Count <> 0 then *)
                    LdRSB X3, Size_Count
                    LdR X4, Where
                    LdR X5, Colors
                    LdR X6, Data
                    LdR X7, Line_Buffer
                    LdR W8, Line_Where
                    LdR W9, Line_Buffer_Size
                   (* If Size_Count > 0 then *)
                    Cmp X3, XZR
                    B.Eq .LOver2
                    B.LE .LOver1
                   (* Count := LongInt( Size_Count ) * 2 *)
                    LSL X3, X3, #1
                   (* Okay := Line_Where <= Line_Buffer_Size *)
                    Cmp W8, W9
                    CSet X0, LE
                    StRB W0, Okay
                   (* While Okay and ( Count > 0 ) do *)
                    Cmp X3, XZR
                    B.LE .LOut1
                    Cmp W0, True
                    B.NE .LOut1
                    .LWhile1:
                   (* Line_Data[ Line_Where ] := Colors[ Data[ Where ] ] *)
                    LdR W1, [ X4 ]
                    Sub X0, X1, #1
                    LdRB W0, [ X6, X0 ]
                    LdRB W2, [ X5, X0 ]
                    Sub X0, X8, #1
                    StRB W2, [ X7, X0 ]
                   (* Inc( Where ) *)
                    Add W1, W1, #1
                   (* Inc( Line_Where ) *)
                    Add W8, W8, #1
                    StR W1, [ X4 ]
                   (* Okay := Line_Where <= Line_Buffer_Size *)
                    Cmp W8, W9
                    CSet W0, LE
                    StRB W0, Okay
                    B.Gt .LOut1
                   (* Dec( Count ) *)
                    SubS X3, X3, #1
                    B.Gt .LWhile1
                    .LOut1:
                    StR W8, Line_Where
                    B .LOver2
                   (* else *)
                    .LOver1:
                   (* Count := -Size_Count *)
                    Neg X3, X3
                   (* Okay := Line_Where < Line_Buffer_Size *)
                    Cmp X8, X9
                    CSet W0, Lt
                    StRB W0, Okay
                   (* Filler[ 1 ] := Colors[ Data[ Where ] ]; Inc( Where ) *)
                    LdR W1, [ X4 ]
                    Sub X0, X1, #1
                    LdRB W0, [ X6, X0 ]
                    LdRB W2, [ X5, X0 ]
                    Add X1, X1, #1
                    StRB W2, Filler
                   (* Filler[ 2 ] := Colors[ Data[ Where ] ]; Inc( Where ) *)
                    Sub X0, X1, #1
                    LdRB W0, [ X6, X0 ]
                    LdRB W2, [ X5, X0 ]
                    Add X1, X1, #1
                    StRB W2, Filler + 1
                    StR W1, [ X4 ]
                    LdRB W1, Filler
                   (* While Okay and ( Count > 0 ) do *)
                    LdRB W4, Okay
                    Cmp X3, XZR
                    B.LE .LOut2
                    Cmp W4, True
                    B.NE .LOut2
                    .LWhile2:
                   (* Line_Data[ Line_Where ] := Filler[ 1 ] *)
                    Sub X0, X8, #1
                    StRB W1, [ X7, X0 ]
                   (* Inc( Line_Where ) *)
                    Add X8, X8, #1
                   (* Line_Data[ Line_Where ] := Filler[ 2 ] *)
                    Sub X0, X8, #1
                    StRB W2, [ X7, X0 ]
                   (* Inc( Line_Where ) *)
                    Add X8, X8, #1
                   (* Okay := Line_Where < Line_Buffer_Size *)
                    Cmp X8, X9
                    CSet W4, Lt
                    StRB W4, Okay
                    B.GE .LOut2
                   (* Dec( Count ) *)
                    SubS X3, X3, #1
                    B.Gt .LWhile2
                    .LOut2:
                    StR W8, Line_Where
                    .LOver2:
                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
                 {$Else}
                  Unfinished.
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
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
        Line_Where := 1;
        Okay := Line_Where < Line_Buffer_Size;
        Packets_In_Line := $FF;
        Last_Byte := 0;
        Repeat
          Stuff := Get_Word( Data[ Where ] );
          Inc( Where, SizeOf( Word ) );
          Case Stuff and $C000 of
            0:
              Packets_In_Line := Integer( Stuff );
            $8000:
              Last_Byte := Stuff and $FF;
          End; { case }
        Until Packets_In_Line <> $FF;
        Packet_Count := 0;
        While Okay and ( Packet_Count < Packets_In_Line ) do
          Begin
            Inc( Line_Where, Data[ Where ] );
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
                            Count := LongInt( Size_Count ) * 2 ;
                            Okay := Line_Where <= Line_Buffer_Size;
                            While Okay and ( Count > 0 ) do
                              Begin
                                Line_Data[ Line_Where ] := Colors[ Data[ Where ] ];
                                Inc( Where );
                                Inc( Line_Where );
                                Okay := Line_Where <= Line_Buffer_Size;
                                Dec( Count );
                              End;
                          End
                        else
                          Begin
                            Count := LongInt( -Size_Count ) * 2;
                            Okay := Line_Where < Line_Buffer_Size;
                            Filler[ 1 ] := Colors[ Data[ Where ] ];
                            Inc( Where );
                            Filler[ 2 ] := Colors[ Data[ Where ] ];
                            Inc( Where );
                            While Okay and ( Count > 0 ) do
                              Begin
                                Line_Data[ Line_Where ] := Filler[ 1 ];
                                Inc( Line_Where );
                                Line_Data[ Line_Where ] := Filler[ 2 ];
                                Inc( Line_Where );
                                Okay := Line_Where < Line_Buffer_Size;
                                Dec( Count, 2 );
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
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Word_Decompress_FLI_Line finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Byte decode FLI.

    This function decodes a portion of a
    FLI frame.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Byte_Decode_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                              My_Size, Line_Buffer_Size: Word ): Integer_Type;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        Row,
        Line_Count,
        My_Pointer,
        Data_Pointer,
        Changing_Line: Word_Type;
        My_Result: Integer_Type;
        Junk: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Byte_Decode_FLI starting' );
       {$EndIf}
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
                    Junk := Decompress_FLI_Skip_Line( My_Data, Data_Pointer, Colors,
                                                      Image_Area^[ My_Pointer ], Line_Buffer_Size, My_Size );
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
        TWriteLnInt( Trace_File, 'Byte_Decode_FLI finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Decode frame FLI.

    This routine decodes a complete FLI
    frame. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Decode_Frame_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                               Size, Line_Buffer_Size: Word_Type ): Integer_Type;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        Row,
        Row_Limit,
        Data_Pointer: Word_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Decode_Frame_FLI starting' );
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
                   Decompress_FLI_Line( My_Data, Data_Pointer, Colors, Image_Area^[ Get_Offset( 1, Row ) ], Line_Buffer_Size );
                If Pred( Data_Pointer ) > Size
                  then
                    My_Result := Invalid_Structure;
                Inc( Row );
              End;
          End;
       { Set the return code }
        Decode_Frame_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Decode_Frame_FLI finished, result is', My_Result );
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

    Function Copy_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type; My_Size: Word ): Boolean;
      Var
        My_Data: Memory_Byte_Type absolute Data;
        My_Image: ^Image_Type absolute Image;
        Total_Amount: LongInt;
        Row,
        Column,
        Line_Where,
        Data_Pointer: Word_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Copy_FLI starting' );
       {$EndIf}
        Line_Where := 1;
        Data_Pointer := 1;
        Okay := Data_Pointer <= My_Size;
        With My_Image^ do
          Begin
            Total_Amount := X_Area * Y_Area;
            If Total_Amount <= My_Size
              then
                Move( My_Data[ Data_Pointer ], Image_Area^[ Line_Where ], Total_Amount )
              else
                Begin
                  Row := 0;
                  While Okay and ( Row < Y_Area ) do
                    Begin
                      If Pred( Data_Pointer + X_Area ) <= My_Size
                        then
                          Begin
                            Move( My_Data[ Data_Pointer ], Image_Area^[ Line_Where ], X_Area );
                            Inc( Data_Pointer, X_Area );
                            Inc( Line_Where, X_Area );
                          End
                        else
                          Begin
                            Column := 0;
                            While Okay and ( Column < X_Area ) do
                              Begin
                                Image_Area^[ Line_Where ] := My_Data[ Data_Pointer ];
                                Inc( Line_Where );
                                Okay := Data_Pointer <= My_Size;
                                Inc( Data_Pointer );
                                Inc( Column );
                              End;
                          End;
                      Inc( Row );
                    End;
                End;
            Map_To_Color( Image_Area^, Total_Amount, Colors );
          End;
       { Set the return value }
        Copy_FLI := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Copy_FLI finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Word decode FLI.

    This function decodes an FLI word
    generated image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Word_Decode_FLI( Var Data; Image: Pointer; Var Colors: Color_Array_Type;
                              Size, Line_Buffer_Size: LongInt ): Integer_Type;
      Var
        My_Image: ^Image_Type absolute Image;
        My_Data: Memory_Byte_Type absolute Data;
        Row,
        Line_Count,
        Data_Pointer,
        Changing_Lines: LongInt;
        My_Result: Integer_Type;
        Word_Size: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Word_Decode_FLI starting' );
       {$EndIf}
       {$IfDef Delphi}
        Word_Size := 2;
       {$Else}
        Word_Size := SizeOf( Integer );
       {$EndIf}
        Row := 1;
        Data_Pointer := 1;
        Changing_Lines := Get_Word( My_Data[ Data_Pointer ] );
        Inc( Data_Pointer, SizeOf( Word ) );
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
                  Word_Decompress_FLI_Line( My_Data, Data_Pointer, Colors,
                                            Image_Area^[ Get_Offset( 1, Row ) ], Line_Buffer_Size );
            Inc( Row );
            Inc( Line_Count );
          End;
        If ( My_Result = 0 ) and ( Pred( Data_Pointer ) > Size )
          then
            My_Result := Invalid_Structure;
       { Set the return code }
        Word_Decode_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Word_Decode_FLI finished, result is', My_Result );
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
                                        Var Picture: Picture_Type ): Integer_Type;
      Const
        Title = 'Read_And_Decode_FLI_Chunk';
      Var
        Data: Pointer;
        New_Size: Maximum_Size;
        My_Result: Integer_Type;
        Chunk_Heading: Chunk_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the chunk header }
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
       { Attempt allocation }
        If New_Size <= BlockAvail
          then
            GetMem_Lock( Data, Succ( New_Size ) )
          else
            Data := Nil;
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
              Begin
                If Copy_FLI( Data^, Image, Global_Array, New_Size )
                  then
                    My_Result := 0
                  else
                    My_Result := Internal_Error;
              End;
            FLC_Color256:
              My_Result := FLI_Color( Data^, Global_Array, New_Size, False, Transparent, Transparent_Color );
            FLI_Color64:
              My_Result := FLI_Color( Data^, Global_Array, New_Size, True, Transparent, Transparent_Color );
            FLI_Black:
              Image_Fill( Image, Black );
            FLC_Mini: {Ignore the miniature frame}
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

    Function Read_FLI_Frame( Var Infile: File; Image: Pointer; Width: Word; Var Picture: Picture_Type ): Integer_Type;
      Const
        Title = 'Read_FLI_Frame';
      Var
        My_Image: ^Image_Type absolute Image;
        Line_Buffer: Pointer;
        New_Where,
        Temp_Position,
        Current_Where: LongInt;
        My_Error_Code: Integer_Type;
        Count,
        My_Result,
        Line_Buffer_Size: Word_Type;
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
             { Determine chunk size }
              New_Where := Current_Where + Frame_Heading.Size;
              Line_Buffer_Size := Succ( Width );
             { Attempt memory allocation }
              If Line_Buffer_Size <= BlockAvail
                then
                  GetMem_Lock( Line_Buffer, Line_Buffer_Size )
                else
                  Line_Buffer := Nil;
             { Check allocation }
              If Line_Buffer <> Nil
                then
                  Begin
                   { Attempt chunk read }
                    Case Frame_Heading.Identifier of
                      $A1:
                        My_Error_Code := 0;
                      $F100: {Prefix block}
                        Begin
                          My_Error_Code := File_Position( Infile, Temp_Position );
                          If My_Error_Code <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': File_Position error', My_Error_Code );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'PcRWFli8.' + Title + ': File_Position error', My_Error_Code );
                               {$EndIf}
                                Read_FLI_Frame := My_Error_Code;
                                Exit;
                              End;
                          My_Error_Code := File_Seek( Infile, Frame_Heading.Size - SizeOf( Frame_Header_Type ) +
                                                              Temp_Position );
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
                                Error_Dialog( 'PcRWFli8.' + Title + ': My_Image^.Reserve_Fast error', My_Error_Code );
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
                                Error_Dialog( 'PcRWFli8.' + Title + ': My_Image^.Release_Fast error', My_Result );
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

    Function Internal_Read_FLI_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_FLI_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: Word_Type;
        My_Error_Code: Integer_Type;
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
       { Check for valid thread }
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
            My_Error_Code := File_Read( Infile, FLI_Heading, SizeOf( FLI_HEading ) );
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
             { Release the structure }
              My_Result := Picture_Pointer^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PcRWFli8.' + Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIF}
                    My_Error_Code := My_Result;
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

    Function Internal_Update_FLI_Image( Var Infile: File; Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Update_FLI_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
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
                  Error_Dialog( 'PcRdFli8.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write FLI color.

    This routine writes out the FLI
    color palette information.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_FLI_Color( Var Outfile: File ): Integer_Type;
      Var
        My_Result: Integer_Type;
        My_Palette: Palette_Type;
        Chunk_Start: Color_Chunk_Header_Type;
        Indexer: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_FLI_Color starting' );
       {$EndIf}
       { Write out the chunk identifier }
        With Chunk_Start do
          Begin
            Chunk_Type := 11;
            FLI_Color_Packets := 1;
            Offset := 0;
            Changes := 0; { 256 mod 256 }
            Size := SizeOf( Color_Chunk_Header_Type ) + ( 256 * SizeOf( Palette_Type ) );
          End;
        My_Result := File_Write( Outfile, Chunk_Start, SizeOf( Chunk_Start ) );
       { Write out the palette block }
        Indexer := 0;
        While ( My_Result = 0 ) and ( Indexer < 256 ) do
          Begin
            With My_Palette do
              Begin
                Seperate_Color( Indexer, Red, Blue, Green );
                Red := Red shr 2;
                Blue := Blue shr 2;
                Green := Green shr 2;
              End;
            My_Result := File_Write( Outfile, My_Palette, SizeOf( My_Palette ) );
            Inc( Indexer );
          End;
       { All done, Set the return code }
        Write_FLI_Color := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_FLI_Color finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Estimate FLI Block.

    This function returns the needed
    size for an uncompressed frame write
    to the file.

***************************************)

    Function Estimate_FLI_Block( Image: Pointer ): LongInt;
      Var
        My_Image: ^Image_Type absolute Image;
        Total_Amount: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Estimate_FLI_Block starting' );
       {$EndIf}
        With My_Image^ do
          Total_Amount := SizeOf( Chunk_Header_Type ) + ( X_Area * Y_Area );
        If Odd( Total_Amount )
          then
            Inc( Total_Amount );
       { Set the return value }
        Estimate_FLI_Block := Total_Amount;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Estimate_FLI_Block finished, result is', Total_Amount );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write FLI Block.

    This function writes an uncompressed
    frame of data to the file.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Write_FLI_Block( Var Outfile: File; Image: Pointer ): Integer_Type;
      Var
        My_Image: ^Image_Type absolute Image;
        Total_Amount: Word_Type;
        My_Result: Integer_Type;
        My_Chunk: Chunk_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Write_FLI_Block starting' );
       {$EndIf}
        With My_Chunk do
          Begin
            Chunk_Type := 16;
            With My_Image^ do
              Total_Amount := X_Area * Y_Area;
            Block_Size := SizeOf( Chunk_Header_Type ) + Total_Amount;
            If Odd( Block_Size )
              then
                Inc( Total_Amount );
          End;
       { Write out the chunk }
        My_Result := File_Write( Outfile, My_Chunk, SizeOf( My_Chunk ) );
        If My_Result = 0
          then
            My_Result := File_Write( Outfile, My_Image^.Image_Area^, Total_Amount );
       { Set the return code }
        Write_FLI_Block := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Write_FLI_Block finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Estimate encode frame FLI.

    This routine returns the estimated
    size for encoding a complete FLI
    frame.

***************************************)

    Function Estimate_Encode_Frame_FLI( Image: Pointer ): Word_Type;
      Const
        Title = 'Estimate_Encode_Frame_FLI';
      Var
        My_Image: ^Image_Type absolute Image;
        Row,
        Amount_Used: Word;
        Header: Chunk_Header_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Okay := True;
        Header.Block_Size := SizeOf( Header );
        For Row := 1 to My_Image^.Y_Area do
          If Okay
            then
              Begin
                With My_Image^ do
                  Okay := Estimate_Compress_FLI_Line( Image_Area^[ Get_Offset( 1, Row ) ], X_Area, Amount_Used );
                Inc( Header.Block_Size, Amount_Used );
              End;
       { Set the return value }
        If Okay
          then
            Estimate_Encode_Frame_FLI := Header.Block_Size
          else
           {$IfDef OS2}
            Estimate_Encode_Frame_FLI := $7FFFFFFF;
           {$Else}
           {$IfDef MSDOS}
            Estimate_Encode_Frame_FLI := $7FFF;
           {$Else}
           {$IfDef WindowsAll}
            Estimate_Encode_Frame_FLI := $7FFFFFFF;
           {$Else}
           {$IfDef Linux}
            Estimate_Encode_Frame_FLI := $7FFFFFFF;
           {$Else}
            Estimate_Encode_Frame_FLI := -1;
           {$EndIf} {Linux}
           {$EndIf} {Windows}
           {$EndIf} {MSDOS}
           {$EndIf} {OS2}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Encode frame FLI.

    This routine encodes a complete FLI
    frame. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Encode_Frame_FLI( Var Outfile: File; Image: Pointer; Var Used_Amount: Word_Type ): Integer_Type;
      Var
        My_Image: ^Image_Type absolute Image;
        Data: ^Memory_Byte_Type;
        Save_Location,
        Header_Location: LongInt;
        My_Result: Integer_Type;
        Row,
        Amount_Used: Word;
        Header: Chunk_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Encode_Frame_FLI starting' );
       {$EndIf}
       { Initialize variables }
        Data := Nil;
       { Put data in the header }
        Header_Location := FilePos( Outfile );
        Header.Chunk_Type := 15;
        Header.Block_Size := SizeOf( Header );
       { Write out the header }
        My_Result := File_Write( Outfile, Header, SizeOf( Header ) );
        If My_Result = 0
          then
            Begin
              If BlockAvail >= 65530
                then
                  GetMem_Lock( Data, 65530 );
              If Data = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
        Row := 1;
        While ( My_Result = 0 ) and ( Row <= My_Image^.Y_Area ) do
          With My_Image^ do
            Begin
              If Compress_FLI_Line( Image_Area^[ Get_Offset( 1, Row ) ], Data^, X_Area, Amount_Used )
                then
                  Begin
                    My_Result := File_Write( Outfile, Data^, Amount_Used );
                    Inc( Header.Block_Size, Amount_Used );
                  End
                else
                  My_Result := Compression_Error;
              Inc( Row );
            End;
        If My_Result = 0
          then
            Begin
              My_Result := File_Position( Outfile, Save_Location );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Header_Location );
              If My_Result = 0
                then
                  My_Result := File_Write( Outfile, Header, SizeOf( Header ) );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Save_Location );
            End;
        If Data <> Nil
          then
            FreeMem_Lock( Data, 65530 );
        Used_Amount := Header.Block_Size;
       { Set the return code }
        Encode_Frame_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Encode_Frame_FLI finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Skip encode FLI.

    This function encodes a portion of a
    FLI frame.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Skip_Encode_FLI( Var Outfile: File; New_Image, Old_Image: Pointer; Var Used_Amount: Word_Type ): Integer_Type;

     (* This sub-function returns true if the two lines are the same *)
      Function Same_Line( Image1, Image2: Pointer; Row: Word ): Boolean;
        Const
          Title = 'Skip_Encode_FLI.Same_Line';
        Var
          My_Image1: ^Image_Type absolute Image1;
          My_Image2: ^Image_Type absolute Image2;
          Limit,
          Image_Offset: Word_Type;
          Same: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Image_Offset := My_Image1^.Get_Offset( 1, Row );
          Limit := My_Image1^.X_Area;
          Same := Equal( My_Image1^.Image_Area^[ Image_Offset ],
                         My_Image2^.Image_Area^[ Image_Offset ], Limit );
         { Set the return value }
          Same_Line := Same;
         {$IfDef Trace}
          TWriteLnBoolean( Trace_File, Title + ' finished, result is ', Same );
         {$EndIf}
        End;

      Var
        My_New_Image: ^Image_Type absolute New_Image;
        My_Old_Image: ^Image_Type absolute Old_Image;
        Data: ^Memory_Byte_Type;
        Save_Location,
        Header_Location: LongInt;
        Location,
        Amount_Used,
        Compress_Size: Word_Type;
        My_Result: Integer_Type;
        Top,
        Row,
        Temp,
        Bottom: Word;
        Header: Chunk_Header_Type;
        Trace: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Skip_Encode_FLI starting' );
       {$EndIf}
       { Initialize variables }
        Data := Nil;
        Top := 0;
        Bottom := 0;
       { Fill out the header }
        Header_Location := FilePos( Outfile );
        Header.Chunk_Type := 12;
        Header.Block_Size := SizeOf( Header );
       { Write out the header }
        My_Result := File_Write( Outfile, Header, SizeOf( Header ) );
        If My_Result = 0
          then
            Begin
             { Allocate the working memory }
              If BlockAvail >= 65530
                then
                  GetMem_Lock( Data, 65530 );
              If Data = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
        If My_Result = 0
          then
            Begin
             { Initialize the ranges }
              Top := 1;
              Bottom := My_New_Image^.Y_Area;
             { Find the bottom }
              Trace := False;
              While ( Bottom > Top ) and Same_Line( New_Image, Old_Image, Bottom ) do
                Begin
                  Dec( Bottom );
                  Trace := True;
                End;
              If Trace
                then
                  Inc( Bottom );
             { Find the top }
              While ( Top < Bottom ) and Same_Line( New_Image, Old_Image, Top ) do
                Inc( Top );
             { Write the starting point }
              Temp := Pred( Top );
              My_Result := File_Write( Outfile, Temp, SizeOf( Word ) );
            End;
        If My_Result = 0
          then
            Begin
             { Write the count }
              Temp := Succ( Bottom - Top );
              My_Result := File_Write( Outfile, Temp, SizeOf( Word ) );
            End;
       { Write the data }
        Compress_Size := My_New_Image^.X_Area;
        Row := Top;
        While ( My_Result = 0 ) and ( Row <= Bottom ) do
          Begin
           {$IfDef Debug}
            FillChar( Data^, SizeOf( Memory_Byte_Type ), #0 );
           {$EndIf}
            Location := My_New_Image^.Get_Offset( 1, Row );
            If Compress_FLI_Skip_Line( My_New_Image^.Image_Area^[ Location ],
                                       My_Old_Image^.Image_Area^[ Location ], Data^, Compress_Size, Amount_Used )
              then
                Begin
                  My_Result := File_Write( Outfile, Data^, Amount_Used );
                  Inc( Header.Block_Size, Amount_Used );
                End
              else
                My_Result := Compression_Error;
            Inc( Row );
          End;
        If Data <> Nil
          then
            FreeMem_Lock( Data, 65530 );
        If My_Result = 0
          then
            Begin
              Used_Amount := Header.Block_Size;
              My_Result := File_Position( Outfile, Save_Location );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Header_Location );
              If My_Result = 0
                then
                  My_Result := File_Write( Outfile, Header, SizeOf( Header ) );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Save_Location );
            End;
       { Set the return code }
        Skip_Encode_FLI := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Skip_Encode_FLI finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write FLI frame.

    This routine writes out a FLI frame
    to the FLI file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Write_FLI_Frame( Var Outfile: File; Image, Last_Image: Pointer; Initial: Boolean ): Integer_Type;
      Const
        Title = 'Write_FLI_Frame';
      Var
        Save_Where,
        Starting_Where: LongInt;
        Encode_Amount: Word_Type;
        My_Result: Integer_Type;
        Frame_Heading: Frame_Header_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If ( Image = Nil ) or ( Last_Image = Nil )
          then
            Begin
              Write_FLI_Frame := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
              Exit;
            End;
        If not Valid_Image( Image )
          then
            Begin
              Write_FLI_Frame := Invalid_Structure;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid Image' );
             {$EndIf}
              Exit;
            End;
        If not Valid_Image( Last_Image )
          then
            Begin
              Write_FLI_Frame := Invalid_Structure;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid Last_Image' );
             {$EndIf}
              Exit;
            End;
       { Initialze variables }
        My_Result := 0;
        Save_Where := 0;
       { Write header }
       {$IfDef Debug}
        FillChar( Frame_Heading, SizeOf( Frame_Heading ), #0 );
       {$EndIf}
        With Frame_Heading do
          Begin
            Size := 0;
            Identifier := $F1FA;
            If Initial
              then
                Chunks := 2
              else
                Chunks := 1;
          End;
        Starting_Where := FilePos( Outfile );
        My_Result := File_Write( Outfile, Frame_Heading, SizeOf( Frame_Heading ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Write error ', My_Result );
             {$EndIf}
              Write_FLI_Frame := My_Result;
              Exit;
            End;
       { Write out all the chunks }
        If Initial
          then
            Begin
             { Write color block }
              My_Result := Write_FLI_Color( Outfile );
             { Save position }
              If My_Result = 0
                then
                  My_Result := File_Position( Outfile, Save_Where );
             { Decode frame }
              If My_Result = 0
                then
                  My_Result := Encode_Frame_FLI( Outfile, Image, Encode_Amount );
             { If dump is more efficient than encode, replace block }
              If ( My_Result = 0 ) and Optimize and ( Encode_Amount >= Estimate_FLI_Block( Image ) )
                then
                  Begin
                    My_Result := File_Seek( Outfile, Save_Where );
                    If My_Result = 0
                      then
                        My_Result := Write_FLI_Block( Outfile, Image );
                  End;
            End
          else
            Begin
              My_Result := File_Position( Outfile, Save_Where );
              If My_Result = 0
                then
                  My_Result := Skip_Encode_FLI( Outfile, Image, Last_Image, Encode_Amount );
              If ( My_Result = 0 ) and Optimize and ( Encode_Amount >= Estimate_Encode_Frame_FLI( Image ) )
                then
                  Begin
                    My_Result := File_Seek( Outfile, Save_Where );
                    If My_Result = 0
                      then
                        My_Result := Encode_Frame_FLI( Outfile, Image, Encode_Amount );
                  End;
              If ( My_Result = 0 ) and Optimize and ( Encode_Amount >= Estimate_FLI_Block( Image ) )
                then
                  Begin
                    My_Result := File_Seek( Outfile, Save_Where );
                    If My_Result = 0
                      then
                        My_Result := Write_FLI_Block( Outfile, Image );
                  End;
            End;
       { Rewrite header }
        If My_Result = 0
          then
            Begin
              My_Result := File_Position( Outfile, Save_Where );
              With Frame_Heading do
                Size := Save_Where - Starting_Where;
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Starting_Where );
              If My_Result = 0
                then
                  My_Result := File_Write( Outfile, Frame_Heading, SizeOf( Frame_Heading ) );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Save_Where );
            End;
       { Set the return code }
        Write_FLI_Frame := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal write FLI image.

    As previously defined.

***************************************)

    Function Internal_Write_FLI_Image( Var Outfile: File; Image: Pointer; Var Data,
                                       Last_Data: Pointer; My_Speed: Word ): Integer_Type;

     (* This sub-function writes out the FLI image heading to the file *)
      Function Write_FLI_File_Heading( Var Outfile: File; Var Heading: FLI_Header ): Integer_Type;
        Const
          Title = 'Internal_Write_FLI_Image.Write_FLI_File_Heading';
        Var
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := File_Seek( Outfile, 0 );
          If My_Result = 0
            then
              My_Result := File_Write( Outfile, Heading, SizeOf( Heading ) );
         { Set the return code }
          Write_FLI_File_Heading := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;

      Const
        Title = 'Internal_Write_FLI_Image';
      Var
        My_Image: ^Image_Type absolute Image;
        Last_Position: LongInt;
        My_Result: Integer_Type;
        FLI_Heading: FLI_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Image = Nil
          then
            Begin
              Internal_Write_FLI_Image := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
              Exit;
            End;
        If not Valid_Image( Image )
          then
            Begin
              Internal_Write_FLI_Image := Invalid_Structure;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
              Exit;
            End;
        If ( Data <> Nil ) or ( Last_Data <> Nil )
          then
            Begin
              Internal_Write_FLI_Image := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Pointers not nil' );
             {$EndIf}
              Exit;
            End;
        Data := Image_Copy( Image );
        If not Valid_Image( Data )
          then
            Begin
              Internal_Write_FLI_Image := Invalid_Structure;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Image copy error' );
             {$EndIf}
              Exit;
            End;
        Last_Data := Image_Copy( Image );
        If not Valid_Image( Last_Data )
          then
            Begin
              Internal_Write_FLI_Image := Invalid_Structure;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Image copy error2' );
             {$EndIf}
              Exit;
            End;
       { Create header }
        FillChar( FLI_Heading, SizeOf( FLI_Heading ), #0 );
        With FLI_Heading do
          Begin
            File_Size := SizeOf( FLI_Header );
            Flags := 0;
            Depth := 8;
            Total_Frames := 1;
            Speed := My_Speed;
            Width := My_Image^.X_Area;
            Height := My_Image^.Y_Area;
            If ( Width = 320 ) and ( Height = 200 )
              then
                Identifier := $AF11
              else
                Identifier := $AF12;
           { This extension allows for transparency in my FLI images }
            Identifier2 := $5929;
            Extra[ 100 ] := Clear;
          End;
       { Write the header }
        My_Result := Write_FLI_File_Heading( Outfile, FLI_Heading );
       { Write frame }
        If My_Result = 0
          then
            My_Result := Write_FLI_Frame( Outfile, Data, Data, True );
       { Rewrite header }
        If My_Result = 0
          then
            Begin
              My_Result := File_Position( Outfile, Last_Position );
              FLI_Heading.File_Size := Last_Position;
              If My_Result = 0
                then
                  My_Result := Write_FLI_File_Heading( Outfile, FLI_Heading );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, Last_Position );
            End;
       { Set the return code }
        Internal_Write_FLI_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal add FLI image.

    As previously defined.

***************************************)

    Function Internal_Add_FLI_Image( Var Outfile: File; Image: Pointer; Var Data: Pointer ): Integer_Type;
      Const
        Title = 'Internal_Add_FLI_Image';
      Var
        Hold: Pointer;
        Last_Position: LongInt;
        My_Result: Integer_Type;
        FLI_Heading: FLI_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        Last_Position := 0;
        Hold := Nil;
       { Check for valid image }
        If ( Image = Nil ) or ( Data = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Invalid pointers' );
             {$EndIf}
              Internal_Add_FLI_Image := Invalid_Pointer;
              Exit;
            End;
        If Valid_Image( Image ) and Valid_Image( Data )
          then
            Hold := Image_Copy( Image )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid images' );
             {$EndIf}
              Internal_Add_FLI_Image := Invalid_Structure;
              Exit;
            End;
        If Hold = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Image_Copy error' );
             {$EndIf}
              Internal_Add_FLI_Image := Out_Of_Memory;
              Exit;
            End;
       { Write frame }
        My_Result := Write_FLI_Frame( Outfile, Hold, Data, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' : Write_FLI_Frame error ', My_Result );
             {$EndIf}
            End
          else
            Begin
             { Dispose of the old frame and make new copy the old frame }
              Image_Dispose( Data );
              Data := Hold;
              Hold := Nil;
             { Save position and Retrieve header }
              My_Result := File_Position( Outfile, Last_Position );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, 0 )
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': FilePos error', My_Result );
                   {$EndIf}
                  End;
              If My_Result = 0
                then
                  My_Result := File_Read( Outfile, FLI_Heading, SizeOf( FLI_Heading ) );
            End;
       { Update header }
        If My_Result = 0
          then
            Begin
              FLI_Heading.File_Size := Last_Position;
              Inc( FLI_Heading.Total_Frames );
              My_Result := File_Seek( Outfile, 0 );
              If My_Result = 0
                then
                  My_Result := File_Write( Outfile, FLI_Heading, SizeOf( FLI_Heading ) )
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Seek error ', My_Result );
                   {$EndIf}
                  End;
            End;
       { Return to last position }
        If My_Result = 0
          then
            My_Result := File_Seek( Outfile, Last_Position );
       { Dispose of hold if an error occured }
        If Hold <> Nil
          then
            Begin
              Image_Dispose( Hold );
              Hold := Nil;
            End;
       { Set the return code }
        Internal_Add_FLI_Image := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal finish FLI image.

    As previously defined.

***************************************)

    Function Internal_Finish_FLI_Image( Var Outfile: File; Var Data, Last_Data: Pointer ): Integer_Type;
      Const
        Title = 'Internal_Finish_FLI_Image';
      Var
        Last_Position: LongInt;
        My_Result: Integer_Type;
        FLI_Heading: FLI_Header;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If ( Data = Nil ) or ( Last_Data = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid pointer' );
             {$EndIf}
              Internal_Finish_FLI_Image := Invalid_Pointer;
              Exit;
            End;
        If not Valid_Image( Data )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure' );
             {$EndIf}
              Internal_Finish_FLI_Image := Invalid_Structure;
              Exit;
            End;
        If not Valid_Image( Last_Data )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid structure 2' );
             {$EndIf}
              Internal_Finish_FLI_Image := Invalid_Structure;
              Exit;
            End;
       { Write frame }
        My_Result := Write_FLI_Frame( Outfile, Last_Data, Data, False );
       { Dispose of the data }
        Image_Dispose( Data );
        Data := Nil;
        Image_Dispose( Last_Data );
        Last_Data := Nil;
        Last_Position := 0;
       { Save position and Retrieve header }
        If My_Result = 0
          then
            Begin
              My_Result := File_Position( Outfile, Last_Position );
              If My_Result = 0
                then
                  My_Result := File_Seek( Outfile, 0 );
              If My_Result = 0
                then
                  My_Result := File_Read( Outfile, FLI_Heading, SizeOf( FLI_Heading ) );
            End;
       { Update header }
        If My_Result = 0
          then
            Begin
              FLI_Heading.File_Size := Last_Position;
              My_Result := File_Seek( Outfile, 0 );
              If My_Result = 0
                then
                  My_Result := File_Write( Outfile, FLI_Heading, SizeOf( FLI_Heading ) );
            End;
       { Return to last position }
        If My_Result = 0
          then
            Begin
              My_Result := File_Seek( Outfile, Last_Position );
              If My_Result = 0
                then
                  My_Result := File_Truncate( Outfile );
            End;
       { Set the return code }
        Internal_Finish_FLI_Image := My_Result;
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
   {$IfDef Trace}
    TSetup( Trace_File, 'PcRWFli8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRWFli8 initialized' );
   {$EndIf}
  End.



