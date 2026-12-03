(*****************************************************************************

  Picture FLI Core
    Unit version 1.16

  This unit contains elements needed to read and write FLI animation images.

  Features:
    Extensive error checking.
    Use of assembler code when possible for faster execution.

  Limitations:

  Versions
    1.00 - Original unit derived from PcRdFLi8, PcRdFliT, PcWtFli8 units.
    1.10 - Minor code adjustments for efficiency.
    1.11 - Updated code for tracing.
    1.12 - Minor updates for clarity.
    1.13 - Minor tweaks in assembler.
    1.14 - Various enhancements for 64-bit assembler.
    1.15 - Minor revisions for speed.
    1.16 - Optimization for AMD 64-bit assembler.

  Authors:
    Paul Renaud - 2015-2024, 1996-1999, 2001-2003.

  Dedication:
    to my cousin Holly.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal version 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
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

Unit PicFliCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

    Const
     { Defines the encoding limit for compression }
      Small_Limit = 124;

     { Defines the encoding limit for compression }
      Big_Limit = 254;

     { These define the chunk identifiers }
      FLC_Color256 = 4;
      FLC_Delta = 7;
      FLI_Color64 = 11;
      FLI_Delta = 12;
      FLI_Black = 13;
      FLI_BRun = 15;
      FLI_Copy = 16;
      FLC_Mini = 18;

    Type
     { This defines a FLi palette entry - DO NOT CHANGE! }
      Palette_Type = packed Record
                       Red,
                       Green,
                       Blue: Byte;
                     End;

     { This defines the FLI image file header - DO NOT CHANGE! }
      FLI_Header = packed Record
                     File_Size: LongInt;
                     Identifier,
                     Total_Frames,
                     Width,
                     Height,
                     Depth,
                     Flags,
                     Speed: Word;
                     Next,
                     Fctd: LongInt;
                     Extra: packed Array[ 1 .. 100 ] of Byte;
                     Identifier2: Word;
                   End;

     { This defines the FLI file color chunk header - DO NOT CHANGE! }
      Color_Chunk_Header_Type = packed Record
                                  Size: LongInt;
                                  Chunk_Type,
                                  FLI_Color_Packets: Word;
                                  Offset,
                                  Changes: Byte;
                                End;

     { This defines the FLI file chunk header - DO NOT CHANGE! }
      Chunk_Header_Type = packed Record
                            Block_Size: LongInt;
                            Chunk_Type: Word;
                          End;

     { This defines the FLI file frame header - DO NOT CHANGE! }
      Frame_Header_Type = packed Record
                            Size: LongInt;
                            Identifier,
                            Chunks: Word;
                            Expand: packed Array[ 1 .. 8 ] of Byte;
                          End;

(***************************************

  Function:  Estimate compress FLI line.

    This routine estimates the amount of
    bytes needed to compresses only one
    FLI image line.  It returns true if
    successful, otherwise false.

***************************************)

    Function Estimate_Compress_FLI_Line( Var Source; Source_Size: Word; Var Destination_Used: Word ): Boolean;

(***************************************

  Function:  Compress FLI line.

    This routine compresses only one FLI
    image line.  It returns true if
    successful, otherwise false.

***************************************)

    Function Compress_FLI_Line( Var Source, Destination; Source_Size: Word; Var Destination_Used: Word ): Boolean;

(***************************************

  Function:  Compress FLI skip line.

    This routine compresses only one FLI
    image skip type line.  It returns
    true if successful, otherwise false.

***************************************)

    Function Compress_FLI_Skip_Line( Var Source, Source2, Destination; Source_Size: Word_Type;
                                     Var Destination_Used: Word_Type ): Boolean;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generate quicker assembler code }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional FLI optimization not compatable with my reader }
    {$UnDef Line_End_Optimization}
    {$Define noLine_End_Optimization}

   { Implements a few extra features for debugging purposes }
    {$UnDef Debug}
    {$Define noDebug}

   { Generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrC;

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

  Function:  Estimate compress FLI line.

    As previously defined.

***************************************)

    Function Estimate_Compress_FLI_Line( Var Source; Source_Size: Word; Var Destination_Used: Word ): Boolean;
      Const
        Title = 'Estimate_Compress_FLI_Line';
      Var
        My_Source: Memory_Type absolute Source;
        My_Source_Index,
        My_Destination_Index: Word_Type;
        Size_Count: ShortInt;
        Packets_In_Line: Byte;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Okay := True;
        Packets_In_Line := 0;
        My_Source_Index := 1;
        My_Destination_Index := 2;
       { Go down the line until we reach the end }
        While ( My_Source_Index <= Source_Size ) and Okay do
          Begin
            Inc( My_Destination_Index );
            Size_Count := 0;
           { Check for a matching value }
            If My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ]
              then
                Begin
                 { We hit duplicates, count the matches }
                  Inc( My_Destination_Index );
                  Repeat
                    Inc( Size_Count );
                    Inc( My_Source_Index );
                  Until ( My_Source_Index > Source_Size ) or ( Size_Count > 125 ) or
                        ( My_Source[ Pred( My_Source_Index ) ] <> My_Source[ My_Source_Index ] );
                End
              else
                Begin
                 { Not a duplicate, count the non-matches }
                  Repeat
                    Dec( Size_Count );
                    Inc( My_Source_Index );
                    Inc( My_Destination_Index );
                  Until ( My_Source_Index > Source_Size ) or ( Size_Count < -124 ) or
                        ( My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ] );
                End;
           { Get ready for next bunch }
            Inc( Packets_In_Line );
           { Test the limits }
            Okay := Packets_In_Line < 255;
          End;
       { Return the count value }
        Destination_Used := Pred( My_Destination_Index );
       { Set the return value }
        Estimate_Compress_FLI_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Compress FLI line.

    As previously defined.

