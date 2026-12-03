(*****************************************************************************

  Picture Read Core 8
    Unit version 1.45

  This unit contains various supporting procedure for reading in and decoding
    images.

  Features:
    - Complete code must be able to recover from almost every error
      circumstance.
    - Code will return what ever portion of the image it could read, even if
      it failed.
    - Support for multiple image files.
    - Support for multiple tasks and concurrent reading.

  Limitations:
    - Some of the units use a lot of heap space depending on the size of the
      image.

  Versions
    1.00 - original version derived from PicRead.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit and new Semaphore routines.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Modified code for updated GIF unit.
    1.32 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.40 - Updated unit with new code for faster pixel putting.
    1.41 - Updated code to circumvent Delphi deficiency.
    1.42 - Updated code for tracing.
    1.43 - Minor changed to reduce code size.
    1.44 - Added Arm 32-bit assembler code.
    1.45 - Added Arm 64-bit assembler code.

  Authors:
    Paul Renaud - 2015-2024, 2001-2003, 1996-1999.

  Dedication:
    To my nephew Justen.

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
  with this program; if not, write to the Free Software Foundation, Inc., 59
  Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit PicRdCr8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlaying }
   {$EndIf}

    Uses
      ImgCore8,
      MiscBase,
      PicRdCrC,
      Semaphor;

    Type
     { Holds the color remapping data for images }
      Color_Array_Type = packed Array[ 0 .. 255 ] of Byte;

     { Defines the standard object type for decoding an image }
      Picture_Type = Object( Picture_Core_Type )
                      { Holds the global color map for GIF & FLI files }
                       Global_Array: Color_Array_Type;
                      { Defines if there is a transparent color in the GIF89a file. }
                       Constructor Start( Var My_Result: Integer_Type );
                      {$IfDef FreePascal}
                       Destructor Finish;
                      {$Else}
                       Destructor Finish( Var My_Result: Integer_Type );
                      {$EndIf}
                     End;

     { This defines the pointer to the picture information }
      Picture_Pointer_Type = ^Picture_Type;

     { This defines the range of the threads }
      Thread_Ranges = 0 .. Maximum_Threads;

     { This structure defines the complete thread information system }
      Thread_Structure_Type = Object( Semaphore_Object_Type )
                                Constructor Start( Var My_Result: Integer_Type );
                                Function Change_Thread_Encoding( Thread: Word;
                                                                 New_Encoding_Style: Encoding_Type ): Integer_Type;
                                Function Check_Thread( Thread: Word ): Integer_Type;
                                Function Get_Picture_Pointer( Thread: Word ): Picture_Pointer_Type;
                                Function Get_Picture_Pointer_And_Reserve( Thread: Word ): Picture_Pointer_Type;
                                Function Release_Thread_Resources( Thread: Word ): Integer_Type;
                                Function SetUp_Thread( Var Thread: Word ): Integer_Type;
                               Private
                                Pictures: Array[ Thread_Ranges ] of Picture_Pointer_Type;
                              End;

     { Defines another array of bytes in memory starting at zero }
      Long_Color_Array_Type = packed Array[ 0 .. Pred( Memory_Block_Limit ) ] of Byte;

    Var
     { This structure holds the tread information }
      Threads: Thread_Structure_Type;

(***************************************

  Procedure:  Map colors.

    This procedure maps the colors to
    the cooresponding colors in the
    color array

***************************************)

    Procedure Map_Colors( Amount: Word; Var Color_Map: Color_Map_Type; Var Color_Array: Color_Array_Type; Normal: Boolean );

(***************************************

  Function:  Read color map.

    This procedure read the color
    palette from the GIF infile and
    converts the information to the
    cooresponding colors in the color
    array.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Read_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type;
                             Amount: Word; Normal: Boolean ): Integer_Type;

(*************************************************

  Function:  Allocate biggest possible buffer.

    This function attempts to allocate the biggest
    possible buffer available.  It returns the
    buffer pointer if it succeeds, otherwise it
    returns nil.

*************************************************)

    Function Allocate_Biggest_Possible_Buffer( Width, Height: Word ): Pointer;

(***************************************

  Procedure:  Map to color.

    This procedure maps the given source
    value to the proper colors of the
    system.

***************************************)

    Procedure Map_To_Color( Var Source; Amount: Word_Type; Var Color_Array: Color_Array_Type );

(***************************************

  Procedure:  Add line to Image.

    This procedure adds the given data
    to the Image at the given row.

***************************************)

    Procedure Add_Line_To_Image( Var Data; Image: Pointer; Row: Word );

