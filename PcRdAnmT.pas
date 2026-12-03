(*****************************************************************************

  Picture Read ANM TrueColor
    Unit version 2.38

  This unit contains image reading and decoding procedures for the ANM Image
    format.

  Features:
    - Reads images in ANM formats.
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
    1.00 - Original version derived from the PicRead unit.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to eliminate minor bug.
    2.00 - Updated code to use Trace unit and other enhancements.
    2.10 - Updated code for Delphi and Windows64.
    2.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.20 - Updated code to seperate comment elements into new unit.
    2.21 - Updated code for tracing.
    2.30 - Updated code for updated PicAnmCr.
    2.31 - Minor code tweaks.
    2.32 - Altered code to reduce size and increase speed.
    2.33 - More minor adjustments to increase speed & reduce code size.
    2.34 - Added Arm 32-bit assembler code.
    2.35 - Added Arm 64-bit assembler code.
    2.36 - Optimized Arm 64-bit assembler code.
    2.37 - Minor optimizations in assembler code.
    2.38 - Alterations for inproved performance.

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

Unit PcRdAnmT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      MiscBase;

(***************************************

  Function:  Internal read ANM image.

    This function attempts to read in a
    ANM image from a file and put it in
    a new Image.  The record size of the
    file is assumed to be one byte in
    length, the size of the allocated
    space will be large enough to take
    at least the upport portion of the
    image.  Image must be initialized to
    nil or this function fails.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Internal_Read_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

(***************************************

  Function:  Internal update ANM image.

    This function attempts to read in
    the changes to an ANM image from a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length.  Image is
    expected to hold the very last ANM
    image that was read in.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Update_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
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
      MemLock,
      PicAnmCr,
      PicRdCrC,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      PicRdCrT;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { This object is used to decode an ANM file }
      My_Decoder = Object( ANM_Decoder_Type )
                     Image: Pointer;
                     Constructor Start;
                     Function Get_ANM_Frame( Var Infile: File; Large_Page_Amount: Word; Var Buffer: Memory_Byte_Type;
                                             Current_Frame: Word; Var Picture: Picture_Type; Var Frames: Integer ): LongInt;
                     Function Read_ANM_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type ): LongInt;
                   End;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  ANM decode frame.

    This function attempts to decode the
    given ANM image frame to the given
    Image.  It returns True if success-
    ful, otherwise false.

***************************************)

    Function ANM_Decode_Frame( Var Data: Memory_Byte_Type; Image: Pointer;
                               The_Length: LongInt; Var Colors: Color_Array_Type ): Boolean;
     {$IfNDef Optimize}
      Var
        Destination: DImage_Type_Pointer;
        Count,
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Pixel: Image_Element;
        Total,
        LongStuff: Word;
        Stuff: Byte;
        Room,
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANM_Decode_Frame starting' );
       {$EndIf}
        Data_Pointer := 1;
        Image_Pointer := 1;
        With Image_Type( Image^ ) do
          Begin
            Image_Limit := X_Area * Y_Area;
            Destination := Image_Area;
          End;
       { Skip extra stuff }
        Inc( Data_Pointer );
        If Data[ Data_Pointer ] <> 0
          then
            Begin
              Inc( Data_Pointer );
              LongStuff := Get_Word( Data[ Data_Pointer ] );
              Data_Pointer := Succ( Data_Pointer + LongStuff );
            End;
        Okay := True;
        Room := Image_Pointer <= Image_Limit;
        While Okay and Room and ( Data_Pointer < The_Length ) do
          Begin
            Inc( Data_Pointer );
            Stuff := Data[ Data_Pointer ];
            If ShortInt( Stuff ) > 0
              then
                Begin
                  Okay := Data_Pointer < The_Length;
                  Room := Image_Pointer <= Image_Limit;
                  Count := Stuff;
                  While Okay and Room and ( Count > 0 ) do
                    Begin
                      Inc( Data_Pointer );
                      Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ];
                      Inc( Image_Pointer );
                      Okay := Data_Pointer < The_Length;
                      Room := Image_Pointer <= Image_Limit;
                      Dec( Count );
                    End;
                End
              else
                If Stuff = 0
                  then
                    Begin
                      Okay := ( Data_Pointer + 2 ) <= The_Length;
                      If Okay
                        then
                          Begin
                            Inc( Data_Pointer );
                            Total := Data[ Data_Pointer ];
                            Inc( Data_Pointer );
                            Pixel := Colors[ Data[ Data_Pointer ] ];
                            Room := Image_Pointer <= Image_Limit;
                            Count := Total;
                            While Room and ( Count > 0 ) do
                              Begin
                                Destination^[ Image_Pointer ] := Pixel;
                                Inc( Image_Pointer );
                                Room := Image_Pointer <= Image_Limit;
                                Dec( Count );
                              End;
                          End;
                    End
                  else
                    Begin
                      Stuff := Stuff and $7F;
                      If Stuff = 0
                        then
                          Begin
                            Inc( Data_Pointer );
                            LongStuff := Get_Word( Data[ Data_Pointer ] );
                            Inc( Data_Pointer );
                            Okay := Data_Pointer <= The_Length;
                            If Integer( LongStuff ) <= 0
                              then
                                If LongStuff = 0
                                  then
                                    Room := False { all done }
                                  else
                                    Begin
                                      LongStuff := LongStuff and $7FFF;
                                      If LongStuff >= $4000
                                        then
                                          Begin
                                            LongStuff := LongStuff and $BFFF;
                                            Inc( Data_Pointer );
                                            Pixel := Colors[ Data[ Data_Pointer ] ];
                                            Okay := Data_Pointer <= The_Length;
                                            If Okay
                                              then
                                                Begin
                                                  Room := Image_Pointer < Image_Limit;
                                                  Count := LongStuff;
                                                  While Room and ( Count > 0 ) do
                                                    Begin
                                                      Destination^[ Image_Pointer ] := Pixel;
                                                      Inc( Image_Pointer );
                                                      Room := Image_Pointer < Image_Limit;
                                                      Dec( Count );
                                                    End;
                                                End;
                                          End
                                        else
                                          Begin
                                            Room := Image_Pointer < Image_Limit;
                                            Okay := Data_Pointer <= The_Length;
                                            Count := LongStuff;
                                            While Okay and Room and ( Count > 0 ) do
                                              Begin
                                                Inc( Data_Pointer );
                                                Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ];
                                                Inc( Image_Pointer );
                                                Okay := Data_Pointer <= The_Length;
                                                Room := Image_Pointer <= Image_Limit;
                                                Dec( Count );
                                              End;
                                          End;
                                    End
                              else
                                Inc( Image_Pointer, LongStuff );
                            Room := Image_Pointer <= Image_Limit;
                          End
                        else
                          Inc( Image_Pointer, Stuff );
                    End;
          End;
        ANM_Decode_Frame := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'ANM_Decode_Frame finished, result is', Okay );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Total,
        LongStuff: Word;
        Stuff: Byte;
        Room,
        Okay: Boolean;
      Asm
        ClD
       { With Image_Type( Image^ ) do Begin }
        Mov ESi, Image
       { Data_Pointer := 1 }
        Mov Data_Pointer, 1
       { Image_Pointer := 1 }
        Mov Image_Pointer, 1
       { Image_Limit := X_Area * Y_Area }
        MovZX EAx, word ptr [ ESi ].Image_Type.X_Area
        MovZX EBx, word ptr [ ESi ].Image_Type.Y_Area
        Mul EBx
       { Destination := Addr( Area ) }
        Mov EDi, [ ESi ].Image_Type.Image_Area
        Mov Image_Limit, EAx
       { End }
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { If Data[ Data_Pointer ] <> 0 }
        Mov ESi, Data
        Add ESi, Data_Pointer
        Cmp byte ptr [ ESi - 1 ], 0
        JE !Skip_Part1
       { then }
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
        MovZX EAx, word ptr [ ESi ]
        Mov LongStuff, Ax
       { Data_Pointer := Succ( Data_Pointer + LongStuff ) }
        Inc EAx
        Add Data_Pointer, EAx
        !Skip_Part1:
       { Okay := True }
        Mov Okay, 1
       { Room := Image_Pointer <= Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JBE !Over0
        Mov Room, 0
        !Over0:
        Dec EAx
        LEA EDi, [ EDi + EAx * 4 ]
       { While ( Data_Pointer < The_Length ) and Okay and Room do }
        !Big_Loop:
        Cmp Room, 0
        JE !All_Done
        Mov EAx, Data_Pointer
        Cmp EAx, The_Length
        JAE !All_Done
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Stuff := Data[ Data_Pointer ] }
        Mov ESi, Data
        Add ESi, Data_Pointer
        Mov Al, [ ESi - 1 ]
        Mov Stuff, Al
       { If ShortInt( Stuff ) > 0 }
        Cmp byte ptr Stuff, 0
        JLE !Do_Part1
       { Okay := Data_Pointer < The_Length }
        Mov EAx, Data_Pointer
        Mov Okay, 1
        Cmp EAx, The_Length
        JB !Over2
        Mov Okay, 0
        Jmp !All_Done
        !Over2:
       { Room := Image_Pointer <= Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JBE !Over3
        Mov Room, 0
        Jmp !Skip_Loop0
        !Over3:
       { Count := Stuff }
       { While Okay and Room and ( Count > 0 ) do }
        MovZX ECx, byte ptr Stuff
        Cmp ECx, 0
        JLE !Skip_Loop0
        !Repeat_Loop0:
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
        Mov ESi, Data
        Add ESi, Data_Pointer;
        Dec ESi
        MovZX ESi, byte ptr [ ESi ]
        Mov EBx, Colors
        Mov EAx, [ ESi * 4 + EBx ]
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
        StoSD
       { Okay := Data_Pointer < The_Length }
        Mov EAx, Data_Pointer
        Mov Okay, 1
        Cmp EAx, The_Length
        JB !Over4
        Mov Okay, 0
        Jmp !All_Done
        !Over4:
       { Room := Image_Pointer <= Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JBE !Over5
        Mov Room, 0
        Jmp !Skip_Loop0
        !Over5:
       { Dec( Count ) }
        Loop !Repeat_Loop0
        !Skip_Loop0:
        Jmp !Over19
       { else }
        !Do_Part1:
       { If Stuff = 0 }
        Cmp byte ptr Stuff, 0
        JNE !Do_Part2
       { Okay := ( Data_Pointer + 2 ) <= The_Length }
        Mov EAx, Data_Pointer
        Mov Okay, 1
        Add EAx, 2
        Cmp EAx, The_Length
        JBE !Over6
        Mov Okay, 0
        Jmp !All_Done
        !Over6:
       { If Okay then }
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Total := Data[ Data_Pointer ] }
        Mov ESi, Data
        Add ESi, Data_Pointer
        XOr EAx, EAx
        Dec ESi
        LodSB
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
        Mov Total, Ax
       { Pixel := Colors[ Data[ Data_Pointer ] ] }
        MovZX ESi, byte ptr [ ESi ]
        Mov EBx, Colors
        Mov EAx, [ ESi * 4 + EBx ]
       { Room := Image_Pointer <= Image_Limit }
        Mov EBx, Image_Pointer
        Mov Room, 1
        Cmp EBx, Image_Limit
        JBE !Over7
        Mov Room, 0
        Jmp !Skip_Loop1
        !Over7:
       { Count := Total }
        MovZX ECx, word ptr Total
       { While Room and ( Count > 0 ) do }
        Cmp ECx, 0
        JLE !Skip_Loop1
        !Repeat_Loop1:
       { Destination^[ Image_Pointer ] := Pixel }
        StoSD
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
       { Room := Image_Pointer <= Image_Limit }
        Mov EBx, Image_Pointer
        Mov Room, 1
        Cmp EBx, Image_Limit
        JBE !Over8
        Mov Room, 0
        Jmp !Skip_Loop1
        !Over8:
       { Dec( Count ) }
        Loop !Repeat_Loop1
        !Skip_Loop1:
        Jmp !Over19
       { else }
        !Do_Part2:
       { Stuff := Stuff and $7F }
        And byte ptr Stuff, $7F
       { If Stuff = 0 then }
        Cmp byte ptr Stuff, 0
        JNE !Do_Part5
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
        Mov ESi, Data
        Add ESi, Data_Pointer
        Dec ESi
        LodSW
        Mov LongStuff, Ax
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Okay := Data_Pointer <= The_Length }
        Mov EBx, Data_Pointer
        Mov Okay, 1
        Cmp EBx, The_Length
        JBE !Over9
        Mov Okay, 0
        Jmp !All_Done
        !Over9:
       { If Integer( LongStuff ) <= 0 then }
        Cmp Ax, 0
        JG !Start_Part4
       { If LongStuff = 0 then }
        JNE !Start_Part3
       { Room := False }
        Mov Room, 0
        Jmp !Skip_Loop3
       { else }
        !Start_Part3:
       { LongStuff := LongStuff and $7FFF }
        And word ptr LongStuff, $7FFF
       { If LongStuff >= $4000 then }
        Mov Ax, LongStuff
        Cmp Ax, $4000
        JL !Do_Part4
       { LongStuff := LongStuff and $BFFF }
        And word ptr LongStuff, $BFFF
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Pixel := Colors[ Data[ Data_Pointer ] ] }
        MovZX ESi, byte ptr [ ESi ]
        Mov EBx, Colors
        Mov EAx, [ ESi * 4 + EBx ]
       { Okay := Data_Pointer <= The_Length }
        Mov EBx, Data_Pointer
        Mov Okay, 1
        Cmp EBx, The_Length
        JBE !Over10
        Mov Okay, 0
        Jmp !All_Done
        !Over10:
       { If Okay then }
       { Room := Image_Pointer < Image_Limit }
        Mov EBx, Image_Pointer
        Mov Room, 1
        Cmp EBx, Image_Limit
        JB !Over11
        Mov Room, 0
        Jmp !Skip_Loop2
        !Over11:
       { Count := LongStuff }
        MovZX ECx, word ptr LongStuff
       { While Room and ( Count > 0 ) do }
        Cmp ECx, 0
        JLE !Skip_Loop2
        !Repeat_Loop2:
       { Destination^[ Image_Pointer ] := Pixel }
        StoSD
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
       { Room := Image_Pointer < Image_Limit }
        Mov EBx, Image_Pointer
        Mov Room, 1
        Cmp EBx, Image_Limit
        JB !Over12
        Mov Room, 0
        Jmp !Skip_Loop2
        !Over12:
       { Dec( Count ) }
        Loop !Repeat_Loop2
        !Skip_Loop2:
        Jmp !Skip_Loop3
        !Do_Part4:
       { Room := Image_Pointer < Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JB !Over13
        Mov Room, 0
        Jmp !Skip_Loop3
        !Over13:
       { Okay := Data_Pointer <= The_Length }
        Mov EAx, Data_Pointer
        Mov Okay, 1
        Cmp EAx, The_Length
        JBE !Over14
        Mov Okay, 0
        Jmp !All_Done
        !Over14:
       { Count := LongStuff }
        MovZX ECx, word ptr LongStuff
       { While Okay and Room and ( Count > 0 ) do }
        Cmp ECx, 0
        JLE !Skip_Loop3
        !Repeat_Loop3:
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
        Mov ESi, Data
        Add ESi, Data_Pointer
        Dec ESi
        MovZX ESi, byte ptr [ ESi ]
        Mov EBx, Colors
        Mov EAx, [ ESi * 4 + EBx ]
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
        StoSD
       { Okay := Data_Pointer <= The_Length }
        Mov EAx, Data_Pointer
        Mov Okay, 1
        Cmp EAx, The_Length
        JBE !Over15
        Mov Okay, 0
        Jmp !All_Done
        !Over15:
       { Room := Image_Pointer <= Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JBE !Over16
        Mov Room, 0
        Jmp !Skip_Loop3
        !Over16:
       { Dec( Count ) }
        Loop !Repeat_Loop3
        !Skip_Loop3:
        Jmp !Over17
       { else }
        !Start_Part4:
       { Inc( Image_Pointer, LongStuff ) }
        MovZX EAx, word ptr LongStuff
        Add Image_Pointer, EAx
        LEA EDi, [ EDi + EAx * 4 ]
        !Over17:
       { Room := Image_Pointer <= Image_Limit }
        Mov EAx, Image_Pointer
        Mov Room, 1
        Cmp EAx, Image_Limit
        JBE !Over18
        Mov Room, 0
        !Over18:
        Jmp !Over19
       { else }
        !Do_Part5:
       { Inc( Image_Pointer, Stuff ) }
        MovZX EAx, byte ptr Stuff
        Add Image_Pointer, EAx
        LEA EDi, [ EDi + EAx * 4 ]
        !Over19:
        Jmp !Big_Loop
        !All_Done:
       { ANM_Decode_Frame := Okay }
        Mov EAx, Okay
      End;
     {$Else}
      Var
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Total,
        LongStuff: Word;
        Stuff: Byte;
        Room,
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANM_Decode_Frame starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
         { With Image_Type( Image^ ) do Begin }
          Mov ESi, Image
         { Data_Pointer := 1 }
          Mov Data_Pointer, 1
         { Image_Limit := X_Area * Y_Area }
          MovZX EAx, word ptr [ ESi ].Image_Type.X_Area
          MovZX EBx, word ptr [ ESi ].Image_Type.Y_Area
         { Image_Pointer := 1 }
          Mov Image_Pointer, 1
          Mul EBx
         { Destination := Addr( Area ) }
          Mov EDi, [ ESi ].Image_Type.Image_Area
          Mov Image_Limit, EAx
         { End }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { If Data[ Data_Pointer ] <> 0 }
          Mov ESi, Data
          Add ESi, Data_Pointer
          Cmp byte ptr [ ESi - 1 ], 0
          JE @Skip_Part1
         { then }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovZX EAx, word ptr [ ESi ]
          Mov LongStuff, Ax
         { Data_Pointer := Succ( Data_Pointer + LongStuff ) }
          Inc EAx
          Add Data_Pointer, EAx
          @Skip_Part1:
         { Okay := True }
          Mov Okay, True
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          LEA EDi, [ EDi + EAx * 4 - 4 ]
         { While ( Data_Pointer < The_Length ) and Okay and Room do }
          @Big_Loop:
          Cmp Room, False
          JE @All_Done
          Mov EAx, Data_Pointer
          Cmp EAx, The_Length
          JAE @All_Done
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Stuff := Data[ Data_Pointer ] }
          Mov ESi, Data
          Add ESi, Data_Pointer
          Mov Al, [ ESi - 1 ]
          Mov Stuff, Al
         { If ShortInt( Stuff ) > 0 }
          Test Al, Al
          JLE @Do_Part1
         { Okay := Data_Pointer < The_Length }
          Mov EAx, Data_Pointer
          Cmp EAx, The_Length
          SetB Okay
          JNB @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop0
         { Count := Stuff }
         { While Okay and Room and ( Count > 0 ) do }
          MovZX ECx, byte ptr Stuff
          Test ECx, ECx
          JLE @Skip_Loop0
          @Repeat_Loop0:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data
          Add ESi, Data_Pointer
          MovZX ESi, byte ptr [ ESi - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSD
         { Okay := Data_Pointer < The_Length }
          Mov EAx, Data_Pointer
          Cmp EAx, The_Length
          SetB Okay
          JNB @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop0
         { Dec( Count ) }
          Loop @Repeat_Loop0
          @Skip_Loop0:
          Jmp @Over19
         { else }
          @Do_Part1:
         { If Stuff = 0 }
          Cmp byte ptr Stuff, 0
          JNE @Do_Part2
         { Okay := ( Data_Pointer + 2 ) <= The_Length }
          Mov EAx, Data_Pointer
          Add EAx, 2
          Cmp EAx, The_Length
          SetBE Okay
          JNBE @All_Done
         { If Okay then }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Total := Data[ Data_Pointer ] }
          Mov ESi, Data
          Add ESi, Data_Pointer
          XOr EAx, EAx
          Dec ESi
          LodSB
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
          Mov Total, Ax
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX ESi, byte ptr [ ESi ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Room := Image_Pointer <= Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop1
         { Count := Total }
          MovZX ECx, word ptr Total
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop1
          @Repeat_Loop1:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSD
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
         { Room := Image_Pointer <= Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop1
         { Dec( Count ) }
          Loop @Repeat_Loop1
          @Skip_Loop1:
          Jmp @Over19
         { else }
          @Do_Part2:
         { Stuff := Stuff and $7F }
          And byte ptr Stuff, $7F
         { If Stuff = 0 then }
          Cmp byte ptr Stuff, 0
          JNE @Do_Part5
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          Mov ESi, Data
          Add ESi, Data_Pointer
          Dec ESi
          LodSW
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
          Mov LongStuff, Ax
         { Okay := Data_Pointer <= The_Length }
          Mov EBx, Data_Pointer
          Cmp EBx, The_Length
          SetBE Okay
          JNBE @All_Done
         { If Integer( LongStuff ) <= 0 then }
          Test Ax, Ax
          JG @Start_Part4
         { If LongStuff = 0 then }
          JNE @Start_Part3
         { Room := False }
          Mov Room, False
          Jmp @Skip_Loop3
         { else }
          @Start_Part3:
         { LongStuff := LongStuff and $7FFF }
          And word ptr LongStuff, $7FFF
         { If LongStuff >= $4000 then }
          Mov Ax, LongStuff
          Cmp Ax, $4000
          JL @Do_Part4
         { LongStuff := LongStuff and $BFFF }
          And word ptr LongStuff, $BFFF
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX ESi, byte ptr [ ESi ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Okay := Data_Pointer <= The_Length }
          Mov EBx, Data_Pointer
          Cmp EBx, The_Length
          SetBE Okay
          JNBE @All_Done
         { If Okay then }
         { Room := Image_Pointer < Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetB Room
          JNB @Skip_Loop2
         { Count := LongStuff }
          MovZX ECx, word ptr LongStuff
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop2
          @Repeat_Loop2:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSD
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
         { Room := Image_Pointer < Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetB Room
          JNB @Skip_Loop2
         { Dec( Count ) }
          Loop @Repeat_Loop2
          @Skip_Loop2:
          Jmp @Skip_Loop3
          @Do_Part4:
         { Room := Image_Pointer < Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetB Room
          JNB @Skip_Loop3
         { Okay := Data_Pointer <= The_Length }
          Mov EAx, Data_Pointer
          Cmp EAx, The_Length
          SetBE Okay
          JNBE @All_Done
         { Count := LongStuff }
          MovZX ECx, word ptr LongStuff
         { While Okay and Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop3
          @Repeat_Loop3:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data
          Add ESi, Data_Pointer
          MovZX ESi, byte ptr [ ESi - 1 ]
          Mov EBx, Colors
          Mov EAx, [ ESi * 4 + EBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSD
         { Okay := Data_Pointer <= The_Length }
          Mov EAx, Data_Pointer
          Cmp EAx, The_Length
          SetBE Okay
          JNBE @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop3
         { Dec( Count ) }
          Loop @Repeat_Loop3
          @Skip_Loop3:
          Jmp @Over17
         { else }
          @Start_Part4:
         { Inc( Image_Pointer, LongStuff ) }
          MovZX EAx, word ptr LongStuff
          Add Image_Pointer, EAx
          LEA EDi, [ EDi + EAx * 4 ]
          @Over17:
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          Jmp @Over19
         { else }
          @Do_Part5:
         { Inc( Image_Pointer, Stuff ) }
          MovZX EAx, byte ptr Stuff
          Add Image_Pointer, EAx
          LEA EDi, [ EDi + EAx * 4 ]
          @Over19:
          Jmp @Big_Loop
          @All_Done:
          PopAD
        End;
       { Set the return code }
        ANM_Decode_Frame := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'ANM_Decode_Frame finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Destination: DImage_Type_Pointer;
        Count,
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Pixel: Image_Element;
        Total,
        LongStuff: Word;
        Stuff: Byte;
        Room,
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ANM_Decode_Frame starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov R8, Data
          Mov R9d, The_Length
         { With Image_Type( Image^ ) do Begin }
          Mov RSi, Image
         { Data_Pointer := 1 }
          Mov Data_Pointer, 1
         { Image_Limit := X_Area * Y_Area }
          MovZX RAx, word ptr [ RSi ].Image_Type.X_Area
          MovZX RBx, word ptr [ RSi ].Image_Type.Y_Area
         { Image_Pointer := 1 }
          Mov Image_Pointer, 1
          Mul RBx
         { Destination := Addr( Area ) }
          Mov RDi, [ RSi ].Image_Type.Image_Area
          Mov R10, RAx
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { If Data[ Data_Pointer ] <> 0 }
          MovSXD RSi, Data_Pointer
          Add RSi, R8
          Cmp byte ptr [ RSi - 1 ], 0
          JE @Skip_Part1
         { then }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovZX EAx, word ptr [ RSi ]
          Mov LongStuff, Ax
         { Data_Pointer := Succ( Data_Pointer + LongStuff ) }
          Inc EAx
          Add Data_Pointer, EAx
          @Skip_Part1:
         { Okay := True }
          Mov Okay, True
         { Room := Image_Pointer <= Image_Limit }
          MovSXD RAx, Image_Pointer
          Cmp RAx, R10
          SetBE Room
          LEA RDi, [ RDi + RAx * 4 - 4 ]
         { While ( Data_Pointer < The_Length ) and Okay and Room do }
          Mov R11, Colors
          @Big_Loop:
          Cmp Room, False
          JE @All_Done
          Cmp Data_Pointer, R9d
          JAE @All_Done
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Stuff := Data[ Data_Pointer ] }
          MovSXD RSi, Data_Pointer
          Add RSi, R8
          Mov Al, [ RSi - 1 ]
          Mov Stuff, Al
         { If ShortInt( Stuff ) > 0 }
          Test Al, Al
          JLE @Do_Part1
         { Okay := Data_Pointer < The_Length }
          Cmp Data_Pointer, R9d
          SetB Okay
          JNB @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          JNBE @Skip_Loop0
         { Count := Stuff }
         { While Okay and Room and ( Count > 0 ) do }
          MovZX RCx, Stuff
          Test ECx, ECx
          JLE @Skip_Loop0
          @Repeat_Loop0:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          MovSXD RSi, Data_Pointer
          Add RSi, R8
          MovZX RBx, byte ptr [ RSi - 1 ]
          Mov EAx, [ R11 + RBx * 4 ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSD
         { Okay := Data_Pointer < The_Length }
          Cmp Data_Pointer, R9d
          SetB Okay
          JNB @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          JNBE @Skip_Loop0
         { Dec( Count ) }
          Loop @Repeat_Loop0
          @Skip_Loop0:
          Jmp @Over19
         { else }
          @Do_Part1:
         { If Stuff = 0 }
          Cmp Stuff, 0
          JNE @Do_Part2
         { Okay := ( Data_Pointer + 2 ) <= The_Length }
          Mov EAx, Data_Pointer
          Add EAx, 2
          Cmp EAx, R9d
          SetBE Okay
          JNBE @All_Done
         { If Okay then }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Total := Data[ Data_Pointer ] }
          MovSXD RSi, Data_Pointer
          XOr RAx, RAx
          LEA RSi, [ RSi + R8 - 1 ]
          LodSB
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
          Mov Total, Ax
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX RBx, byte ptr [ RSi ]
          Mov EAx, [ R11 + RBx * 4 ]
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          JNBE @Skip_Loop1
         { Count := Total }
          MovZX RCx, Total
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop1
          @Repeat_Loop1:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSD
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          JNBE @Skip_Loop1
         { Dec( Count ) }
          Loop @Repeat_Loop1
          @Skip_Loop1:
          Jmp @Over19
         { else }
          @Do_Part2:
         { Stuff := Stuff and $7F }
          And Stuff, $7F
         { If Stuff = 0 then }
          Cmp Stuff, 0
          JNE @Do_Part5
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovSXD RSi, Data_Pointer
          LEA RSi, [ RSi + R8 - 1 ]
          LodSW
          Mov LongStuff, Ax
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Okay := Data_Pointer <= The_Length }
          Cmp Data_Pointer, R9d
          SetBE Okay
          JNBE @All_Done
         { If Integer( LongStuff ) <= 0 then }
          Test Ax, Ax
          JG @Start_Part4
         { If LongStuff = 0 then }
          JNE @Start_Part3
         { Room := False }
          Mov Room, False
          Jmp @Skip_Loop3
         { else }
          @Start_Part3:
         { LongStuff := LongStuff and $7FFF }
          And LongStuff, $7FFF
         { If LongStuff >= $4000 then }
          Mov Ax, LongStuff
          Cmp Ax, $4000
          JL @Do_Part4
         { LongStuff := LongStuff and $BFFF }
          And LongStuff, $BFFF
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX RBx, byte ptr [ RSi ]
          Mov EAx, [ R11 + RBx * 4 ]
         { Okay := Data_Pointer <= The_Length }
          Cmp Data_Pointer, R9d
          SetBE Okay
          JNBE @All_Done
         { If Okay then }
         { Room := Image_Pointer < Image_Limit }
          Cmp Image_Pointer, R10d
          SetB Room
          JNB @Skip_Loop2
         { Count := LongStuff }
          MovZX RCx, LongStuff
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop2
          @Repeat_Loop2:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSD
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
         { Room := Image_Pointer < Image_Limit }
          Cmp Image_Pointer, R10d
          SetB Room
          JNB @Skip_Loop2
         { Dec( Count ) }
          Loop @Repeat_Loop2
          @Skip_Loop2:
          Jmp @Skip_Loop3
          @Do_Part4:
         { Room := Image_Pointer < Image_Limit }
          Cmp Image_Pointer, R10d
          SetB Room
          JNB @Skip_Loop3
         { Okay := Data_Pointer <= The_Length }
          Cmp Data_Pointer, R9d
          SetBE Okay
          JNBE @All_Done
         { Count := LongStuff }
          MovZX RCx, LongStuff
         { While Okay and Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop3
          @Repeat_Loop3:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          MovSXD RSi, Data_Pointer
          MovZX RBx, byte ptr [ RSi + R8 - 1 ]
          Mov EAx, [ R11 + RBx * 4 ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSD
         { Okay := Data_Pointer <= The_Length }
          Cmp Data_Pointer, R9d
          SetBE Okay
          JNBE @All_Done
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          JNBE @Skip_Loop3
         { Dec( Count ) }
          Loop @Repeat_Loop3
          @Skip_Loop3:
          Jmp @Over17
         { else }
          @Start_Part4:
         { Inc( Image_Pointer, LongStuff ) }
          MovZX RAx, LongStuff
          Add Image_Pointer, EAx
          LEA RDi, [ RDi + RAx * 4 ]
          @Over17:
         { Room := Image_Pointer <= Image_Limit }
          Cmp Image_Pointer, R10d
          SetBE Room
          Jmp @Over19
         { else }
          @Do_Part5:
         { Inc( Image_Pointer, Stuff ) }
          MovZX RAx, Stuff
          Add Image_Pointer, EAx
          LEA RDi, [ RDi + RAx * 4 ]
          @Over19:
          Jmp @Big_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Arm}
       {$IfDef Arm32}
        Asm
         (* Data_Pointer := 1 *)
          Mov R0, #1
          StR R0, Data_Pointer
         (* Image_Pointer := 1 *)
          StR R0, Image_Pointer
         (* With Image_Type( Image^ ) do *)
          LdR R0, Image
         (* Image_Limit := X_Area * Y_Area *)
          LdRH R1, [ R0, Image_Type.X_Area ]
          LdRH R2, [ R0, Image_Type.Y_Area ]
          Mul R3, R1, R2
          StR R3, Image_Limit
         (* Destination := Image_Area *)
          LdR R1, [ R0, Image_Type.Image_Area ]
          StR R1, Destination
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Data_Pointer := 1 *)
          Mov W0, #1
          StR W0, Data_Pointer
         (* Image_Pointer := 1 *)
          StR W0, Image_Pointer
         (* With Image_Type( Image^ ) do *)
          LdR X0, Image
         (* Image_Limit := X_Area * Y_Area *)
          LdRH W1, [ X0, Image_Type.X_Area ]
          LdRH W2, [ X0, Image_Type.Y_Area ]
          Mul W3, W1, W2
          StR W3, Image_Limit
         (* Destination := Image_Area *)
          LdR X1, [ X0, Image_Type.Image_Area ]!
          StR X1, Destination
        End [ 'X0', 'X1', 'W2', 'W3' ];
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       { Skip extra stuff }
        Inc( Data_Pointer );
        If Data[ Data_Pointer ] <> 0
          then
            Begin
              Inc( Data_Pointer );
              LongStuff := Get_Word( Data[ Data_Pointer ] );
              Data_Pointer := Succ( Data_Pointer + LongStuff );
            End;
        Okay := True;
        Room := Image_Pointer <= Image_Limit;
        While Okay and Room and ( Data_Pointer < The_Length ) do
          Begin
            Inc( Data_Pointer );
            Stuff := Data[ Data_Pointer ];
            If ShortInt( Stuff ) > 0
              then
                Begin
                 {$IfDef Arm32}
                  Asm
                   (* Count := Stuff *)
                    LdRB R4, Stuff
                   (* Okay := Data_Pointer < The_Length *)
                    LdR R0, Data_Pointer
                    LdR R1, The_Length
                    Cmp R0, R1
                    MovLt R0, True
                    MovGE R0, False
                    StRB R0, Okay
                   (* Room := Image_Pointer <= Image_Limit *)
                    LdR R5, Image_Pointer
                    LdR R1, Image_Limit
                    Cmp R5, R1
                    MovLE R0, True
                    MovGt R0, False
                    StRB R0, Room
                   (* While Okay and Room and ( Count > 0 ) do *)
                    .LRepeat:
                    LdRB R1, Okay
                    LdRB R2, Room
                    Cmp R1, False
                    BEq .LOver
                    Cmp R2, False
                    BEq .LOver
                    Cmp R4, #0
                    BLE .LOver
                   (* Inc( Data_Pointer ) *)
                    LdR R0, Data_Pointer
                    Add R1, R0, #1
                    StR R1, Data_Pointer
                   (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                    LdR R1, Data
                    LdRB R1, [ R1, R0 ]
                    LdR R0, Colors
                    LdR R0, [ R0, R1, LSL #2 ]
                   (* Destination^[ Image_Pointer ] := Pixel *)
                    LdR R2, Destination
                    Sub R3, R5, #1
                    StR R0, [ R2, R3, LSL #2 ]
                   (* Inc( Image_Pointer ) *)
                    Add R5, R5, #1
                    StR R5, Image_Pointer
                   (* Okay := Data_Pointer < The_Length *)
                    LdR R0, Data_Pointer
                    LdR R1, The_Length
                    Cmp R0, R1
                    MovLt R0, True
                    MovGE R0, False
                    StRB R0, Okay
                   (* Room := Image_Pointer <= Image_Limit *)
                    LdR R1, Image_Limit
                    Cmp R5, R1
                    MovLE R0, True
                    MovGt R0, False
                    StRB R0, Room
                   (* Dec( Count ) *)
                    Sub R4, R4, #1
                    B .LRepeat
                    .LOver:
                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                 {$Else}
                 {$IfDef Arm64}
                  Asm
                   (* Okay := Data_Pointer < The_Length *)
                    LdR W0, Data_Pointer
                    LdR W9, The_Length
                   (* Room := Image_Pointer <= Image_Limit *)
                    LdR W5, Image_Pointer
                    LdR W2, Image_Limit
                    Cmp W0, W9
                    CSet W0, Lt
                    Cmp W5, W2
                    CSet W1, LE
                    StRB W0, Okay
                    StRB W1, Room
                   (* Count := Stuff *)
                    LdRB W4, Stuff
                    LdR X6, Data
                    LdR X7, Colors
                    LdR X8, Destination
                   (* While Okay and Room and ( Count > 0 ) do *)
                    .LRepeat:
                    CBZ W0, .LOver
                    CBZ W1, .LOver
                    Cmp W4, WZR
                    B.LE .LOver
                   (* Inc( Data_Pointer ) *)
                    LdR W0, Data_Pointer
                    Add W1, W0, #1
                    StR W1, Data_Pointer
                   (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                    LdRB W1, [ X6, X0 ]
                    LdR W0, [ X7, X1, LSL #2 ]
                   (* Destination^[ Image_Pointer ] := Pixel *)
                    Sub X3, X5, #1
                    StR W0, [ X8, X3, LSL #2 ]
                   (* Inc( Image_Pointer ) *)
                    Add W5, W5, #1
                   (* Okay := Data_Pointer < The_Length *)
                    LdR W0, Data_Pointer
                    StR W5, Image_Pointer
                    Cmp W0, W9
                    CSet W0, Lt
                   (* Room := Image_Pointer <= Image_Limit *)
                    Cmp W5, W2
                    CSet W1, LE
                    StRB W0, Okay
                    StRB W1, Room
                   (* Dec( Count ) *)
                    Sub W4, W4, #1
                    B .LRepeat
                    .LOver:
                  End [ 'X0', 'X1', 'W2', 'X3', 'W4', 'X5', 'X6', 'X7', 'X8', 'W9' ];
                 {$Else}
                  Unfinished.
                 {$EndIf} {Arm64}
                 {$EndIf} {Arm32}
                End
              else
                If Stuff = 0
                  then
                    Begin
                      Okay := ( Data_Pointer + 2 ) <= The_Length;
                      If Okay
                        then
                          Begin
                            Inc( Data_Pointer );
                            Total := Data[ Data_Pointer ];
                            Inc( Data_Pointer );
                            Pixel := Colors[ Data[ Data_Pointer ] ];
                            Room := Image_Pointer <= Image_Limit;
                           {$IfDef Arm32}
                            Asm
                             (* Count := Total *)
                              LdRH R4, Total
                             (* While Room and ( Count > 0 ) do *)
                              LdR R5, Pixel
                              LdR R6, Image_Pointer
                              .LRepeat:
                              LdRB R2, Room
                              Cmp R2, False
                              BEq .LOver
                              Cmp R4, #0
                              BLE .LOver
                             (* Destination^[ Image_Pointer ] := Pixel *)
                              LdR R2, Destination
                              Sub R3, R6, #1
                              StR R5, [ R2, R3, LSL #2 ]
                             (* Inc( Image_Pointer ) *)
                              Add R6, R6, #1
                              StR R6, Image_Pointer
                             (* Room := Image_Pointer <= Image_Limit *)
                              LdR R1, Image_Limit
                              Cmp R6, R1
                              MovLE R0, True
                              MovGt R0, False
                             (* Dec( Count ) *)
                              Sub R4, R4, #1
                              StRB R0, Room
                              B .LRepeat
                              .LOver:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                              LdRB W0, Room
                              LdR W1, Image_Limit
                              LdR X2, Destination
                             (* Count := Total *)
                              LdRH W4, Total
                             (* While Room and ( Count > 0 ) do *)
                              LdR W5, Pixel
                              LdR W6, Image_Pointer
                              .LRepeat:
                              CBZ W0, .LOver
                              Cmp W4, WZR
                              B.LE .LOver
                             (* Destination^[ Image_Pointer ] := Pixel *)
                              Sub X3, X6, #1
                             (* Inc( Image_Pointer ) *)
                              Add W6, W6, #1
                              StR W5, [ X2, X3, LSL #2 ]
                              StR W6, Image_Pointer
                             (* Room := Image_Pointer <= Image_Limit *)
                              Cmp W6, W1
                              CSet W0, LE
                             (* Dec( Count ) *)
                              Sub W4, W4, #1
                              StRB W0, Room
                              B .LRepeat
                              .LOver:
                            End [ 'W0', 'W1', 'X2', 'X3', 'W4', 'W5', 'X6' ];
                           {$Else}
                            Unfinished.
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                          End;
                    End
                  else
                    Begin
                      Stuff := Stuff and $7F;
                      If Stuff = 0
                        then
                          Begin
                            Inc( Data_Pointer );
                            LongStuff := Get_Word( Data[ Data_Pointer ] );
                            Inc( Data_Pointer );
                            Okay := Data_Pointer <= The_Length;
                            If Integer( LongStuff ) <= 0
                              then
                                If LongStuff = 0
                                  then
                                    Room := False { all done }
                                  else
                                    Begin
                                      LongStuff := LongStuff and $7FFF;
                                      If LongStuff >= $4000
                                        then
                                          Begin
                                            LongStuff := LongStuff and $BFFF;
                                            Inc( Data_Pointer );
                                            Pixel := Colors[ Data[ Data_Pointer ] ];
                                            Okay := Data_Pointer <= The_Length;
                                           {$IfDef Arm32}
                                            Asm
                                             (* If Okay then *)
                                              LdRB R1, Okay
                                              Cmp R1, False
                                              BEq .LOver
                                             (* Count := LongStuff *)
                                              LdRH R4, LongStuff
                                             (* Room := Image_Pointer < Image_Limit *)
                                              LdR R6, Image_Pointer
                                              LdR R1, Image_Limit
                                              Cmp R6, R1
                                              MovLt R0, True
                                              MovGE R0, False
                                              StRB R0, Room
                                             (* While Room and ( Count > 0 ) do *)
                                              LdR R5, Pixel
                                              .LRepeat:
                                              LdRB R2, Room
                                              Cmp R2, False
                                              BEq .LOver
                                              Cmp R4, #0
                                              BLE .LOver
                                             (* Destination^[ Image_Pointer ] := Pixel *)
                                              LdR R2, Destination
                                              Sub R3, R6, #1
                                              StR R5, [ R2, R3, LSL #2 ]
                                             (* Inc( Image_Pointer ) *)
                                              Add R6, R6, #1
                                              StR R6, Image_Pointer
                                             (* Room := Image_Pointer < Image_Limit *)
                                              LdR R1, Image_Limit
                                              Cmp R6, R1
                                              MovLt R0, True
                                              MovGE R0, False
                                              StRB R0, Room
                                             (* Dec( Count ) *)
                                              Sub R4, R4, #1
                                              B .LRepeat
                                              .LOver:
                                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                           {$Else}
                                           {$IfDef Arm64}
                                            Asm
                                             (* If Okay then *)
                                              LdRB W0, Okay
                                              LdR W1, Image_Limit
                                              LdR X2, Destination
                                              CBZ W0, .LOver
                                             (* Count := LongStuff; Room := Image_Pointer < Image_Limit *)
                                              LdR W6, Image_Pointer
                                              LdRH W4, LongStuff
                                              Cmp W6, W1
                                              CSet W0, Lt
                                             (* While Room and ( Count > 0 ) do *)
                                              LdR W5, Pixel
                                              StRB W0, Room
                                              .LRepeat:
                                              CBZ W0, .LOver
                                              Cmp W4, WZR
                                              B.LE .LOver
                                             (* Destination^[ Image_Pointer ] := Pixel *)
                                              Sub X3, X6, #1
                                             (* Inc( Image_Pointer ) *)
                                              Add W6, W6, #1
                                              StR W5, [ X2, X3, LSL #2 ]
                                              StR W6, Image_Pointer
                                             (* Room := Image_Pointer < Image_Limit *)
                                              Cmp W6, W1
                                              CSet W0, Lt
                                             (* Dec( Count ) *)
                                              Sub W4, W4, #1
                                              StRB W0, Room
                                              B .LRepeat
                                              .LOver:
                                            End [ 'W0', 'W1', 'X2', 'X3', 'W4', 'W5', 'W6' ];
                                           {$Else}
                                            Unfinished.
                                           {$EndIf} {Arm64}
                                           {$EndIf} {Arm32}
                                          End
                                        else
                                          Begin
                                           {$IfDef Arm32}
                                            Asm
                                             (* Count := LongStuff *)
                                              LdRH R4, LongStuff
                                             (* Okay := Data_Pointer <= The_Length *)
                                              LdR R0, Data_Pointer
                                              LdR R1, The_Length
                                              Cmp R0, R1
                                              MovLE R0, True
                                              MovGt R0, False
                                              StRB R0, Okay
                                             (* Room := Image_Pointer < Image_Limit *)
                                              LdR R5, Image_Pointer
                                              LdR R1, Image_Limit
                                              Cmp R5, R1
                                              MovLt R0, True
                                              MovGE R0, False
                                              StRB R0, Room
                                             (* While Okay and Room and ( Count > 0 ) do *)
                                              .LRepeat:
                                              LdRB R1, Okay
                                              LdRB R2, Room
                                              Cmp R1, False
                                              BEq .LOver
                                              Cmp R2, False
                                              BEq .LOver
                                              Cmp R4, #0
                                              BLE .LOver
                                             (* Inc( Data_Pointer ) *)
                                              LdR R0, Data_Pointer
                                              Add R1, R0, #1
                                              StR R1, Data_Pointer
                                             (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                                              LdR R1, Data
                                              LdRB R1, [ R1, R0 ]
                                              LdR R0, Colors
                                              LdR R0, [ R0, R1, LSL #2 ]
                                             (* Destination^[ Image_Pointer ] := Pixel *)
                                              LdR R2, Destination
                                              Sub R3, R5, #1
                                              StR R0, [ R2, R3, LSL #2 ]
                                             (* Inc( Image_Pointer ) *)
                                              Add R5, R5, #1
                                              StR R5, Image_Pointer
                                             (* Okay := Data_Pointer <= The_Length *)
                                              LdR R0, Data_Pointer
                                              LdR R1, The_Length
                                              Cmp R0, R1
                                              MovLE R0, True
                                              MovGt R0, False
                                              StRB R0, Okay
                                             (* Room := Image_Pointer <= Image_Limit *)
                                              LdR R1, Image_Limit
                                              Cmp R5, R1
                                              MovLE R0, True
                                              MovGt R0, False
                                              StRB R0, Room
                                             (* Dec( Count ) *)
                                              Sub R4, R4, #1
                                              B .LRepeat
                                              .LOver:
                                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
                                           {$Else}
                                           {$IfDef Arm64}
                                            Asm
                                             (* Okay := Data_Pointer <= The_Length *)
                                              LdR W0, Data_Pointer
                                              LdR W7, The_Length
                                             (* Room := Image_Pointer < Image_Limit *)
                                              LdR W5, Image_Pointer
                                              LdR W6, Image_Limit
                                              Cmp W0, W7
                                              CSet W0, LE
                                              Cmp W5, W6
                                              CSet W1, Lt
                                              StRB W0, Okay
                                              StRB W1, Room
                                             (* Count := LongStuff *)
                                              LdRH W4, LongStuff
                                              LdR X8, Data
                                              LdR X9, Colors
                                              LdR X10, Destination
                                             (* While Okay and Room and ( Count > 0 ) do *)
                                              .LRepeat:
                                              CBZ W0, .LOver
                                              CBZ W1, .LOver
                                              Cmp W4, WZR
                                              B.LE .LOver
                                             (* Inc( Data_Pointer ) *)
                                              LdR W0, Data_Pointer
                                              Add W1, W0, #1
                                              StR W1, Data_Pointer
                                             (* Pixel := Colors[ Data[ Data_Pointer ] ] *)
                                              LdRB W1, [ X8, X0 ]
                                              LdR W0, [ X9, X1, LSL #2 ]
                                             (* Destination^[ Image_Pointer ] := Pixel *)
                                              Sub X3, X5, #1
                                             (* Inc( Image_Pointer ) *)
                                              Add W5, W5, #1
                                              StR W0, [ X10, X3, LSL #2 ]
                                              StR W5, Image_Pointer
                                             (* Okay := Data_Pointer <= The_Length *)
                                              LdR W0, Data_Pointer
                                              Cmp W0, W7
                                              CSet W0, LE
                                             (* Room := Image_Pointer <= Image_Limit *)
                                              Cmp W5, W6
                                              CSet W1, LE
                                              StRB W0, Okay
                                              StRB W1, Room
                                             (* Dec( Count ) *)
                                              Sub W4, W4, #1
                                              B .LRepeat
                                              .LOver:
                                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'W6', 'W7', 'X8', 'X9', 'X10' ];
                                           {$Else}
                                            Unfinished.
                                           {$EndIf} {Arm64}
                                           {$EndIf} {Arm32}
                                          End;
                                    End
                              else
                                Inc( Image_Pointer, LongStuff );
                            Room := Image_Pointer <= Image_Limit;
                          End
                        else
                          Inc( Image_Pointer, Stuff );
                    End;
          End;
       {$Else}
        Data_Pointer := 1;
        Image_Pointer := 1;
        With Image_Type( Image^ ) do
          Begin
            Image_Limit := X_Area * Y_Area;
            Destination := Image_Area;
          End;
       { Skip extra stuff }
        Inc( Data_Pointer );
        If Data[ Data_Pointer ] <> 0
          then
            Begin
              Inc( Data_Pointer );
              LongStuff := Get_Word( Data[ Data_Pointer ] );
              Data_Pointer := Succ( Data_Pointer + LongStuff );
            End;
        Okay := True;
        Room := Image_Pointer <= Image_Limit;
        While Okay and Room and ( Data_Pointer < The_Length ) do
          Begin
            Inc( Data_Pointer );
            Stuff := Data[ Data_Pointer ];
            If ShortInt( Stuff ) > 0
              then
                Begin
                  Okay := Data_Pointer < The_Length;
                  Room := Image_Pointer <= Image_Limit;
                  Count := Stuff;
                  While Okay and Room and ( Count > 0 ) do
                    Begin
                      Inc( Data_Pointer );
                      Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ];
                      Inc( Image_Pointer );
                      Okay := Data_Pointer < The_Length;
                      Room := Image_Pointer <= Image_Limit;
                      Dec( Count );
                    End;
                End
              else
                If Stuff = 0
                  then
                    Begin
                      Okay := ( Data_Pointer + 2 ) <= The_Length;
                      If Okay
                        then
                          Begin
                            Inc( Data_Pointer );
                            Total := Data[ Data_Pointer ];
                            Inc( Data_Pointer );
                            Pixel := Colors[ Data[ Data_Pointer ] ];
                            Room := Image_Pointer <= Image_Limit;
                            Count := Total;
                            While Room and ( Count > 0 ) do
                              Begin
                                Destination^[ Image_Pointer ] := Pixel;
                                Inc( Image_Pointer );
                                Room := Image_Pointer <= Image_Limit;
                                Dec( Count );
                              End;
                          End;
                    End
                  else
                    Begin
                      Stuff := Stuff and $7F;
                      If Stuff = 0
                        then
                          Begin
                            Inc( Data_Pointer );
                            LongStuff := Get_Word( Data[ Data_Pointer ] );
                            Inc( Data_Pointer );
                            Okay := Data_Pointer <= The_Length;
                            If Integer( LongStuff ) <= 0
                              then
                                If LongStuff = 0
                                  then
                                    Room := False { all done }
                                  else
                                    Begin
                                      LongStuff := LongStuff and $7FFF;
                                      If LongStuff >= $4000
                                        then
                                          Begin
                                            LongStuff := LongStuff and $BFFF;
                                            Inc( Data_Pointer );
                                            Pixel := Colors[ Data[ Data_Pointer ] ];
                                            Okay := Data_Pointer <= The_Length;
                                            If Okay
                                              then
                                                Begin
                                                  Room := Image_Pointer < Image_Limit;
                                                  Count := LongStuff;
                                                  While Room and ( Count > 0 ) do
                                                    Begin
                                                      Destination^[ Image_Pointer ] := Pixel;
                                                      Inc( Image_Pointer );
                                                      Room := Image_Pointer < Image_Limit;
                                                      Dec( Count );
                                                    End;
                                                End;
                                          End
                                        else
                                          Begin
                                            Room := Image_Pointer < Image_Limit;
                                            Okay := Data_Pointer <= The_Length;
                                            Count := LongStuff;
                                            While Okay and Room and ( Count > 0 ) do
                                              Begin
                                                Inc( Data_Pointer );
                                                Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ];
                                                Inc( Image_Pointer );
                                                Okay := Data_Pointer <= The_Length;
                                                Room := Image_Pointer <= Image_Limit;
                                                Dec( Count );
                                              End;
                                          End;
                                    End
                              else
                                Inc( Image_Pointer, LongStuff );
                            Room := Image_Pointer <= Image_Limit;
                          End
                        else
                          Inc( Image_Pointer, Stuff );
                    End;
          End;
       {$EndIf} {Arm}
       {$EndIf} {AMD64}
       { Set the return code }
        ANM_Decode_Frame := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'ANM_Decode_Frame finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  My Decoder - Start.

    This method sets up the decoder
    object.

***************************************)

    Constructor My_Decoder.Start;
      Const
        Title = 'My_Decoder.Get_ANM_Frame';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        SetUp;
        Image := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  My Decoder - Get ANM frame.

    This function gets the frame from
    the ANM file.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function My_Decoder.Get_ANM_Frame( Var Infile: File; Large_Page_Amount: Word; Var Buffer: Memory_Byte_Type;
                                       Current_Frame: Word; Var Picture: Picture_Type; Var Frames: Integer ): LongInt;
      Const
        Title = 'My_Decoder.Get_ANM_Frame';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the table }
        My_Result := Read_ANM_Table( Infile );
       { Map the table }
        If My_Result = 0
          then
            My_Result := Map_ANM_Table( Infile, Large_Page_Amount );
       { Find the image page }
        If My_Result = 0
          then
            Begin
              If Current_Frame = Picture.Restart_Total
                then
                  Begin
                    Current_Frame := 1;
                    Frames := 0;
                  End;
              If Find_Image_Page( Current_Frame, Large_Page_Amount )
                then
                  My_Result := ANM_Seek_To( Infile )
                else
                  My_Result := Internal_Error;
            End;
       { Read the image }
        If My_Result = 0
          then
            My_Result := File_Read( Infile, Buffer, The_Length );
        If My_Result = 0
          then
            If Buffer[ 1 ] <> 66
              then
                My_Result := Invalid_Format;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, error', My_Result );
             {$EndIf}
              Get_ANM_Frame := My_Result;
              Exit;
            End;
       { Lock the structure }
        My_Result := Image_Type( Image^ ).Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type( Image^ ).Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdAnmT.' + Title + ': Image_Type( Image^ ).Reserve_Fast error', My_Result );
             {$EndIf}
              Get_ANM_Frame := My_Result;
              Exit;
            End;
       { Decode the frame }
        If not ANM_Decode_Frame( Buffer, Image, The_Length, Picture.Global_Array )
          then
            My_Result := Decode_Error;
       { Set the return code }
        Get_ANM_Frame := My_Result;
       { Release the structure }
        My_Result := Image_Type( Image^ ).Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type( Image^ ).Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdAnmT.' + Title + ': Image_Type( Image^ ).Release_Fast error', My_Result );
             {$EndIf}
              Get_ANM_Frame := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My_Decoder - Read ANM color map.

    This function read the color palette from the
    ANM infile and converts the information to the
    cooresponding colors in the color array.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function My_Decoder.Read_ANM_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type ): LongInt;
      Const
        Title = 'My_Decoder.Read_ANM_Color_Map';
      Var
        My_Result: LongInt;
        Indexer: LongWord;
        Color_Data: Packed Array[ 0 .. 255 ] of Color_Data_Type;
        Color_Map: Color_Map_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the palette }
        My_Result := File_Read( Infile, Color_Data, SizeOf( Color_Data ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read error', My_Result );
             {$EndIf}
              Read_ANM_Color_Map := My_Result;
             Exit;
            End;
       { Remap the color }
        For Indexer := 0 to 255 do
          With Color_Data[ Indexer ] do
            Begin
              Color_Map[ Indexer ].Red := Red;
              Color_Map[ Indexer ].Blue := Blue;
              Color_Map[ Indexer ].Green := Green;
            End;
        Map_Colors( Color_Map, Color_Array, 256, True );
       { Set the return code }
        Read_ANM_Color_Map := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal read ANM image.

    As previously defined.

***************************************)

    Function Internal_Read_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Read_ANM_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Decoder: My_Decoder;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Image <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Image is nil' );
             {$EndIf}
              Internal_Read_ANM_Image := Invalid_Pointer;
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
              Internal_Read_ANM_Image := My_Result;
              Exit;
            End;
       { Get the pointer and lock the structure }
        Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
        If Picture_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Get_Picture_Pointer_And_Reserve error' );
             {$EndIf}
              Internal_Read_ANM_Image := Internal_Error;
              Exit;
            End;
       { Start the decoder }
        Decoder.Start;
       { Read header }
        My_Result := Decoder.Read_And_Verify_Header( Infile );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_And_Verify_Header error', My_Result );
             {$EndIf}
              Internal_Read_ANM_Image := My_Result;
              My_Result := Picture_Pointer^.Release_Fast;
              Exit;
            End;
       { Retrieve information from the header }
        With Decoder.Header, Picture_Pointer^ do
          Begin
            Last_Width := Width;
            Last_Height := Height;
            Frames := Frame;
            Restart_Total := Frame;
            Total_Page_Number := Number_Large_Pages;
            If Frames_Per_Second > 0
              then
                Image_Speed := 100 div Frames_Per_Second;
          End;
       { Read the color map }
        My_Result := Decoder.Read_ANM_Color_Map( Infile, Picture_Pointer^.Global_Array );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Decoder.Read_ANM_Color_Map error', My_Result );
             {$EndIf}
              Internal_Read_ANM_Image := My_Result;
              My_Result := Picture_Pointer^.Release_Fast;
              Exit;
            End;
       { Move position to start of image }
        My_Result := File_Position( Infile, Picture_Pointer^.Restart_Offset );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Position error', My_Result );
             {$EndIf}
              Internal_Read_ANM_Image := My_Result;
              My_Result := Picture_Pointer^.Release_Fast;
              Exit;
            End;
        With Picture_Pointer^ do
          Begin
           { Be sure this hasn't yet been allocated }
            If The_Large_Page <> Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, The_Large_Page is already allocated' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PcRdAnmT.' + Title + ': The_Large_Page is already allocated', Out_Of_Range );
                 {$EndIf}
                  Internal_Read_ANM_Image := Out_Of_Range;
                  My_Result := Picture_Pointer^.Release_Fast;
                  Exit;
                End;
           { Determine size needed }
            The_Large_Page_Size := ( Decoder.Header.Width * Decoder.Header.Height );
           { Attempt memory allocation }
            If BlockAvail >= The_Large_Page_Size
              then
                GetMem_Lock( The_Large_Page, The_Large_Page_Size );
           { Check allocation }
            If The_Large_Page = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting: Memory allocation error' );
                 {$EndIf}
                  Internal_Read_ANM_Image := Out_Of_Memory;
                  My_Result := Picture_Pointer^.Release_Fast;
                  Exit;
                End;
           { Allocate the image buffer }
            Image := Allocate_Biggest_Possible_Buffer( Last_Width, Last_Height );
            If Image = Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting: Allocate Buffer error' );
                 {$EndIf}
                  Internal_Read_ANM_Image := Out_Of_Memory;
                  My_Result := Picture_Pointer^.Release_Fast;
                  Exit;
                End;
           { Set up the image for decoder }
            Decoder.Image := Image;
           { Read in the first image }
            Current_Frame := 0;
            Image_Fill( Image, Clear );
            My_Result := Decoder.Get_ANM_Frame( Infile, Total_Page_Number, The_Large_Page^,
                                                Current_Frame, Picture_Pointer^, Frames );
           { Update Image type }
            If My_Result = 0
              then
                Image_Encoding_Style := ANM;
           { Set up for next frame }
            Inc( Current_Frame );
            Dec( Frames );
          End;
       { Set the return code }
        Internal_Read_ANM_Image := My_Result;
       { Release the structure }
        My_Result := Picture_Pointer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Read_ANM_Image := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal update ANM image.

    As previously defined.

***************************************)

    Function Internal_Update_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): LongInt;
      Const
        Title = 'Internal_Update_ANM_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Decoder: My_Decoder;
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
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
              Internal_Update_ANM_Image := Invalid_Pointer;
              Exit;
            End;
        My_Result := Threads.Check_Thread( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Thread error', My_Result );
             {$EndIf}
              Internal_Update_ANM_Image := My_Result;
              Exit;
            End;
       { Get the pointer and lock the structure }
        Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
        If Picture_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Get_Picture_Pointer_And_Reserve error' );
             {$EndIf}
              Internal_Update_ANM_Image := Internal_Error;
              Exit;
            End;
       { Start the decoder }
        Decoder.Start;
       { Set decoder image }
        Decoder.Image := Image;
       { Move to proper place in the file }
        My_Result := File_Seek( Infile, Picture_Pointer^.Restart_Offset );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Seek error', My_Result );
             {$EndIf}
              Internal_Update_ANM_Image := My_Result;
              My_Result := Picture_Pointer^.Release_Fast;
              Exit;
            End;
        With Picture_Pointer^ do
          Begin
            If The_Large_Page = Nil
              then
                Begin
                 { Allocate the large page if needed }
                  The_Large_Page_Size := ( Picture_Pointer^.Last_Width * Picture_Pointer^.Last_Height ) * 2;
                  If BlockAvail >= The_Large_Page_Size
                    then
                      GetMem_Lock( The_Large_Page, The_Large_Page_Size );
                  If The_Large_Page = Nil
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, GetMem error' );
                       {$EndIf}
                        Internal_Update_ANM_Image := Out_Of_Memory;
                        My_Result := Picture_Pointer^.Release_Fast;
                        Exit;
                      End;
                End;
           { Read in the image frame }
            My_Result := Decoder.Get_ANM_Frame( Infile, Total_Page_Number, The_Large_Page^,
                                                Current_Frame, Picture_Pointer^, Frames );
            Inc( Current_Frame );
          End;
        If Frames > 0
          then
            Dec( Frames )
          else
            Begin
             { Set to restart the animation }
              Frames := Picture_Pointer^.Restart_Total;
              Picture_Pointer^.Current_Frame := 1;
            End;
       { Set the return code }
        Internal_Update_ANM_Image := My_Result;
       { Release the structure }
        My_Result := Picture_Pointer^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
             {$EndIf}
              Internal_Update_ANM_Image := My_Result;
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
    TSetup( Trace_File, 'PcRdAnmT.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdAnmT initialized' );
   {$EndIf}
  End.