***************************************)

    Function Compress_FLI_Line( Var Source, Destination; Source_Size: Word; Var Destination_Used: Word ): Boolean;
      Const
        Title = 'Compress_FLI_Line';
      Var
        My_Source: Memory_Type absolute Source;
        My_Destination: Memory_Type absolute Destination;
        My_Source_Index,
        Packet_Size_Index,
        My_Destination_Index: Word_Type;
        Size_Count: ShortInt;
        Packets_In_Line: Byte;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Okay := True;
        Packets_In_Line := 0;
        My_Source_Index := 1;
        My_Destination_Index := 2;
        My_Destination[ 1 ] := Packets_In_Line;
       { Do the encoding }
        While ( My_Source_Index <= Source_Size ) and Okay do
          Begin
            Packet_Size_Index := My_Destination_Index;
            Inc( My_Destination_Index );
            Size_Count := 0;
            If My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ]
              then
                Begin
                 { We hit duplicates, count the matches }
                  My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                  Inc( My_Destination_Index );
                  Repeat
                    Inc( Size_Count );
                    Inc( My_Source_Index );
                  Until ( My_Source_Index > Source_Size ) or ( Size_Count > Small_Limit ) or
                        ( My_Source[ Pred( My_Source_Index ) ] <> My_Source[ My_Source_Index ] );
                End
              else
                Begin
                 { Not a duplicate, count the non-matches }
                  Repeat
                    Dec( Size_Count );
                    My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                    Inc( My_Source_Index );
                    Inc( My_Destination_Index );
                  Until ( My_Source_Index > Source_Size ) or ( Size_Count < -Small_Limit ) or
                        ( My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ] );
                End;
           { Get ready for next bunch }
            Inc( Packets_In_Line );
           { Test the limits }
            Okay := Packets_In_Line < Big_Limit;
            My_Destination[ Packet_Size_Index ] := Byte( Size_Count );
          End;
       { Save the chunk count }
        My_Destination[ 1 ] := Packets_In_Line;
        Destination_Used := Pred( My_Destination_Index );
       { Set the return value }
        Compress_FLI_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Compress FLI skip line.

    As previously defined.