(***************************************

  Procedure:  Get line from Image.

    This procedure reads the given data
    from the Image at the given row.

***************************************)

    Procedure Get_Line_From_Image( Var Data; Image: Pointer; Row: Word );

(***************************************

  Procedure:  Internal Put Pixel.

    This procedure puts the pixel in the
    image at the given location, only
    faster than the normal method
    because it doesn't lock the image.
    Also there is no blending so the
    color is directly applied.

***************************************)

    Procedure Internal_Put_Pixel( Image: Pointer; X, Y: LongInt; Color: Byte );

{----------------------------------------------------------------------------}

  Implementation

   { Generates faster but riskier alternative code at the expense of error recovery }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternate code that uses words instead of bytes }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional file output for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
      MemLock,
     {$IfDef Trace}
      Trace,
      StrngUtl,
     {$EndIf}
      Images8,
      ImgBase8,
      ImgSprt8;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Var
     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map colors.

    As previously defined.

***************************************)

    Procedure Map_Colors( Amount: Word; Var Color_Map: Color_Map_Type; Var Color_Array: Color_Array_Type; Normal: Boolean );
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Colors starting' );
       {$EndIf}
        If Normal
          then
            For Indexer := 0 to Pred( Amount ) do
              With Color_Map[ Indexer ] do
                Color_Array[ Indexer ] := Map_Color( Red, Blue, Green )
          else
            For Indexer := 0 to Pred( Amount ) do
              With Color_Map[ Indexer ] do
                Color_Array[ Indexer ] := Map_Color( Red * 4, Blue * 4, Green * 4 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Colors finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read color map.

    As previously defined.

***************************************)

    Function Read_Color_Map( Var Infile: File; Var Color_Array: Color_Array_Type;
                             Amount: Word; Normal: Boolean ): Integer_Type;
      Var
        My_Result: Integer_Type;
        Number_To_Read: Word_Type;
        Color_Map: Color_Map_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Read_Color_Map starting' );
       {$EndIf}
        Number_To_Read := Amount * SizeOf( Color_Element );
        If Number_To_Read > SizeOf( Color_Map )
          then
            Number_To_Read := SizeOf( Color_Map );
       { Read in the color map }
        My_Result := File_Read( Infile, Color_Map, Number_To_Read );
        If My_Result = 0
          then
            Map_Colors( Amount, Color_Map, Color_Array, Normal );
       { Set the return code }
        Read_Color_Map := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Read_Color_Map finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Allocate biggest possible buffer.

    As previously defined.

*************************************************)

    Function Allocate_Biggest_Possible_Buffer( Width, Height: Word ): Pointer;
      Const
        Title = 'Allocate_Biggest_Possible_Buffer';
      Var
        Image: Pointer;
        Temporary_Height: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the height to normal height }
        Temporary_Height := Height;
       { Repeat }
        Repeat
         { Attempt ot allocate the image }
          Image := Image_Create( Width, Temporary_Height );
         { Decrement the temporary height }
          Dec( Temporary_Height );
        Until ( Image <> Nil ) or ( Temporary_Height < 2 );
       { Set the return value }
        Allocate_Biggest_Possible_Buffer := Image;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Map to color.

    As previously defined.

