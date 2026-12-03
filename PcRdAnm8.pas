(*****************************************************************************

  Picture Read ANM 8
    Unit version 2.34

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
    2.20 - Updated code to seperate common elements in new unit.
    2.21 - Updated code for tracing.
    2.30 - Updated code for updated PicAnmCr.
    2.31 - Minor code updates & fixes.
    2.32 - Changed some code for speed and reduced code size.
    2.33 - More optimizations for speed.
    2.34 - More tweaks for faster performance.

  Authors:
    Paul Renaud - 2025, 2020-2023, 2015-2018, 1996-1999, 2001-2003.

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

Unit PcRdAnm8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      MiscBase;

(***************************************

  Function:  Internal read ANM image.

    This function attempts to read in a
    ANM image from a  file and put it in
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

    Function Internal_Read_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;

(***************************************

  Function:  Internal update ANM image.

    This function attempts to read in
    the changes to an ANM image from a
    file and add them to the image.  The
    record size of the file is assumed
    to be one byte in length. Image is
    expected to hold the very last ANM
    image that was read in.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Update_ANM_Image( Var Infile: File; Var Image: Pointer;
                                        Var Frames: Integer; Thread: Word ): Integer_Type;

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
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      Images8,
      ImgBase8,
      ImgSprt8,
      MemLock,
      PicAnmCr,
      PicRdCr8,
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

    Type
     { This defines the decoder structure }
      My_Decoder = Object( ANM_Decoder_Type )
                     Image: Pointer;
                     Constructor Start;
                     Function Get_ANM_Frame( Var Infile: File; Large_Page_Amount: Word;
                                             Var Buffer: Memory_Byte_Type; Current_Frame: Word;
                                             Var Picture: Picture_Type; Var Frames: Integer ): Integer_Type;
                     Function Read_ANM_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type ): Integer_Type;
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
        Destination: BImage_Type_Pointer;
        Count,
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Pixel: Integer;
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
        Mov Image_Limit, EAx
       { Destination := Addr( Area ) }
        Mov EDi, [ ESi ].Image_Type.Image_Area
       { End }
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
       { If Data[ Data_Pointer ] <> 0 then }
        Mov ESi, Data
        Add ESi, Data_Pointer
        Dec ESi
        Cmp byte ptr [ ESi ], 0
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
        Add EDi, Image_Pointer
        Dec EDi
       { While Okay and Room and ( Data_Pointer < The_Length ) do }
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
        Dec ESi
        Mov Al, [ ESi ]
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
        MovZX EBx, byte ptr [ ESi ]
        Mov ESi, Colors
        Mov Al, [ ESi + EBx ]
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
        StoSB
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
        XOr EAx, EAx
        Add ESi, Data_Pointer
        Dec ESi
        LodSB
       { Inc( Data_Pointer ) }
        Inc dword ptr Data_Pointer
        Mov Total, Ax
       { Pixel := Colors[ Data[ Data_Pointer ] ] }
        MovZX EBx, byte ptr [ ESi ]
        Mov ESi, Colors
        Mov Al, [ ESi + EBx ]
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
        StoSB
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
        MovZX EBx, byte ptr [ ESi ]
        Mov ESi, Colors
        Mov Al, [ ESi + EBx ]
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
        StoSB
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
        MovZX EBx, byte ptr [ ESi ]
        Mov ESi, Colors
        Mov Al, [ ESi + EBx ]
       { Inc( Image_Pointer ) }
        Inc dword ptr Image_Pointer
        StoSB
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
        Add EDi, EAx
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
        Add EDi, EAx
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
        Asm
          PushAD
          ClD
         { With Image_Type( Image^ ) do Begin }
          Mov ESi, Image
         { Data_Pointer := 1 }
          Mov Data_Pointer, 1
         { Image_Limit := X_Area * Y_Area }
          MovZX EAx, [ ESi ].Image_Type.X_Area
          MovZX EBx, [ ESi ].Image_Type.Y_Area
         { Image_Pointer := 1 }
          Mov Image_Pointer, 1
          Mul EBx
         { Destination := Addr( Area ) }
          Mov EDi, [ ESi ].Image_Type.Image_Area
          Mov Image_Limit, EAx
         { End }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { If Data[ Data_Pointer ] <> 0 then }
          Mov ESi, Data
          Add ESi, Data_Pointer
          Cmp byte ptr [ ESi - 1 ], 0
          JE @Skip_Part1
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovZX EAx, word ptr [ ESi - 1 ]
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
          LEA EDi, [ EDi + EAx - 1 ]
         { While Okay and Room and ( Data_Pointer < The_Length ) do }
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
          Cmp Stuff, 0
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
          MovZX ECx, Stuff
          Test ECx, ECx
          JLE @Skip_Loop0
          @Repeat_Loop0:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data
          Add ESi, Data_Pointer;
          MovZX EBx, byte ptr [ ESi - 1 ]
          Mov ESi, Colors
          Mov Al, [ ESi + EBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSB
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
          Cmp Stuff, 0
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
          XOr EAx, EAx
          Add ESi, Data_Pointer
          Dec ESi
          LodSB
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
          Mov Total, Ax
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX EBx, byte ptr [ ESi ]
          Mov ESi, Colors
          Mov Al, [ ESi + EBx ]
         { Room := Image_Pointer <= Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop1
         { Count := Total }
          MovZX ECx, Total
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop1
          @Repeat_Loop1:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSB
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
          And Stuff, $7F
         { If Stuff = 0 then }
          Cmp Stuff, 0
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
          MovZX EBx, byte ptr [ ESi ]
          Mov ESi, Colors
          Mov Al, [ ESi + EBx ]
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
          MovZX ECx, LongStuff
         { While Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop2
          @Repeat_Loop2:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSB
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
          MovZX ECx, LongStuff
         { While Okay and Room and ( Count > 0 ) do }
          Test ECx, ECx
          JLE @Skip_Loop3
          @Repeat_Loop3:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          Mov ESi, Data
          Add ESi, Data_Pointer
          MovZX EBx, byte ptr [ ESi - 1 ]
          Mov ESi, Colors
          Mov Al, [ ESi + EBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSB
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
          MovZX EAx, LongStuff
          Add Image_Pointer, EAx
          Add EDi, EAx
          @Over17:
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          Jmp @Over19
         { else }
          @Do_Part5:
         { Inc( Image_Pointer, Stuff ) }
          MovZX EAx, Stuff
          Add Image_Pointer, EAx
          Add EDi, EAx
          @Over19:
          Jmp @Big_Loop
          @All_Done:
          PopAD
        End;
       { Set the return value }
        ANM_Decode_Frame := Okay;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Var
        Total,
        LongStuff,
        Image_Limit,
        Data_Pointer,
        Image_Pointer: Word;
        Stuff: Byte;
        Room,
        Okay: Boolean;
      Asm
        Push Ds
        ClD
       { Data_Pointer := 1 }
        Mov Data_Pointer, 1
       { Image_Pointer := 1 }
        Mov Image_Pointer, 1
       { With Image_Type( Image^ ) do Begin }
        LEs Di, Image
       { Image_Limit := X_Area * Y_Area }
        Mov Ax, [ Es:Di ].Image_Type.X_Area
        Mul [ Es:Di ].Image_Type.Y_Area
        Mov Image_Limit, Ax
       { Destination := Addr( Area ) }
        LEs Di, [ Es:Di ].Image_Type.Image_Area
       { End }
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { If Data[ Data_Pointer ] <> 0 }
        LDs Si, Data
        Add Si, Data_Pointer
        Dec Si
        Cmp byte ptr [ Ds:Si ], 0
        JE @Skip_Part1
       { then }
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
        Mov Ax, [ Ds:Si ]
        Mov LongStuff, Ax
       { Data_Pointer := Succ( Data_Pointer + LongStuff ) }
        Inc Ax
        Add Data_Pointer, Ax
        @Skip_Part1:
       { Okay := True }
        Mov Okay, True
       { Room := Image_Pointer <= Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JBE @Over0
        Mov Room, False
        @Over0:
        Add Di, Ax
        Dec Di
       { While Okay and Room and ( Data_Pointer < The_Length ) do }
        @Big_Loop:
        Cmp Room, False
        JE @All_Done
        Mov Ax, Data_Pointer
        Cmp Ax, word ptr The_Length
        JAE @All_Done
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Stuff := Data[ Data_Pointer ] }
        LDs Si, Data
        Add Si, Data_Pointer
        Dec Si
        Mov Al, [ Ds:Si ]
        Mov Stuff, Al
       { If ShortInt( Stuff ) > 0 }
        Cmp Al, 0
        JLE @Do_Part1
       { Okay := Data_Pointer < The_Length }
        Mov Ax, Data_Pointer
        Mov Okay, True
        Cmp Ax, word ptr The_Length
        JB @Over2
        Mov Okay, False
        Jmp @All_Done
        @Over2:
       { Room := Image_Pointer <= Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JBE @Over3
        Mov Room, False
        Jmp @Skip_Loop0
        @Over3:
       { Count := Stuff }
       { While Okay and Room and ( Count > 0 ) do }
        XOr Ch, Ch
        Mov Cl, Stuff
        Cmp Cx, 0
        JLE @Skip_Loop0
        @Repeat_Loop0:
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
        LDs Si, Data
        Add Si, Data_Pointer;
        Dec Si
        XOr Bh, Bh
        Mov Bl, byte ptr [ Ds:Si ]
        LDs Si, Colors
        Mov Al, [ Ds:Si + Bx ]
        StoSB
       { Inc( Image_Pointer ) }
        Inc Image_Pointer
       { Okay := Data_Pointer < The_Length }
        Mov Ax, Data_Pointer
        Mov Okay, True
        Cmp Ax, word ptr The_Length
        JB @Over4
        Mov Okay, False
        Jmp @All_Done
        @Over4:
       { Room := Image_Pointer <= Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JBE @Over5
        Mov Room, False
        Jmp @Skip_Loop0
        @Over5:
       { Dec( Count ) }
        Loop @Repeat_Loop0
        @Skip_Loop0:
        Jmp @Over19
       { else }
        @Do_Part1:
       { If Stuff = 0 }
        Test Al, Al
        JNZ @Do_Part2
       { Okay := ( Data_Pointer + 2 ) <= The_Length }
        Mov Ax, Data_Pointer
        Mov Okay, True
        Add Ax, 2
        Cmp Ax, word ptr The_Length
        JBE @Over6
        Mov Okay, False
        Jmp @All_Done
        @Over6:
       { If Okay then }
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Total := Data[ Data_Pointer ] }
        LDs Si, Data
        XOr Ah, Ah
        Add Si, Data_Pointer
        Dec Si
        LodSB
        Mov Total, Ax
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Pixel := Colors[ Data[ Data_Pointer ] ] }
        XOr Bh, Bh
        Mov Bl, [ Ds:Si ]
        LDs Si, Colors
        Mov Al, [ Ds:Si + Bx ]
       { Room := Image_Pointer <= Image_Limit }
        Mov Bx, Image_Pointer
        Mov Room, True
        Cmp Bx, Image_Limit
        JBE @Over7
        Mov Room, False
        Jmp @Skip_Loop1
        @Over7:
       { Count := Total }
        Mov Cx, Total
       { While Room and ( Count > 0 ) do }
        Cmp Cx, 0
        JLE @Skip_Loop1
        @Repeat_Loop1:
       { Destination^[ Image_Pointer ] := Pixel }
        StoSB
       { Inc( Image_Pointer ) }
        Inc Image_Pointer
       { Room := Image_Pointer <= Image_Limit }
        Mov Bx, Image_Pointer
        Mov Room, True
        Cmp Bx, Image_Limit
        JBE @Over8
        Mov Room, False
        Jmp @Skip_Loop1
        @Over8:
       { Dec( Count ) }
        Loop @Repeat_Loop1
        @Skip_Loop1:
        Jmp @Over19
       { else }
        @Do_Part2:
       { Stuff := Stuff and $7F }
        And Al, $7F
       { If Stuff = 0 then }
        Cmp Al, 0
        JNE @Do_Part5
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
        LDs Si, Data
        Add Si, Data_Pointer
        Dec Si
        LodSW
        Mov LongStuff, Ax
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Okay := Data_Pointer <= The_Length }
        Mov Bx, Data_Pointer
        Mov Okay, True
        Cmp Bx, word ptr The_Length
        JBE @Over9
        Mov Okay, False
        Jmp @All_Done
        @Over9:
       { If Integer( LongStuff ) <= 0 then }
        Cmp Ax, 0
        JG @Start_Part4
       { If LongStuff = 0 then }
        JNE @Start_Part3
       { Room := False }
        Mov Room, 0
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
        XOr Bh, Bh
        Mov Bl, [ Ds:Si ]
        LDs Si, Colors
        Mov Al, [ Ds:Si + Bx ]
       { Okay := Data_Pointer <= The_Length }
        Mov Bx, Data_Pointer
        Mov Okay, True
        Cmp Bx, word ptr The_Length
        JBE @Over10
        Mov Okay, False
        Jmp @All_Done
        @Over10:
       { If Okay then }
       { Room := Image_Pointer < Image_Limit }
        Mov Bx, Image_Pointer
        Mov Room, True
        Cmp Bx, Image_Limit
        JB @Over11
        Mov Room, False
        Jmp @Skip_Loop2
        @Over11:
       { Count := LongStuff }
        Mov Cx, LongStuff
       { While Room and ( Count > 0 ) do }
        Cmp Cx, 0
        JLE @Skip_Loop2
        @Repeat_Loop2:
       { Destination^[ Image_Pointer ] := Pixel }
        StoSB
       { Inc( Image_Pointer ) }
        Inc Image_Pointer
       { Room := Image_Pointer < Image_Limit }
        Mov Bx, Image_Pointer
        Mov Room, True
        Cmp Bx, Image_Limit
        JB @Over12
        Mov Room, False
        Jmp @Skip_Loop2
        @Over12:
       { Dec( Count ) }
        Loop @Repeat_Loop2
        @Skip_Loop2:
        Jmp @Skip_Loop3
        @Do_Part4:
       { Room := Image_Pointer < Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JB @Over13
        Mov Room, False
        Jmp @Skip_Loop3
        @Over13:
       { Okay := Data_Pointer <= The_Length }
        Mov Ax, Data_Pointer
        Mov Okay, True
        Cmp Ax, word ptr The_Length
        JBE @Over14
        Mov Okay, False
        Jmp @All_Done
        @Over14:
       { Count := LongStuff }
        Mov Cx, LongStuff
       { While Okay and Room and ( Count > 0 ) do }
        Cmp Cx, 0
        JLE @Skip_Loop3
        @Repeat_Loop3:
       { Inc( Data_Pointer ) }
        Inc Data_Pointer
       { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
        LDs Si, Data
        Add Si, Data_Pointer
        Dec Si
        XOr Bh, Bh
        Mov Bl, [ Ds:Si ]
        LDs Si, Colors
        Mov Al, [ Ds:Si + Bx ]
        StoSB
       { Inc( Image_Pointer ) }
        Inc Image_Pointer
       { Okay := Data_Pointer <= The_Length }
        Mov Ax, Data_Pointer
        Mov Okay, True
        Cmp Ax, word ptr The_Length
        JBE @Over15
        Mov Okay, False
        Jmp @All_Done
        @Over15:
       { Room := Image_Pointer <= Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JBE @Over16
        Mov Room, False
        Jmp @Skip_Loop3
        @Over16:
       { Dec( Count ) }
        Loop @Repeat_Loop3
        @Skip_Loop3:
        Jmp @Over17
       { else }
        @Start_Part4:
       { Inc( Image_Pointer, LongStuff ) }
        Mov Ax, LongStuff
        Add Image_Pointer, Ax
        Add Di, Ax
        @Over17:
       { Room := Image_Pointer <= Image_Limit }
        Mov Ax, Image_Pointer
        Mov Room, True
        Cmp Ax, Image_Limit
        JBE @Over18
        Mov Room, False
        @Over18:
        Jmp @Over19
       { else }
        @Do_Part5:
       { Inc( Image_Pointer, Stuff ) }
        XOr Ah, Ah
        Add Image_Pointer, Ax
        Add Di, Ax
        @Over19:
        Jmp @Big_Loop
        @All_Done:
       { ANM_Decode_Frame := Okay }
        XOr Ah, Ah
        Mov Al, Okay
        Pop Ds
      End;
     {$Else}
      Var
        Destination: BImage_Type_Pointer;
        Count,
        Image_Limit,
        Data_Pointer,
        Image_Pointer: LongInt;
        Total,
        LongStuff: Word;
        Pixel,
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
         { Data_Pointer := 1 }
          Mov EAx, 1
         { With Image_Type( Image^ ) do Begin }
          Mov RSi, Image
          Mov Data_Pointer, EAx
         { Image_Pointer := 1 }
          Mov Image_Pointer, EAx
         { Image_Limit := X_Area * Y_Area }
          MovZX RAx, [ RSi ].Image_Type.X_Area
          MovZX RBx, [ RSi ].Image_Type.Y_Area
          Mul EBx
         { Destination := Addr( Area ) }
          Mov RDi, [ RSi ].Image_Type.Image_Area
          Mov Image_Limit, EAx
         { End }
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { If Data[ Data_Pointer ] <> 0 then }
          MovSXD RSi, Data_Pointer
          Add RSi, Data
          Cmp byte ptr [ RSi - 1 ], 0
          JE @Skip_Part1
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovZX EAx, word ptr [ RSi - 1 ]
          Mov LongStuff, Ax
         { Data_Pointer := Succ( Data_Pointer + LongStuff ) }
          Inc EAx
          Add Data_Pointer, EAx
          @Skip_Part1:
         { Okay := True }
          Mov Okay, True
         { Room := Image_Pointer <= Image_Limit }
          MovSXD RAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          LEA RDi, [ RDi + RAx - 1 ]
         { While Okay and Room and ( Data_Pointer < The_Length ) do }
          Mov R8, Colors
          @Big_Loop:
          Cmp Room, False
          JE @All_Done
          MovSXD RAx, Data_Pointer
          Cmp EAx, The_Length
          JAE @All_Done
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Stuff := Data[ Data_Pointer ] }
          Mov RSi, Data
          Mov Al, [ RSi + RAx ]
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
          MovZX RCx, Stuff
          Test RCx, RCx
          JLE @Skip_Loop0
          @Repeat_Loop0:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          MovSXD RSi, Data_Pointer
          Add RSi, Data
          MovZX RBx, byte ptr [ RSi - 1 ]
          Mov Al, [ R8 + RBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSB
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
          Cmp Stuff, 0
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
          MovSXD RSi, Data_Pointer;
          XOr RAx, RAx
          Add RSi, Data
          Dec RSi
          LodSB
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
          Mov Total, Ax
         { Pixel := Colors[ Data[ Data_Pointer ] ] }
          MovZX RBx, byte ptr [ RSi ]
          Mov Al, [ R8 + RBx ]
         { Room := Image_Pointer <= Image_Limit }
          Mov EBx, Image_Pointer
          Cmp EBx, Image_Limit
          SetBE Room
          JNBE @Skip_Loop1
         { Count := Total }
          MovZX RCx, Total
         { While Room and ( Count > 0 ) do }
          Test RCx, RCx
          JLE @Skip_Loop1
          @Repeat_Loop1:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSB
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
          And Stuff, $7F
         { If Stuff = 0 then }
          Cmp Stuff, 0
          JNE @Do_Part5
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { LongStuff := Get_Word( Data[ Data_Pointer ] ) }
          MovSXD RSi, Data_Pointer
          Add RSi, Data
          Dec RSi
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
          Mov Al, [ R8 + RBx ]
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
          MovZX RCx, LongStuff
         { While Room and ( Count > 0 ) do }
          Test RCx, RCx
          JLE @Skip_Loop2
          @Repeat_Loop2:
         { Destination^[ Image_Pointer ] := Pixel }
          StoSB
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
          MovZX RCx, LongStuff
         { While Okay and Room and ( Count > 0 ) do }
          Test RCx, RCx
          JLE @Skip_Loop3
          @Repeat_Loop3:
         { Inc( Data_Pointer ) }
          Inc Data_Pointer
         { Destination^[ Image_Pointer ] := Colors[ Data[ Data_Pointer ] ] }
          MovSXD RSi, Data_Pointer
          Add RSi, Data
          MovZX RBx, byte ptr [ RSi - 1 ]
          Mov Al, [ R8 + RBx ]
         { Inc( Image_Pointer ) }
          Inc Image_Pointer
          StoSB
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
          MovZX RAx, LongStuff
          Add Image_Pointer, EAx
          Add RDi, RAx
          @Over17:
         { Room := Image_Pointer <= Image_Limit }
          Mov EAx, Image_Pointer
          Cmp EAx, Image_Limit
          SetBE Room
          Jmp @Over19
         { else }
          @Do_Part5:
         { Inc( Image_Pointer, Stuff ) }
          MovZX RAx, Stuff
          Add Image_Pointer, EAx
          Add RDi, RAx
          @Over19:
          Jmp @Big_Loop
          @All_Done:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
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
       {$EndIf} {AMD64}
       { Set the return value }
        ANM_Decode_Frame := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'ANM_Decode_Frame finished, result is', Okay );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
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
                                       Current_Frame: Word; Var Picture: Picture_Type; Var Frames: Integer ): Integer_Type;
      Const
        Title = 'My_Decoder.Get_ANM_Frame';
      Var
        My_Result: Integer_Type;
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
       { Find the  image page }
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
       { Lock the image }
        My_Result := Image_Type( Image^ ).Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type( Image^ ).Reserve_Fast error', My_Result );
             {$EndIf}
              Get_ANM_Frame := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdAnm8.' + Title + ': Image_Type( Image^ ).Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Decode the frame }
        If not ANM_Decode_Frame( Buffer, Image, The_Length, Picture.Global_Array )
          then
            My_Result := Decode_Error;
       { Set the return code }
        Get_ANM_Frame := My_Result;
       { Release the image }
        My_Result := Image_Type( Image^ ).Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Image_Type( Image^ ).Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PcRdAnm8.' + Title + ': Image_Type( Image^ ).Release_Fast error', My_Result );
             {$EndIf}
              Get_ANM_Frame := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My Decoder - Read ANM color map.

    This function read the color palate from the
    ANM infile and converts the information to the
    cooresponding colors in the color array.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function My_Decoder.Read_ANM_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type ): Integer_Type;
      Const
        Title = 'My_Decoder.Read_ANM_Color_Map';
      Var
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Color_Data: Packed array[ 0 .. 255 ] of Color_Data_Type;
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
       { Remap the palette }
        For Indexer := 0 to 255 do
          With Color_Data[ Indexer ] do
            Begin
              Color_Map[ Indexer ].Red := Red;
              Color_Map[ Indexer ].Blue := Blue;
              Color_Map[ Indexer ].Green := Green;
            End;
        Map_Colors( 256, Color_Map, Color_Array, True );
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

    Function Internal_Read_ANM_Image( Var Infile: File; Var Image: Pointer; Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Read_ANM_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Decoder: My_Decoder;
        My_Result: Integer_Type;
        Semaphore_Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Semaphore_Okay := False;
        Picture_Pointer := Nil;
        If Image <> Nil
          then
            My_Result := Invalid_Pointer
          else
            My_Result := Threads.Check_Thread( Thread );
        If My_Result = 0
          then
            Begin
             { Lock the image }
              Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
              Semaphore_Okay := Picture_Pointer <> Nil;
              If not Semaphore_Okay
                then
                  My_Result := Internal_Error;
            End;
       { Start the decoder }
        Decoder.Start;
       { Read header }
        If My_Result = 0
          then
            My_Result := Decoder.Read_And_Verify_Header( Infile );
       { Retrieve information from the header }
        If My_Result = 0
          then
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
        If My_Result = 0
          then
            My_Result := Decoder.Read_ANM_Color_Map( Infile, Picture_Pointer^.Global_Array );
        If My_Result = 0
          then
            My_Result := File_Position( Infile, Picture_Pointer^.Restart_Offset );
        If My_Result = 0
          then
            With Picture_Pointer^ do
              Begin
               { Allocate the large page }
                If The_Large_Page <> Nil
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': The_Large_Page is already allocated' );
                     {$EndIf}
                      Internal_Read_ANM_Image := Out_Of_Range;
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PcRdAnm8.' + Title + ': The_Large_Page is already allocated', Out_Of_Range );
                     {$EndIf}
                      Exit;
                    End;
               { Calculate needed page size }
                The_Large_Page_Size := ( Decoder.Header.Width * Decoder.Header.Height );
                If BlockAvail > The_Large_Page_Size
                  then
                    GetMem_Lock( The_Large_Page, The_Large_Page_Size )
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Memory check error' );
                     {$EndIf}
                    End;
                If The_Large_Page = Nil
                  then
                    My_Result := Out_Of_Memory;
                If My_Result = 0
                  then
                    Begin
                     { Allocate the image buffer }
                      Image := Allocate_Biggest_Possible_Buffer( Last_Width, Last_Height );
                      If Image = Nil
                        then
                          My_Result := Out_Of_Memory;
                    End;
               { Set up Image for decoder }
                Decoder.Image := Image;
                If My_Result = 0
                  then
                    Begin
                     { Read in the image }
                      Current_Frame := 0;
                      Image_Fill( Image, Clear );
                      My_Result := Decoder.Get_ANM_Frame( Infile, Total_Page_Number, The_Large_Page^,
                                                          Current_Frame, Picture_Pointer^, Frames );
                    End;
                If My_Result = 0
                  then
                    Image_Encoding_Style := ANM;
                Inc( Current_Frame );
                Dec( Frames )
              End;
       { Set the return code }
        Internal_Read_ANM_Image := My_Result;
        If Semaphore_Okay
          then
            Begin
             { Release the image }
              My_Result := Picture_Pointer^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Picture_Pointer.Release_Fast error', My_Result );
                   {$EndIf}
                    Internal_Read_ANM_Image := My_Result;
                  End;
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

    Function Internal_Update_ANM_Image( Var Infile: File; Var Image: Pointer;
                                        Var Frames: Integer; Thread: Word ): Integer_Type;
      Const
        Title = 'Internal_Update_ANM_Image';
      Var
        Picture_Pointer: Picture_Pointer_Type;
        Decoder: My_Decoder;
        My_Result: Integer_Type;
        Semaphore_Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Picture_Pointer := Nil;
        Semaphore_Okay := False;
       { Check for valid image }
        If Valid_Image( Image )
          then
            My_Result := Threads.Check_Thread( Thread )
          else
            My_Result := Invalid_Pointer;
        If My_Result = 0
          then
            Begin
             { Lock the image }
              Picture_Pointer := Threads.Get_Picture_Pointer_And_Reserve( Thread );
              Semaphore_Okay := Picture_Pointer <> Nil;
              If not Semaphore_Okay
                then
                  My_Result := Internal_Error;
            End;
       { Start the decoder }
        Decoder.Start;
       { Set up image for decoder }
        Decoder.Image := Image;
       { Move to proper place in the file }
        If My_Result = 0
          then
            My_Result := File_Seek( Infile, Picture_Pointer^.Restart_Offset );
        If My_Result = 0
          then
            With Picture_Pointer^ do
              Begin
                If The_Large_Page = Nil
                  then
                    Begin
                     { Attempt memory allocation }
                      The_Large_Page_Size := ( Picture_Pointer^.Last_Width * Picture_Pointer^.Last_Height );
                      If BlockAvail > The_Large_Page_Size
                        then
                          GetMem_Lock( The_Large_Page, The_Large_Page_Size )
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Memory check error' );
                           {$EndIf}
                          End;
                    End;
                If The_Large_Page = Nil
                  then
                    My_Result := Out_Of_Memory
                  else
                    Begin
                     { Read in the image frame }
                      My_Result := Decoder.Get_ANM_Frame( Infile, Total_Page_Number, The_Large_Page^,
                                                          Current_Frame, Picture_Pointer^, Frames );
                      Inc( Current_Frame );
                    End;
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
                    Internal_Update_ANM_Image := My_Result;
                  End;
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
    TSetup( Trace_File, 'PcRdAnm8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PcRdAnm8 initialized' );
   {$EndIf}
  End.