***************************************)

    Function Compress_FLI_Skip_Line( Var Source, Source2, Destination; Source_Size: Word_Type;
                                     Var Destination_Used: Word_Type ): Boolean;
      Const
        Title = 'Compress_FLI_Skip_Line';
      Var
        My_Source: Memory_Type absolute Source;
        My_Source2: Memory_Type absolute Source2;
        My_Destination: Memory_Type absolute Destination;
        My_Source_Index,
        Packet_Size_Index,
        My_Destination_Index: Word_Type;
        Size_Count: ShortInt;
        Skip_Count,
        Packets_In_Line: Byte;
        Okay,
        Line_Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Okay := True;
        Packets_In_Line := 0;
        My_Source_Index := 1;
       {$IfDef Debug}
        My_Destination[ 1 ] := Packets_In_Line;
       {$EndIf}
        My_Destination_Index := 2;
       {$IfDef Line_End_Optimization}
       { Adjust the width }
        While ( Source_Size > 1 ) and ( My_Source[ Source_Size ] = My_Source2[ Source_Size ] ) do
          Dec( Source_Size );
       {$EndIf}
        Line_Done := My_Source_Index > Source_Size;
        While Okay and ( not Line_Done ) do
         {$IfNDef Optimize}
          Begin
           { Initialize values }
            Size_Count := 0;
           { Adjust Skip byte location here }
            Skip_Count := 0;
            While ( not Line_Done ) and ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] ) and
                  ( Skip_Count < Big_Limit ) do
              Begin
                Inc( Skip_Count );
                Inc( My_Source_Index );
                Line_Done := My_Source_Index > Source_Size;
              End;
           { If we're not finished }
            If not Line_Done
              then
                Begin
                 { Write Skip count }
                  My_Destination[ My_Destination_Index ] := Skip_Count;
                  Inc( My_Destination_Index );
                 { Allocate packet size location }
                  Packet_Size_Index := My_Destination_Index;
                  Inc( My_Destination_Index );
                 { Start the decoding }
                  If ( My_Source_Index = Source_Size ) or
                     ( My_Source[ My_Source_Index ] <> My_Source[ Succ( My_Source_Index ) ] )
                    then
                     { Dump line of unrelated bytes }
                      Repeat
                        Inc( Size_Count );
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Inc( My_Source_Index );
                        Line_Done := My_Source_Index > Source_Size;
                      Until Line_Done or ( Size_Count > Small_Limit ) or
                            ( My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ] ) or
                            ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] )
                    else
                      Begin
                       { Copy line of identical bytes }
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Repeat
                          Dec( Size_Count );
                          Inc( My_Source_Index );
                          Line_Done := My_Source_Index > Source_Size;
                        Until Line_Done or ( Pred( Size_Count ) < -Small_Limit ) or
                              ( My_Source[ Pred( My_Source_Index ) ] <> My_Source[ My_Source_Index ] );
                      End;
                 { Adjust packets in line }
                  Inc( Packets_In_Line );
                  Okay := Packets_In_Line < Big_Limit;
                 { Write out the size count }
                  My_Destination[ Packet_Size_Index ] := Byte( Size_Count );
                End;
          End;
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Asm
            ClD
            Mov ESi, Source
            Mov EDi, Source2
            Add ESi, My_Source_Index
            Add EDi, My_Source_Index
            Dec ESi
            Dec EDi
            XOr EBx, EBx
            Cmp byte ptr Line_Done, 0
            JNZ !Exit0
            !BigLoop1:
            CmpSB
            JNE !Exit0
            Cmp EBx, Big_Limit
            JGE !Exit0
            Inc dword ptr My_Source_Index
            Mov EAx, Source_Size
            Inc EBx
            Cmp My_Source_Index, EAx
            Mov Line_Done, 0
            JNG !BigLoop1
            Mov Line_Done, 1
            !Exit0:
            Mov EDi, Destination
            Mov Skip_Count, Bl
            Add EDi, My_Destination_Index
            Dec ESi
            Dec EDi
            Cmp byte ptr Line_Done, 0
            JNE !BigExit
            Mov Al, Skip_Count
            Inc dword ptr My_Destination_Index
            StoSB
           {$IfDef Faster}
            Mov Packet_Size_Index, EDi
           {$Else}
            Mov EAx, My_Destination_Index
            Mov Packet_Size_Index, EAx
           {$EndIf}
            Inc dword ptr My_Destination_Index
            Mov EAx, My_Source_Index
            Inc EDi
            Cmp EAx, Source_Size
            JE !DoDump
            Mov Ax, [ ESi ]
            Cmp Al, Ah
            JE !DoRun
            !DoDump:
            Inc Dl
            Inc dword ptr My_Source_Index
            MovSB
            Mov EAx, Source_Size
            Inc dword ptr My_Destination_Index
            Cmp My_Source_Index, EAx
            Mov Line_Done, 1
            JG !Exit1
            Cmp Dl, Small_Limit
            Mov Line_Done, 0
            JG !Exit1
            Mov Ax, [ ESi ]
            Cmp Al, Ah
            JE !Exit1
            Push EDi
            Mov EDi, Source2
            Add EDi, My_Source_Index
            Mov Ax, [ EDi - 1 ]
            Pop EDi
            Cmp Al, [ ESi ]
            JNE !DoDump
            !Exit1:
            Jmp !AllDone
            !DoRun:
            MovSB
            Inc dword ptr My_Destination_Index
            !Repeat2:
            Inc dword ptr My_Source_Index
            Mov EAx, Source_Size
            Inc Dl
            Cmp My_Source_Index, EAx
            Mov Line_Done, 1
            JG !Exit2
            Cmp Dl, Small_Limit
            Mov Line_Done, 0
            JG !Exit2
            Mov Ax, [ ESi - 1 ]
            Cmp Al, Ah
            JNE !Exit2
            Inc ESi
            Jmp !Repeat2
            !Exit2:
            Neg Dl
            !AllDone:
            Inc byte ptr Packets_In_Line
            Mov Al, Big_Limit
            Cmp Packets_In_Line, Al
            Mov Okay, 0
            JNGE !Over5
            Mov Okay, 1
            !Over5:
           {$IfDef Faster}
            Mov EDi, Packet_Size_Index
           {$Else}
            Mov EDi, Destination
            Add EDi, Packet_Size_Index
            Dec EDi
           {$EndIf}
            Mov [ EDi ], Dl
            !BigExit:
          End;
         {$Else}
          Asm
            PushAD
            ClD
            Mov EAx, My_Source_Index
            Mov ESi, Source
            Mov EDi, Source2
            LEA ESi, [ ESi + EAx - 1 ]
            LEA EDi, [ EDi + EAx - 1 ]
            XOr EBx, EBx
            Cmp byte ptr Line_Done, 0
            JNZ @Exit0
            @BigLoop1:
            CmpSB
            JNE @Exit0
            Cmp EBx, Big_Limit
            JGE @Exit0
            Inc My_Source_Index
            Mov EAx, Source_Size
            Inc EBx
            Cmp My_Source_Index, EAx
            SetG Line_Done
            JNG @BigLoop1
            @Exit0:
            Mov EDi, Destination
            Mov Skip_Count, Bl
            Add EDi, My_Destination_Index
            Dec ESi
            Dec EDi
            Cmp Line_Done, 0
            JNE @BigExit
            Mov Al, Skip_Count
            Inc My_Destination_Index
            StoSB
           {$IfDef Faster}
            Mov Packet_Size_Index, EDi
           {$Else}
            Mov EAx, My_Destination_Index
            Mov Packet_Size_Index, EAx
           {$EndIf}
            Inc My_Destination_Index
            Mov EAx, My_Source_Index
            Inc EDi
            Cmp EAx, Source_Size
            JE @DoDump
            Mov Ax, [ ESi ]
            Cmp Al, Ah
            JE @DoRun
            @DoDump:
            Inc Dl
            Inc My_Source_Index
            MovSB
            Mov EAx, Source_Size
            Inc My_Destination_Index
            Cmp My_Source_Index, EAx
            Mov Line_Done, True
            JG @Exit1
            Cmp Dl, Small_Limit
            Mov Line_Done, False
            JG @Exit1
            Mov Ax, [ ESi ]
            Cmp Al, Ah
            JE @Exit1
            Push EDi
            Mov EDi, Source2
            Add EDi, My_Source_Index
            Mov Ax, [ EDi - 1 ]
            Pop EDi
            Cmp Al, [ ESi ]
            JNE @DoDump
            @Exit1:
            Jmp @AllDone
            @DoRun:
            MovSB
            Inc My_Destination_Index
            @Repeat2:
            Inc My_Source_Index
            Mov EAx, Source_Size
            Inc Dl
            Cmp My_Source_Index, EAx
            Mov Line_Done, True
            JG @Exit2
            Cmp Dl, Small_Limit
            Mov Line_Done, False
            JG @Exit2
            Mov Ax, [ ESi - 1 ]
            Cmp Al, Ah
            JNE @Exit2
            Inc ESi
            Jmp @Repeat2
            @Exit2:
            Neg Dl
            @AllDone:
            Inc Packets_In_Line
            Mov Al, Big_Limit
            Cmp Packets_In_Line, Al
            SetGE Okay
           {$IfDef Faster}
            Mov EDi, Packet_Size_Index
           {$Else}
            Mov EDi, Destination
            Add EDi, Packet_Size_Index
            Dec EDi
           {$EndIf}
            Mov [ EDi ], Dl
            @BigExit:
            PopAD
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Intel16}
          Asm
            ClD
            Push Ds
            XOr Dl, Dl
            LDs Si, Source
            LEs Di, Source2
            Add Si, My_Source_Index
            Add Di, My_Source_Index
            Dec Si
            Dec Di
            Mov Al, Line_Done
            XOr Bx, Bx
            Cmp Al, 0
            JNZ @Exit0
            @BigLoop1:
            CmpSB
            JNE @Exit0
            Cmp Bx, Big_Limit
            JGE @Exit0
            Inc My_Source_Index
            Mov Ax, Source_Size
            Inc Bx
            Cmp My_Source_Index, Ax
            JG @Over0
            Mov Line_Done, False
            Jmp @BigLoop1
            @Over0:
            Mov Line_Done, True
            @Exit0:
            Mov Skip_Count, Bl
            LEs Di, Destination
            Dec Si
            Add Di, My_Destination_Index
            Mov Al, Line_Done
            Dec Di
            Cmp Al, False
            JNE @BigExit
            Mov Al, Skip_Count
            Inc My_Destination_Index
            StoSb
            Mov Ax, My_Destination_Index
            Inc Di
            Mov Packet_Size_Index, Ax
            Mov Ax, My_Source_Index
            Inc My_Destination_Index
            Cmp Ax, Source_Size
            JE @DoDump
            Mov Ax, [ Ds:Si ]
            Cmp Al, Ah
            JE @DoRun
            @DoDump:
            Inc Dl
            MovSB
            Inc My_Source_Index
            Mov Ax, Source_Size
            Inc My_Destination_Index
            Cmp My_Source_Index, Ax
            JG @Over1
            Mov Line_Done, False
            Jmp @Over2
            @Over1:
            Mov Line_Done, True
            Jmp @Exit1
            @Over2:
            Cmp Dl, Small_Limit
            JG @Exit1
            Mov Ax, [ Ds:Si ]
            Cmp Al, Ah
            JE @Exit1
            Push Es
            Push Di
            LEs Di, Source2
            Add Di, My_Source_Index
            Mov Al, [ Es:Di - 1 ]
            Pop Di
            Cmp Al, [ Ds:Si ]
            Pop Es
            JNE @DoDump
            @Exit1:
            Jmp @AllDone
            @DoRun:
            MovSb
            Inc My_Destination_Index
            @Repeat2:
            Inc My_Source_Index
            Mov Ax, Source_Size
            Inc Dl
            Cmp My_Source_Index, Ax
            JG @Over3
            Mov Line_Done, False
            Jmp @Over4
            @Over3:
            Mov Line_Done, True
            Jmp @Exit2
            @Over4:
            Cmp Dl, Small_Limit
            JG @Exit2
            Mov Ax, [ Ds:Si - 1 ]
            Cmp Al, Ah
            JNE @Exit2
            Inc Si
            Jmp @Repeat2
            @Exit2:
            Neg Dl
            @AllDone:
            Inc Packets_In_Line
            Mov Al, Big_Limit
            Cmp Packets_In_Line, Al
            JGE @Skip5
            Mov Okay, False
            Jmp @Over5
            @Skip5:
            Mov Okay, True
            @Over5:
            LEs Di, Destination
            Add Di, Packet_Size_Index
            Mov [ Es:Di - 1 ], Dl
            @BigExit:
            Pop Ds
          End;
         {$Else}
         {$IfDef AMD64}
{Revised}
          Asm
            ClD
            Mov EAx, My_Source_Index
            Mov RSi, Source
            Mov R9, Source2
            Mov R10d, Source_Size
            LEA RAx, [ EAx - 1 ]
            XOr RBx, RBx
            LEA RSi, [ RSi + RAx ]
            LEA RDi, [ R9 + RAx ]
            Cmp Line_Done, false
            JNE @Exit0
            @BigLoop1:
            CmpSB
            JNE @Exit0
            Cmp EBx, Big_Limit
            JGE @Exit0
            Inc My_Source_Index
            Inc EBx
            Cmp My_Source_Index, R10d
            SetG Line_Done
            JNG @BigLoop1
            @Exit0:
            Mov Skip_Count, Bl
            Mov R8d, My_Destination_Index
            Mov RDi, Destination
            LEA R8, [ R8d - 1 ]
            Dec RSi
            Add RDi, R8
            Prefetch [ RDi ]
            Cmp Line_Done, false
            JNE @BigExit
            Mov Al, Skip_Count
            Inc My_Destination_Index
            StoSB
            Mov EAx, My_Destination_Index
            Inc My_Destination_Index
            Mov Packet_Size_Index, EAx
            Mov EAx, My_Source_Index
            Inc RDi
            Cmp EAx, R10d
            JE @DoDump
            Mov Ax, [ RSi ]
            Cmp Al, Ah
            JE @DoRun
            @DoDump:
            Inc Dl
            Inc My_Source_Index
            MovSB
            Inc My_Destination_Index
            Cmp My_Source_Index, R10d
            Mov Line_Done, True
            JG @Exit1
            Cmp Dl, Small_Limit
            Mov Line_Done, False
            JG @Exit1
            Mov Ax, [ RSi ]
            Cmp Al, Ah
            JE @Exit1
            Mov R8d, My_Source_Index
            LEA R8, [ R8d - 1 ]
            Mov Ax, [ R9 + R8 ]
            Cmp Al, [ RSi ]
            JNE @DoDump
            @Exit1:
            Jmp @AllDone
            @DoRun:
            MovSB
            Inc My_Destination_Index
            @Repeat2:
            Inc My_Source_Index
            Inc Dl
            Cmp My_Source_Index, R10d
            Mov Line_Done, True
            JG @Exit2
            Cmp Dl, Small_Limit
            Mov Line_Done, False
            JG @Exit2
            Mov Ax, [ RSi - 1 ]
            Cmp Al, Ah
            JNE @Exit2
            Inc RSi
            Jmp @Repeat2
            @Exit2:
            Neg Dl
            @AllDone:
            Mov Al, Big_Limit
            Inc Packets_In_Line
            Mov EDi, Packet_Size_Index
            Cmp Packets_In_Line, Al
            SetGE Okay
            LEA RDi, [ EDi - 1 ]
            Add RDi, Destination
            Mov [ RDi ], Dl
            @BigExit:
          End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
{Revised}
         {$Else}
         {$IfDef Arm}
{Unoptimized}
          Begin
           { Initialize values }
            Size_Count := 0;
           { Adjust Skip byte location here }
            Skip_Count := 0;
            While ( not Line_Done ) and ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] ) and
                  ( Skip_Count < Big_Limit ) do
              Begin
                Inc( Skip_Count );
                Inc( My_Source_Index );
                Line_Done := My_Source_Index > Source_Size;
              End;
           { If we're not finished }
            If not Line_Done
              then
                Begin
                 { Write Skip count }
                  My_Destination[ My_Destination_Index ] := Skip_Count;
                  Inc( My_Destination_Index );
                 { Allocate packet size location }
                  Packet_Size_Index := My_Destination_Index;
                  Inc( My_Destination_Index );
                 { Start the decoding }
                  If ( My_Source_Index = Source_Size ) or
                     ( My_Source[ My_Source_Index ] <> My_Source[ Succ( My_Source_Index ) ] )
                    then
                     { Dump line of unrelated bytes }
                      Repeat
                        Inc( Size_Count );
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Inc( My_Source_Index );
                        Line_Done := My_Source_Index > Source_Size;
                      Until Line_Done or ( Size_Count > Small_Limit ) or
                            ( My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ] ) or
                            ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] )
                    else
                      Begin
                       { Copy line of identical bytes }
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Repeat
                          Dec( Size_Count );
                          Inc( My_Source_Index );
                          Line_Done := My_Source_Index > Source_Size;
                        Until Line_Done or ( Pred( Size_Count ) < -Small_Limit ) or
                              ( My_Source[ Pred( My_Source_Index ) ] <> My_Source[ My_Source_Index ] );
                      End;
                 { Adjust packets in line }
                  Inc( Packets_In_Line );
                  Okay := Packets_In_Line < Big_Limit;
                 { Write out the size count }
                  My_Destination[ Packet_Size_Index ] := Byte( Size_Count );
                End;
          End;
         {$Else}
          Begin
           { Initialize values }
            Size_Count := 0;
           { Adjust Skip byte location here }
            Skip_Count := 0;
            While ( not Line_Done ) and ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] ) and
                  ( Skip_Count < Big_Limit ) do
              Begin
                Inc( Skip_Count );
                Inc( My_Source_Index );
                Line_Done := My_Source_Index > Source_Size;
              End;
           { If we're not finished }
            If not Line_Done
              then
                Begin
                 { Write Skip count }
                  My_Destination[ My_Destination_Index ] := Skip_Count;
                  Inc( My_Destination_Index );
                 { Allocate packet size location }
                  Packet_Size_Index := My_Destination_Index;
                  Inc( My_Destination_Index );
                 { Start the decoding }
                  If ( My_Source_Index = Source_Size ) or
                     ( My_Source[ My_Source_Index ] <> My_Source[ Succ( My_Source_Index ) ] )
                    then
                     { Dump line of unrelated bytes }
                      Repeat
                        Inc( Size_Count );
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Inc( My_Source_Index );
                        Line_Done := My_Source_Index > Source_Size;
                      Until Line_Done or ( Size_Count > Small_Limit ) or
                            ( My_Source[ My_Source_Index ] = My_Source[ Succ( My_Source_Index ) ] ) or
                            ( My_Source[ My_Source_Index ] = My_Source2[ My_Source_Index ] )
                    else
                      Begin
                       { Copy line of identical bytes }
                        My_Destination[ My_Destination_Index ] := My_Source[ My_Source_Index ];
                        Inc( My_Destination_Index );
                        Repeat
                          Dec( Size_Count );
                          Inc( My_Source_Index );
                          Line_Done := My_Source_Index > Source_Size;
                        Until Line_Done or ( Pred( Size_Count ) < -Small_Limit ) or
                              ( My_Source[ Pred( My_Source_Index ) ] <> My_Source[ My_Source_Index ] );
                      End;
                 { Adjust packets in line }
                  Inc( Packets_In_Line );
                  Okay := Packets_In_Line < Big_Limit;
                 { Write out the size count }
                  My_Destination[ Packet_Size_Index ] := Byte( Size_Count );
                End;
          End;
         {$EndIf} {Arm}
         {$EndIf} {AMD64}
         {$EndIf} {Intel16}
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
        My_Destination[ 1 ] := Packets_In_Line;
        Destination_Used := Pred( My_Destination_Index );
       { Set the return value }
        Compress_FLI_Skip_Line := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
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
    WriteOut( 'PicFliCr starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicFliCr.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Palette_Type ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Palette_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Palette_Type size error!', SizeOf( Palette_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicFliCr: Palette_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( FLI_Header ) <> 128
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'FLI_Header size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'FLI_Header size error!', SizeOf( FLI_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicFliCr: FLI_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Color_Chunk_Header_Type ) <> 10
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Color_Chunk_Header_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Color_Chunk_Header_Type size error!', SizeOf( Color_Chunk_Header_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicFliCr: Color_Chunk_Header_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Chunk_Header_Type ) <> 6
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Chunk_Header_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Chunk_Header_Type size error!', SizeOf( Chunk_Header_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicFliCr: Chunk_Header_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Frame_Header_Type ) <> 16
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Frame_Header_Type size error!' );
         {$EndIf}
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Frame_Header_Type size error!', SizeOf( Frame_Header_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicFliCr: Frame_Header_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicFliCr started' );
   {$EndIf}
  End.