***************************************)

    Procedure Map_To_Color( Var Source; Amount: Word_Type; Var Color_Array: Color_Array_Type );
     {$IfNDef Optimize}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_To_Color starting' );
       {$EndIf}
        For Indexer := 1 to Amount do
          Source_Map[ Indexer ] := Color_Array[ Source_Map[ Indexer ] ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_To_Color finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov EDi, Source
        Mov ECx, Amount
        Mov ESi, Color_Array
        JECxZ !Exit
       {$IfNDef Faster}
        !LoopMTC:
        MovZX EBx, byte ptr [ EDi ]
        Mov Al, [ ESi + EBx ]
        StoSB
        Loop !LoopMTC
       {$Else}
        ShR ECx, 1
        JNC !Check_Words
        MovZX EBx, byte ptr [ EDi ]
        Mov Al, [ ESi + EBx ]
        StoSB
        !Check_Words:
        JECxZ !Exit
        ShR ECx, 1
        JNC !Start_Main
        Mov Ax, [ EDi ]
        MovZX EBx, Al
        Mov Al, [ ESi + EBx ]
        MovZX EBx, Ah
        Mov Ah, [ ESi + EBx ]
        StoSW
        !Start_Main:
        JECxZ !Exit
        !LoopMTC:
        Mov EAx, [ EDi ]
        RoL EAx, 16
        MovZX EBx, Al
        Mov Al, [ ESi + EBx ]
        MovZX EBx, Ah
        Mov Ah, [ ESi + EBx ]
        RoR EAx, 16
        MovZX EBx, Al
        Mov Al, [ ESi + EBx ]
        MovZX EBx, Ah
        Mov Ah, [ ESi + EBx ]
        StoSD
        Loop !LoopMTC
       {$EndIf} {Faster}
        !Exit:
      End;
     {$Else}
      Begin
        Asm
          PushAD
          ClD
          Mov ECx, Amount
          Mov EDi, Source
          Mov ESi, Color_Array
          JECxZ @Exit
         {$IfNDef Faster}
          @LoopMTC:
          MovZX EBx, byte ptr [ EDi ]
          Mov Al, [ ESi + EBx ]
          StoSB
          Loop @LoopMTC
         {$Else}
          ShR ECx, 1
          JNC @Check_Words
          MovZX EBx, byte ptr [ EDi ]
          Mov Al, [ ESi + EBx ]
          StoSB
          @Check_Words:
          JECxZ @Exit
          ShR ECx, 1
          JNC @Start_Main
          Mov Ax, [ EDi ]
          MovZX EBx, Al
          Mov Al, [ ESi + EBx ]
          MovZX EBx, Ah
          Mov Ah, [ ESi + EBx ]
          StoSW
          @Start_Main:
          JECxZ @Exit
          @LoopMTC:
          Mov EAx, [ EDi ]
          RoL EAx, 16
          MovZX EBx, Al
          Mov Al, [ ESi + EBx ]
          MovZX EBx, Ah
          Mov Ah, [ ESi + EBx ]
          RoR EAx, 16
          MovZX EBx, Al
          Mov Al, [ ESi + EBx ]
          MovZX EBx, Ah
          Mov Ah, [ ESi + EBx ]
          StoSD
          Loop @LoopMTC
         {$EndIf} {Faster}
          @Exit:
          PopAD
        End;
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        XOr Bx, Bx
        Push Ds
        LEs Di, Source
        Mov Cx, Amount
        LDs Si, Color_Array
        JCxZ @Exit
       {$IfNDef Faster}
        @LoopMTC:
        Mov Bl, [ Es:Di ]
        Mov Al, [ Ds:Si + Bx ]
        StoSB
        Loop @LoopMTC
       {$Else}
        ShR Cx, 1
        JNC @Start_Main
        Mov Bl, [ Es:Di ]
        Mov Al, [ Ds:Si + Bx ]
        StoSB
        @Start_Main:
        JCxZ @Exit
        @LoopMTC:
        Mov Ax, [ Es:Di ]
        Mov Bl, Al
        Mov Al, [ Ds:Si + Bx ]
        Mov Bl, Ah
        Mov Ah, [ Ds:Si + Bx ]
        StoSW
        Loop @LoopMTC
       {$EndIf} {Faster}
        @Exit:
        Pop Ds
      End;
     {$Else}
      Var
        Source_Map: Memory_Byte_Type absolute Source;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_To_Color starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          MovSXD RCx, Amount
          Mov RDi, Source
          Mov RSi, Color_Array
          JRCxZ @Exit
          ClD
          @LoopMTC:
          MovZX RBx, byte ptr [ RDi ]
          Mov Al, [ RSi + RBx ]
          StoSB
          Loop @LoopMTC
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          Cmp R0, #0
          BLE .LExit
          LdR R1, Source
          LdR R2, Color_Array
          .Loop:
          LdRB R3, [ R1 ]
          LdRB R3, [ R2, R3 ]
          StRB R3, [ R1 ], #1
          SubS R0, R0, #1
          BGt .Loop
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Amount
          LdR X1, Source
          LdR X2, Color_Array
          Cmp W0, WZR
          B.LE .LExit
          .Loop:
          LdRB W3, [ X1 ]
          LdRB W3, [ X2, X3 ]
          StRB W3, [ X1 ], #1
          SubS W0, W0, #1
          B.Gt .Loop
          .LExit:
        End [ 'W0', 'X1', 'X2', 'X3' ];
       {$Else}
        For Indexer := 1 to Amount do
          Source_Map[ Indexer ] := Color_Array[ Source_Map[ Indexer ] ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_To_Color finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add line to Image.

    As previously defined.

***************************************)

    Procedure Add_Line_To_Image( Var Data; Image: Pointer; Row: Word );
      Const
        Title = 'Add_Line_To_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image_Type( Image^ ) do
          If Row <= Y_Area
            then
              Move( Data, Image_Area^[ Get_Offset( 1, Row ) ], X_Area );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get line from Image.

    As previously defined.

***************************************)

    Procedure Get_Line_From_Image( Var Data; Image: Pointer; Row: Word );
      Const
        Title = 'Get_Line_From_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Image_Type( Image^ ) do
          If Row <= Y_Area
            then
              Move( Image_Area^[ Get_Offset( 1, Row ) ], Data, X_Area )
            else
              FillChar( Data, X_Area, Clear );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Picture type - Start.

    This method starts the picture type
    element, it returns zero if
    successful, otherwise an error code.

***************************************)

    Constructor Picture_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Picture_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the structure code }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
            End;
       { Initialize internal varaibles }
        Last_Width := 0;
        Last_Height := 0;
        Total_Colors := 0;
        Current_Frame := 0;
        FillChar( Global_Array, SizeOf( Color_Array_Type ), #0 );
        Bits_Per_Pixel := 0;
        Disposal_Method := 0;
        Background_Color := 0;
        Transparent_Color := 0;
        Restart_Total := 0;
        Current_Offset := 0;
        Restart_Offset := 0;
        Total_Page_Number := 0;
        The_Large_Page_Size := 0;
        Image_Encoding_Style := Unknown;
        Transparent := True;
        Image_Speed := 0;
        Last_Image := Nil;
        The_Large_Page := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Picture type - Finish.

    This method finishes the picture
    type element.

***************************************)

    Destructor Picture_Type.Finish;
      Const
        Title = 'Picture_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Release Core - This is necessary for the Linux program to end properly }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Dispose of the core element }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
             { Dispose of the internal elements }
              If Last_Image <> Nil
                then
                  Image_Dispose( Last_Image );
              Last_Image := Nil;
              If The_Large_Page <> Nil
                then
                  FreeMem_Lock( The_Large_Page, The_Large_Page_Size );
              The_Large_Page := Nil;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Semaphore_Object_Type.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Thread structure type - Start.

    This constructor sets up the thread array.

*************************************************)

    Constructor Thread_Structure_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Thread_Structure_Type.Start';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the structure core }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the internal elements }
        For Indexer := 0 to Maximum_Threads do
          Pictures[ Indexer ] := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Thread structure type - Check thread.

    This function returns zero if the thread is
    valid, otherwise it returns an error code.

*************************************************)

    Function Thread_Structure_Type.Check_Thread( Thread: Word ): Integer_Type;
      Const
        Title = 'Thread_Structure_Type.Check_Thread';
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
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Check_Thread := My_Result;
              Exit;
            End;
       { Check the thread }
        If Thread in [ 0 .. Maximum_Threads ]
          then
            If Pictures[ Thread ] <> Nil
              then
                My_Result := 0
              else
                My_Result := Invalid_Pointer
          else
            My_Result := Out_Of_Range;
       { Set the return code }
        Check_Thread := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Check_Thread := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Thread structure type - Set up thread.

    This function sets up the picture system and
    returns a thread handle for the picture
    reading system.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Thread_Structure_Type.SetUp_Thread( Var Thread: Word ): Integer_Type;
      Const
        Title = 'Thread_Structure_Type.SetUp_Thread';
      Var
        New_Buffer: Picture_Pointer_Type;
        My_Result: Integer_Type;
        Look: Word;
        Not_Done: Boolean;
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
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              SetUp_Thread := My_Result;
              Exit;
            End;
       { Initialize the variables }
        Look := 0;
        My_Result := Out_Of_Range;
        Not_Done := True;
       { Loop through the structure until we find an unused thread }
        While Not_Done and ( Look <= Maximum_Threads ) do
          Begin
            Thread := Look;
            If Pictures[ Thread ] = Nil
              then
                Begin
                 { We found an empty one! }
                  Not_Done := False;
                 { Attempt to allocate memory }
                  If SizeOf( Picture_Type ) > BlockAvail
                    then
                      New_Buffer := Nil
                    else
                      Begin
                        Memory_Lock;
                        New( New_Buffer );
                        Memory_Unlock;
                      End;
                 { Check for memory allocation }
                  If New_Buffer = Nil
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' exiting, Allocation failure' );
                       {$EndIf}
                        SetUp_Thread := Out_Of_Memory;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Initialize the new structure }
                  New_Buffer^.Start( My_Result );
                  Pictures[ Thread ] := New_Buffer;
                End;
            Inc( Look );
          End;
       { Set the return code }
        SetUp_Thread := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              SetUp_Thread := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread structure type - Release thread resources.

    This function releases the resources for a particular
    thread.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Thread_Structure_Type.Release_Thread_Resources( Thread: Word ): Integer_Type;
      Const
        Title = 'Thread_Structure_Type.Release_Thread_Resources';
      Var
        Hold: Picture_Pointer_Type;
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
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Release_Thread_Resources := My_Result;
              Exit;
            End;
       { Verify the thread is used }
        If ( Thread in [ 0 .. Maximum_Threads ] ) and ( Pictures[ Thread ] <> Nil )
          then
            Begin
             { Lock the thread's structure }
              My_Result := Pictures[ Thread ]^.Reserve_Fast;
              If My_Result = 0
                then
                  Begin
                   { First remove the thread from the system }
                    Hold := Pictures[ Thread ];
                    Pictures[ Thread ] := Nil;
                   { Then dispose of it }
                   {$IfDef FreePascal}
                    Hold^.Finish;
                    My_Result := Hold^.Get_Error_Code;
                   {$Else}
                    Hold^.Finish( My_Result );
                   {$EndIf}
                    Memory_Lock;
                    Dispose( Hold );
                    Memory_Unlock;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Pictures[ ' + ToStr( Thread ) + ' ]^.Reserve error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PicRdCr8.' + Title + ': Pictures[ .. ].Reserve error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Release_Thread_Resources := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Release_Thread_Resources := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread structure type - Get picture pointer.

    This function attempts to return the picture pointer for
    the specified thread.  It returns Nil if it fails.

***********************************************************)

    Function Thread_Structure_Type.Get_Picture_Pointer( Thread: Word ): Picture_Pointer_Type;
      Const
        Title = 'Thread_Structure_Type.Get_Picture_Pointer';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Get_Picture_Pointer := Nil;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the pointer if valid thread }
        If Thread in [ 0 .. Maximum_Threads ]
          then
            Get_Picture_Pointer := Pictures[ Thread ];
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread structure type - Get picture pointer and reserve.

    This function attempts to return the picture pointer for
    the specified thread and reserves it as well.  It
    returns Nil if it fails.

***********************************************************)

    Function Thread_Structure_Type.Get_Picture_Pointer_And_Reserve( Thread: Word ): Picture_Pointer_Type;
      Const
        Title = 'Thread_Structure_Type.Get_Picture_Pointer_And_Reserve';
      Var
        The_Picture_Pointer: Picture_Pointer_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Get_Picture_Pointer_And_Reserve := Nil;
       { Initialize pointer }
        The_Picture_Pointer := Nil;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the picture pointer }
        If Thread in [ 0 .. Maximum_Threads ]
          then
            The_Picture_Pointer := Pictures[ Thread ];
       { If pointer is okay... }
        If The_Picture_Pointer <> Nil
          then
            Begin
             { Lock the pointer structure }
              My_Result := The_Picture_Pointer^.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': The_Picture_Pointer^.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PicRdCr8.' + Title + ': The_Picture_Pointer.Reserve_Fast error', My_Result );
                   {$EndIf}
                  End;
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
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Get_Picture_Pointer_And_Reserve := The_Picture_Pointer;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread structure type - Change thread encoding.

    This function attempts to change the thread encoding
    style internally to minimize time.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Thread_Structure_Type.Change_Thread_Encoding( Thread: Word; New_Encoding_Style: Encoding_Type ): Integer_Type;
      Const
        Title = 'Thread_Structure_Type.Change_Thread_Encoding';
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
              Error_Dialog( 'PicRdCr8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Change_Thread_Encoding := My_Result;
              Exit;
            End;
       { If thread is valid, change encoding }
        If ( Thread in [ 0 .. Maximum_Threads ] ) and ( Pictures[ Thread ] <> Nil )
          then
            My_Result := Pictures[ Thread ]^.Change_Encoding( New_Encoding_Style )
          else
            My_Result := Out_Of_Range;
       { Set the return value }
        Change_Thread_Encoding := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicRdCr8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Change_Thread_Encoding := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal Put Pixel.

    As previously defined.

***************************************)

    Procedure Internal_Put_Pixel( Image: Pointer; X, Y: LongInt; Color: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Image: ^Image_Type absolute Image;
      Begin
        My_Image^.Internal_Plot_Pixel( X, Y, Color );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit Procedure.

    This procedure closes down the
    program's image structures.

***************************************)

    Procedure Exit_Procedure; Far;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore default exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfNDef SpeedPascal}
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'PicRdCr8.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}

       {$IfDef FreePascal}
        Threads.Finish;
        My_Result := Threads.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Threads.Uninitialize( My_Result );
       {$EndIf} {FP}

        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_Procedure: Threads.Finish/Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'PicRdCr8.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure starts the program
    image structures.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        Threads.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Threads.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PicRdCr8.Initialize: Threads.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the new exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicRdCr8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PicRdCr8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicRdCr8 started' );
   {$EndIf}
  End.


