(*****************************************************************************

  Test 8
    Program version 1.42

  Purpose:
    This program is used to test the abilities of the various PPToolKit
    animation subsystems in a multi-tasking environment.

  Features:
    Performs graphical testing on the systems.

  Limitations:
    Needs minimum of CGA capable video subsystem to operate.

  Versions:
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Threads unit to set priority.
    1.21 - Minor update to use Trace unit.
    1.30 - Updated code for Delphi and Windows64.
    1.40 - Various minor improvements.
    1.41 - Minor changes for Turbo Pascal success.
    1.42 - Minor changes

  Authors:
    Paul Renaud - 2015-2024, 1999-2003, 1996-1997, 1992

  Dedication:
    To my mother Maria.

  Compilers:
    Speed Pascal/2 versions 1.51+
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

Program Test8( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { These determine the various tests to include }
  {$Define Pixels}
  {$Define Lines}
  {$Define Circles}
  {$Define Arcs}
  {$Define Spline}
  {$Define Filled_Circles}
  {$Define Filled_Rectangles}
  {$Define Set}
  {$Define Put}
  {$Define Exchange}
  {$Define Substitute}
  {$Define Rotate}
  {$Define Skew}
  {$Define Expand}

 { Used for generating additional tracing information. }
  {$UnDef Trace}
  {$Define Trace}

 { Used for generating additional debugging code }
  {$UnDef Debug}
  {$Define Debug}

 { These compilers have no equivilent to GUI, so it must be emulated }
  {$IfDef VirtualPascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Virtual Pascal }
   {$IfDef Windows32}
    {$Define GUI}
   {$EndIf} {Windows32}
   {$IfDef GUI}
    {&PMType PM}
   {$Else}
    {&PMType NoVIO}
   {$EndIf} {GUI}
   {$UnDef Debug}  { Virtual Pascal has internal memory leaks }
   {$M 64000 }
  {$EndIf}
  {$IfDef FreePascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Free Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf} {WindowsAll}
   {$IfDef GUI}
    {$AppType GUI}
   {$Else}
    {$AppType Console}
   {$EndIf} {GUI}
  {$EndIf} {FP}
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Linux}

 { Set up for DOS version }
  {$IfDef TurboPascal}
   {$Define Overlay}         { Overlay the unit to free up main memory }
   {$N+,E+}                  { Set up for Numerical co-processor or emulation }
   {$M 65520,128000,655360}  { And use the biggest stack and heap possible }
   {$R+}                     { Set range checking }
  {$EndIf} {TP}

  Uses
   {$IfDef Overlay}
    Over,  { This unit must be loaded first or program will crash }
   {$EndIf}
    CheckCPU,
    ECodes,
    ErrorBse,
    Images8,
    Letters8,
    PPTCrt,
   {$IfDef Trace}
    StrngUtl,
    Trace,
   {$EndIf}
    Time,
    Threads;

   {$IfDef Overlay}
    {$O BaseTree}
    {$O CGALow8}
    {$O CheckCPU}
    {$O EGALow8}
    {$O ErrorBse}
    {$O FntCore8}
    {$O Images8}
    {$O ImgBase}
    {$O ImgBase8}
    {$O ImgCore8}
    {$O ImgDef8}
    {$O Letters8}
    {$O MemLock}
    {$O MiscBase}
    {$O Palette8}
    {$O Pixels8}
    {$O PPTCRT}
    {$O ScrnBse8}
    {$O ScrnHld8}
    {$O Semaphor}
    {$O Threads}
    {$O Time}
    {$O TName}
    {$O VESA8}
    {$O VGALow8}
    {$O WrkCore8}
    {$O WrkCoreC}
   {$EndIf}

   {$IfDef FreePascal}
    {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
   {$EndIf}

   {$IfDef VirtualPascal}
    {&AlignData+}  { Align data on appropiate boundaries }
    {&AlignCode+}  { Align code on double word boundaries }
    {&Speed+}      { Optimize for speed }
    {$J+}          { Make constants writeable }
   {$EndIf}

  Const
   { When set to true, will show all the updates, not good for speed testing }
    Show_All = False;

   { Defines the interval to update the screen for special tests. }
    Slip_Amount = 100;

   { These are defined for the testing system }
    Empty_Test_Amount: LongInt = 1;
    Shift_Amount = 6;

   { Defines the maximum time for a test }
    Max_Time = 15 * 60;

   { This is a bit of a cheat, but neither Free Pascal and Delphi have this function }
   {$IfNDef TurboPascal}
   {$IfNDef SpeedPascal}
   {$IfNDef VirtualPascal}
    MemAvail: LongWord = $0FFFFFFF;
   {$EndIf} {VP}
   {$EndIf} {SP}
   {$EndIf} {TP}

   { possible values are Low_Colors, Medium_Colors, High_Colors, VESA_Colors }
   {$IfDef MSDOS}
    Use_Resolution = High_Colors;
   {$Else}
    Use_Resolution = VESA_Colors;
   {$EndIf}

 {$IfDef Trace}
  Var
   { Defines the trace file if needed }
    Trace_File: Trace_File_Type;
 {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set graphics mode.

    This function attempts to set the
    graphic mode to the highest possible
    value.  Note that Color value must
    be set to the highest color value at
    the beginning of this function.  It
    returns True if successful,
    otherwise False.

***************************************)

  Function Set_Graphics_Mode: Boolean;
    Var
      Options: LongInt;
      Color_Value: Graph_Colors_Range;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Set_Graphic_Mode starting' );
     {$EndIf}
      Options := 0;
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw  { or GraphicMode_UseFullScreen };
     {$EndIf}
      Color_Value := Use_Resolution;
      Repeat
        Okay := Graphic_Mode( Color_Value, Options );
        If not Okay
          then
            Dec( Color_Value );
      Until Okay or ( Color_Value < Low_Colors );
      Set_Graphics_Mode := Okay;
     {$IfDef Trace}
      TWriteLnBoolean( Trace_File, 'Set_Graphic_Mode finished, result is', Okay );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump Input Queue.

    This procedure is responsible for
    clearing the keyboard input queue.

***************************************)

  Procedure Dump_Input_Queue;
    Var
      Data: Char;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Dump_Input_Queue starting' );
     {$EndIf}
     {$IfDef FreePascal}
      While KeyPressed() do  { FreePascal bug }
     {$Else}
      While KeyPressed do
     {$EndIf}
        Begin
         {$IfDef FreePascal}
          Data := ReadKey();  { FreePascal bug}
         {$Else}
          Data := ReadKey;
         {$EndIf}
          If Data = #0
            then
              Begin
               {$IfDef FreePascal}
                Data := ReadKey();  { FreePascal bug }
               {$Else}
                Data := ReadKey;
               {$EndIf}
              End;
        End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Dump_Input_Queue finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Empty.

    This procedure is responsible for
    doing absolutely nothing.

***************************************)

  Procedure Empty( Value1, Value2, Value3: Integer ); Far;
    Begin
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Empty test.

    This function is responsible for
    testing the systems speed.

***************************************)

  Function Empty_Test( X_Range, Y_Range: Integer ): LongInt;
    Var
      Image: Pointer;
      Count,
      Time_Data: LongInt;
      My_Time: Real_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Empty_Test starting' );
     {$EndIf}
     { Set default return value }
      Empty_Test := 0;
      Count := 0;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Empty_Test: Image creation error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Empty_Test: Image creation error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     { Clear the image }
      Image_Fill( Image, Yellow );
     { Put image on screen }
      If not Screen_Set_Image( Image, 0, 0 )
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Empty_Test: Screen_Set_Image error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Empty_Test: Screen_Set_Image error', Out_Of_Range );
            RunError( Out_Of_Range );
          End;
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Call procedure }
        Empty( Random( X_Range ), Random( Y_Range ), Random( 256 ) );
        Inc( Count );
      Until Count >= Empty_Test_Amount;
      My_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
     { Calculate test result }
      If My_Time > 0
        then
          Empty_Test := Round( Count / My_Time );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Empty_Test finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Generate.

    This function returns a random
    number of the range with an over or
    under amount of the supplied amount.

***************************************)

  Function Generate( Range, Over: Integer ): Integer;
   {$IfDef FreePascal} Inline; {$EndIf}
   {$IfDef VirtualPascal} Inline; {$EndIf}
    Begin
      Generate := Random( Range + Over + Over ) - Over;
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Pixel test.

    This function is responsible for
    testing the pixel system. It returns
    the number of pixels displayed per
    second.

***************************************)

  Function Pixel_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Pixel_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Pixel_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the pixel }
        Screen_Plot_Pixel( Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 256 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count >= Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result:= Round( Count / Current_Time );
     { Set the return value }
      Pixel_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Line test.

    This function is responsible for
    testing the system.  It returns the
    number of lines drawn per second.

***************************************)

  Function Line_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Line_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Line_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Done := False;
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw a line }
        Screen_Draw_Line( Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Generate( X_Range, 10 ), Generate( Y_Range, 10 ),
                          Random( 256 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count >= Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Line_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Circle test.

    This function is responsible for
    testing the system.  It returns the
    number of circles drawn per second.

***************************************)

  Function Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Circle_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Circle_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Done := False;
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw a circle }
        Screen_Draw_Circle( Random( X_Range ), Random( Y_Range ), Random( 150 ), Random( 256 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count >= Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Arc test.

    This function is responsible for
    testing the system.  It returns the
    number of Arcs drawn per second.

***************************************)

  Function Arc_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Arc_Test starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Arc_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Done := False;
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the arc }
        Screen_Draw_Arc( Random( X_Range ), Random( Y_Range ), Random( 360 ), Random( 360 ), Random( 150 ), Random( 256 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count >= Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Arc_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Arc_Test: Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Arc_Test: Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, 'Arc_Test: Time: ', Current_Time );
      TWriteLnInt( Trace_File, 'Arc_Test finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Spline test.

    This function is responsible for
    testing the system. It returns the
    number of Bezier Splines drawn per
    second.

***************************************)

  Function Spline_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Spline_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Spline_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Done := False;
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the spline }
        Screen_Draw_Bezier_Spline( Random( X_Range ), Random( Y_Range ), Random( X_Range ), Random( Y_Range ),
                                   Random( X_Range ), Random( Y_Range ), Random( X_Range ), Random( Y_Range ), Random( 256 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count >= Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Spline_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal pixel test.

    This function returns the number of
    pixels put on the image per second.

***************************************)

  Function Internal_Pixel_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Pixel_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Pixel_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the pixel }
        Image_Plot_Pixel( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod 1024 ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Pixel_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d pixel test.

    This function returns the number of
    3-D pixels drawn on image per
    second.

***************************************)

  Function Internal_3d_Pixel_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Pixel_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default test result }
      Internal_3d_Pixel_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Fill the window with black/initialize the z-buffer }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the pixel }
        Image_Plot_3d_Pixel( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 32000 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod 1024 ) = 0 ) or Show_All
          then
            Begin
             { Put pixel on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Pixel_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal line test.

    This function returns the number of
    lines drawn on the image per second.

***************************************)

  Function Internal_Line_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Line_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Line_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the line }
        Image_Draw_Line( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ),
                         Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Line_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d line test.

    This function returns the number of
    3-D lines put on the image per
    second.

***************************************)

  Function Internal_3d_Line_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Line_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_3d_Line_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the line }
        Image_Draw_3d_Line( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 32000 ),
                            Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 32000 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Line_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal circle test.

    This function returns the amount of
    circles drawn on the image per
    second.

***************************************)

  Function Internal_Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Circle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Circle_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the circle }
        Image_Draw_Circle( Image, Random( X_Range ), Random( Y_Range ), Random( 150 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Spline test.

    This function returns the number of
    splines draw on the image per
    second.

***************************************)

  Function Internal_Spline_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Spline_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Spline_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the spline }
        Image_Draw_Bezier_Spline( Image, Random( X_Range ), Random( Y_Range ), Random( X_Range ), Random( Y_Range ),
                                  Random( X_Range ), Random( Y_Range ), Random( X_Range ), Random( Y_Range ), Random( 256 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Spline_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal Arc test.

    This function returns the number of
    Arcs drawn on the image per second.

***************************************)

  Function Internal_Arc_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Arc_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Arc_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the arc }
        Image_Draw_Arc( Image, Random( X_Range ), Random( Y_Range ), Random( 360 ),
                        Random( 360 ), Random( 150 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Arc_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Screen filled circle test.

    This function returns the amount of
    circles drawn on the image per
    second.

***************************************)

  Function Screen_Filled_Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Screen_Filled_Circle_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Screen_Filled_Circle_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the circle }
        Screen_Draw_Filled_Circle( Random( X_Range ), Random( Y_Range ), Random( 100 ), Random( 255 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Screen_Filled_Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Screen filled rectangle test.

    This function returns the number of filled
    rectangles drawn on the image per second.

*************************************************)

  Function Screen_Filled_Rectangle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Screen_Filled_Rectangle_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Screen_Filled_Rectangle_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the rectangle }
        Screen_Draw_Filled_Rectangle( Generate( X_Range, 10 ), Generate( Y_Range, 10 ),
                                      Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 255 ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or Done;
      Current_Time := End_Timer( Time_Data );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Screen_Filled_Rectangle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal filled circle test.

    This function returns the number of filled
    circles drawn on the image per second.

*************************************************)

  Function Internal_Filled_Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Filled_Circle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_Error_Code: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Filler: Filler_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Filled_Circle_Test := 0;
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Exit;
          End;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
            Okay := Fill_Finish( Filler );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Set fill color }
        If not Fill_Set_Color( Filler, Random( 255 ) )
          then
            Begin
              My_Error_Code := Filler.Get_Error_Code;
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Fill_Set_Color error', My_Error_Code );
             {$EndIf}
              Severe_Error_Dialog( 'Test8.' + Title + ': Fill_Set_Color error', My_Error_Code );
              RunError( My_Error_Code );
            End;
       { Draw the circle }
        Image_Draw_Filled_Circle( Image, Random( X_Range ), Random( Y_Range ), Random( 100 ), Filler );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Filled_Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
      Okay := Fill_Finish( Filler );
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal filled rectangle test.

    This function returns the number of filled
    rectangles drawn on the image per second.

*************************************************)

  Function Internal_Filled_Rectangle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Filled_Rectangle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_Error_Code: LongInt;
      Current_Time: Real_Type;
      Filler: Filler_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Filled_Rectangle_Test := 0;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Start the fill structure }
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Image_Dispose( Image );
            Exit;
          End;
      Okay := True;
      Done := False;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ': Prep finished, starting test!' );
     {$EndIf}
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Set the fill color }
        If not Fill_Set_Color( Filler, Random( 255 ) )
          then
            Begin
              My_Error_Code := Filler.Get_Error_Code;
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Fill_Set_Color error', My_Error_Code );
             {$EndIf}
              Severe_Error_Dialog( 'Test8.'+ Title + ': Fill_Set_Color error', My_Error_Code );
              RunError( My_Error_Code );
            End;
       { Draw the rectangle }
        Image_Draw_Filled_Rectangle( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ),
                                     Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Filler );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Filled_Rectangle_Test := My_Result;
     { Finish the fill structure }
      Okay := Fill_Finish( Filler );
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal filled 3-d circle test.

    This function returns the number of Filled 3-D
    circles drawn on the image per second.

*************************************************)

  Function Internal_Filled_3d_Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Filled_3d_Circle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_Error_Code: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Filler: Filler_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Filled_3d_Circle_Test := 0;
     { Start the fill structure }
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Exit;
          End;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
            Okay := Fill_Finish( Filler );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Set the fill color }
        If not Fill_Set_Color( Filler, Random( 255 ) )
          then
            Begin
              My_Error_Code := Filler.Get_Error_Code;
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Fill_Set_Color error', My_Error_Code );
             {$EndIf}
              Severe_Error_Dialog( 'Test8.' + Title + ': Fill_Set_Color error', My_Error_Code );
              RunError( My_Error_Code );
            End;
       { Draw the circle }
        Image_Draw_Filled_3d_Circle( Image, Random( X_Range ), Random( Y_Range ), Random( 32000 ), Random( 100 ), Filler );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Filled_3d_Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
      Okay := Fill_Finish( Filler );
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal filled 3-d rectangle test.

    This function returns the number of Filled
    3-D rectangles drawn on the imag per second.

*************************************************)

  Function Internal_Filled_3d_Rectangle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Filled_3d_Rectangle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_Error_Code: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Filler: Filler_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_Filled_3d_Rectangle_Test := 0;
     { Start the fill structure }
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Exit;
          End;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
            Okay := Fill_Finish( Filler );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Set the fill color }
        If not Fill_Set_Color( Filler, Random( 255 ) )
          then
            Begin
              My_Error_Code := Filler.Get_Error_Code;
             {$IfDef Trace}
              TDoneInt( Trace_File, Title + ': Fill_Set_Color error', My_Error_Code );
             {$EndIf}
              Severe_Error_Dialog( 'Test8.' + Title + ': Fill_Set_Color error', My_Error_Code );
              RunError( My_Error_Code );
            End;
       { Draw the rectangle }
        Image_Draw_3d_Filled_Rectangle( Image, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 32000 ),
                                        Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Filler );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Filled_3d_Rectangle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
      Okay := Fill_Finish( Filler );
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d Arc test.

    This function returns the number of
    3-d Arcs drawn on the image per
    second.

***************************************)

  Function Internal_3d_Arc_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Arc_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_3d_Arc_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the arc }
        Image_Draw_3d_Arc( Image, Random( X_Range ), Random( Y_Range ), Random( 32000 ),
                           Random( 360 ), Random( 360 ), Random( 150 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Arc_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d circle test.

    This function returns the number of
    3-D circles drawn on the image per
    second.

***************************************)

  Function Internal_3d_Circle_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Circle_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_3d_Circle_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the circle }
        Image_Draw_3d_Circle( Image, Random( X_Range ), Random( Y_Range ), Random( 32000 ), Random( 150 ), Random( 250 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Circle_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d Spline test.

    This function returns the number of
    3-D Bezier splines drawn on the
    image per second.

***************************************)

  Function Internal_3d_Spline_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Spline_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Internal_3d_Spline_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, Black );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the spline }
        Image_Draw_3d_Bezier_Spline( Image, Random( X_Range ), Random( Y_Range ), Random( X_Range ),
                                     Random( Y_Range ), Random( X_Range ), Random( Y_Range ), Random( X_Range ),
                                     Random( Y_Range ), Random( 32000 ), Random( 255 ) );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Spline_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set test.

    This function returns the number of
    images per second that the graphical
    subsystem can display.

***************************************)

  Function Set_Test( X_Range, Y_Range, Limit: LongInt ): LongInt;
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_X_Range,
      My_Y_Range: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Set_Test starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Set_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      My_X_Range := X_Range div 2;
      My_Y_Range := Y_Range div 2;
     { Create the test screen }
      Image := Image_Create( My_X_Range, My_Y_Range );
      While ( Image = Nil ) and ( My_X_Range > 4 ) and ( My_Y_Range > 4 ) do
        Begin
          Dec( My_X_Range );
          Dec( My_Y_Range );
          Image := Image_Create( My_X_Range, My_Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Set_Test exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the image }
      Image_Dither_Ellipse( Image, Light_Green, Black, 0, 0 );
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Put image on screen }
        Okay := Screen_Set_Image( Image, Generate( X_Range, My_X_Range ), Generate( Y_Range, My_Y_Range ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count = Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Set_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Set_Test: Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Set_Test: Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, 'Set_Test: Time: ', Current_Time );
      TWriteLnInt( Trace_File, 'Set_Test finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Put test.

    This function returns the number of
    images per second that the graphical
    subsystem can display.

***************************************)

  Function Put_Test( X_Range, Y_Range, Limit: LongInt ): LongInt;
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_X_Range,
      My_Y_Range: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Put_Test starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Put_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      My_X_Range := X_Range div 2;
      My_Y_Range := Y_Range div 2;
     { Create the test screen }
      Image := Image_Create( My_X_Range, My_Y_Range );
      While ( Image = Nil ) and ( My_X_Range > 4 ) and ( My_Y_Range > 4 ) do
        Begin
          Dec( My_X_Range );
          Dec( My_Y_Range );
          Image := Image_Create( My_X_Range, My_Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Put_Test exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the image }
      Image_Dither_Ellipse( Image, White, Black, 0, 0 );
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Put the image on screen }
        Okay := Screen_Put_Image( Image, Generate( X_Range, My_X_Range ), Generate( Y_Range, My_Y_Range ) );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count = Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Put_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Put_Test: Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Put_Test: Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, 'Put_Test: Time: ', Current_Time );
      TWriteLnInt( Trace_File, 'Put_Test finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Exchange test.

    This function returns the number of
    images per second that the graphical
    subsystem can exchange.

***************************************)

  Function Exchange_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Exchange_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      XWhere,
      YWhere: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Exchange_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the test screen }
      X_Range := X_Range div 2;
      Y_Range := Y_Range div 2;
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the image }
      Image_Dither_Ellipse( Image, Light_Red, Black, 0, 0 );
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Calculate coordinates }
        XWhere := Generate( X_Range, 10 );
        YWhere := Generate( Y_Range, 10 );
       { Put the image on screen }
        Okay := Screen_Exchange_Image( Image, XWhere, YWhere );
        Inc( Count );
        If ( Count mod 8 ) = 0
          then
            Begin
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
       { Remove the image from screen }
        Okay := Screen_Exchange_Image( Image, XWhere, YWhere );
      Until ( Count >= Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( ( Count * 2 ) / Current_Time );
     { Set the return value }
      Exchange_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Rotation test.

    This function returns the number of
    images that the graphical sub-system
    can put on the image per second.

***************************************)

  Function Rotation_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Rotation_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data,
      My_Error_Code: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Filler: Filler_Type;
      X_Hold,
      Y_Hold: Word;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
     { Set default return value }
      Rotation_Test := 0;
      If not Fill_Start( Filler )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Error_Code );
           {$EndIf}
            Exit;
          End;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create and display the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
            Okay := Fill_Finish( Filler );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlapping image }
      Image2 := Image_Create( Y_Hold, Y_Hold );
      While ( Image2 = Nil ) and ( X_Hold > 4 ) and ( Y_Hold > 4 ) do
        Begin
          Dec( X_Hold );
          Dec( Y_Hold );
          Image2 := Image_Create( X_Hold, Y_Hold );
        End;
      If Image2 = Nil
        then
          Begin
            Okay := Fill_Finish( Filler );
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the overlapping image }
      Image_Dither_Ellipse( Image2, Light_Blue, Black, 0, 0 );
     { Set the fill color }
      If not Fill_Set_Color( Filler, Light_Red )
        then
          Begin
            My_Error_Code := Filler.Get_Error_Code;
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Fill_Set_Color error', My_Error_Code );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Fill_Set_Color error', My_Error_Code );
            RunError( My_Error_Code );
          End;
     { Draw characer on image }
      Okay := Draw_Character( Image2, 0, 0, Y_Hold, Y_Hold, 'R', Filler );
      Count := 0;
      Done := False;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Clear the image }
        Image_Fill( Image1, White );
       { Put pixel in center }
        Image_Plot_Pixel( Image1, X_Hold, Y_Hold, Red );
       { Put the image }
        Image_Rotate_Put_Image( Image1, X_Hold, Y_Hold, Image2, Count );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image2 );
      Image_Dispose( Image1 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Rotation_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
      Okay := Fill_Finish( Filler );
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Skew test.

    This function returns the number
    that the graphical subsystem can put
    on the image per second.

***************************************)

  Function Skew_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      X_Hold,
      Y_Hold,
      Left_X,
      Left_Y,
      Right_X,
      Right_Y,
      Bottom_X,
      Bottom_Y: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Skew_Test starting' );
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
     { Set default return value }
      Skew_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Skew_Test exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, White );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlying image }
      Image2 := Image_Create( X_Hold, Y_Hold );
      While ( Image2 = Nil ) and ( X_Hold > 4 ) and ( Y_Hold > 4 ) do
        Begin
          Dec( X_Hold );
          Dec( Y_Hold );
          Image2 := Image_Create( X_Hold, Y_Hold );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Skew_Test exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the overlaying image }
      Image_Dither_Ellipse( Image2, Red, Blue, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates }
        Left_X := Generate( X_Range, 10 );
        Left_Y := Generate( Y_Range, 10 );
        Right_X := Generate( X_Range, 10 );
        Right_Y := Generate( Y_Range, 10 );
        Bottom_X := Generate( X_Range, 10 );
        Bottom_Y := Generate( Y_Range, 10 );
       { Put small image on large }
        Image_Skew_Put_Image( Image1, Left_X, Left_Y, Right_X, Right_Y, Bottom_X, Bottom_Y, Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Skew_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, 'Skew_Test: Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.Skew_Test: Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, 'Skew_Test: Time: ', Current_Time );
      TWriteLnInt( Trace_File, 'Skew_Test finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Expand test.

    This function returns the number
    that the graphical subsystem can put
    on the image per second.

***************************************)

  Function Expand_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Expand_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      X_Hold,
      Y_Hold,
      Top_Left_X,
      Top_Left_Y,
      Top_Right_X,
      Top_Right_Y,
      Bottom_Left_X,
      Bottom_Left_Y,
      Bottom_Right_X,
      Bottom_Right_Y: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Expand_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, White );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the small image }
      Image2 := Image_Create( Y_Hold, Y_Hold );
      While ( Image2 = Nil ) and ( X_Hold > 4 ) and ( Y_Hold > 4 ) do
        Begin
          Dec( X_Hold );
          Dec( Y_Hold );
          Image2 := Image_Create( X_Hold, Y_Hold );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with ellipse }
      Image_Dither_Ellipse( Image2, Orange, Green, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates }
        Top_Left_X := Generate( X_Range, 10 );
        Top_Left_Y := Generate( Y_Range, 10 );
        Top_Right_X := Generate( X_Range, 10 );
        Top_Right_Y := Generate( Y_Range, 10 );
        Bottom_Left_X := Generate( X_Range, 10 );
        Bottom_Left_Y := Generate( Y_Range, 10 );
        Bottom_Right_X := Generate( X_Range, 10 );
        Bottom_Right_Y := Generate( Y_Range, 10 );
       { Put small image on large one }
        Image_Translate_Put_Image( Image1, Top_Left_X, Top_Left_Y, Top_Right_X, Top_Right_Y,
                                   Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_Right_Y, Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Expand_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Substitute test.

    This function returns the number of
    images that can be put on the base
    image per second.

***************************************)

  Function Substitute_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Substitute_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Substitute_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, White );
     { Fill image with dots }
      For Count := 1 to 50000 do
        Image_Plot_Pixel( Image, Random( X_Range ), Random( Y_Range ), Blue );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
        If Odd( Count )
          then
            Okay := Image_Substitute_Color( Image, [ Blue ], Red )
          else
            Okay := Image_Substitute_Color( Image, [ Red ], Blue );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Substitute_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal put test.

    This function returns the number of
    images can be put on the base image
    per second.

***************************************)

  Function Internal_Put_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Put_Test';
    Var
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Image1,
      Image2: Pointer;
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Put_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, White );
     { Create and initialize the overlying window }
      X_Range := X_Range div 2;
      Y_Range := Y_Range div 2;
      Image2 := Image_Create( X_Range, Y_Range );
      While ( Image2 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image2 := Image_Create( X_Range, Y_Range );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the small image }
      Image_Dither_Ellipse( Image2, Red, Black, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Put small image on image }
        Image_Put_Image( Image1, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Put_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal set test.

    This function returns the number of
    images that could be set on the base
    image per second.

***************************************)

  Function Internal_Set_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Set_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Set_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, White );
     { Create and initialize the overlying window }
      X_Range := X_Range div 2;
      Y_Range := Y_Range div 2;
      Image2 := Image_Create( X_Range, Y_Range );
      While ( Image2 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image2 := Image_Create( X_Range, Y_Range );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color the small image }
      Image_Dither_Ellipse( Image2, White, Blue, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Put small image on image }
        Image_Dump_Image( Image1, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Set_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal 3-d put test.

    This function returns the number of
    images that can be 3-D put on the
    base image per second.

***************************************)

  Function Internal_3d_Put_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_3d_Put_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_3d_Put_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create_3d( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, Green );
     { Create and initialize the overlying window }
      X_Range := X_Range div 2;
      Y_Range := Y_Range div 2;
      Image2 := Image_Create( X_Range, Y_Range );
      While ( Image2 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image2 := Image_Create( X_Range, Y_Range );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color small image }
      Image_Dither_Ellipse( Image2, Blue, Black, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Put small image on image }
        Image_Put_3d_Image( Image1, Generate( X_Range, 10 ), Generate( Y_Range, 10 ), Random( 32000 ), Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
                    End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_3d_Put_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal exchange test.

    This function returns the number of
    images that can be exchanged on the
    base image per second.

***************************************)

  Function Internal_Exchange_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Exchange_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      XWhere,
      YWhere: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Exchange_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image1 := Image_Create( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image1, White );
     { Create and initialize the overlying window }
      X_Range := X_Range div 2;
      Y_Range := Y_Range div 2;
      Image2 := Image_Create( X_Range, Y_Range );
      While ( Image2 = Nil ) and ( X_Range > 4 ) and ( Y_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image2 := Image_Create( X_Range, Y_Range );
        End;
      If Image2 = Nil
        then
          Begin
            Image_Dispose( Image1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Color small image }
      Image_Dither_Ellipse( Image2, Yellow, Red, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates }
        XWhere := Generate( X_Range, 10 );
        YWhere := Generate( Y_Range, 10 );
       { Put small image on large one }
        Image_Exchange_Image( Image1, XWhere, YWhere, Image2 );
        Inc( Count );
        If ( ( Count mod Slip_Amount ) = 0 ) or Show_All
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { FreePascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
       { Remove small image from large }
        Image_Exchange_Image( Image1, XWhere, YWhere, Image2 );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( ( Count * 2 ) / Current_Time );
     { Set the return value }
      Internal_Exchange_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'Test8.' + Title + ': Memory check error', Memory_Allocation_Error  );
            RunError( Memory_Allocation_Error  );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Test system.

    This function is responsible for
    testing the system.

***************************************)

  Procedure Test_System;
    Var
      Limit,
      Current_Time,
      Put_Result,
      Dot_Result,
      Arc_Result,
      Set_Result,
      Test_Limit,
      Skew_Result,
      Line_Result,
      IArc_Result,
      ISet_Result,
      ILine_Result,
      Pixel_Result,
      Empty_Result,
      Spline_Result,
      Circle_Result,
      Expand_Result,
      Arc_3d_Result,
      Put_3d_Result,
      My_Error_Code,
      ICircle_Result,
      ISpline_Result,
      Line_3d_Result,
      Exchange_Result,
      Rotation_Result,
      Pixel_3d_Result,
      Circle_3d_Result,
      Spline_3d_Result,
      Substitute_Result,
      Internal_Put_Result,
      Filled_Circle_Result,
      IFilled_Circle_Result,
      Filled_Rectangle_Result,
      Filled_3d_Circle_Result,
      IFilled_Rectangle_Result,
      Internal_Exchange_Result,
      Filled_3d_Rectangle_Result: LongInt;
      Total_Time: Real_Type;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Test_System starting' );
     {$EndIf}
     {$IfNDef SkipWrite}
      WriteLn( 'Starting system tests, please wait' );
     {$EndIf}
     { Initialize variables }
      Put_Result := 0;
      Dot_Result := 0;
      Arc_Result := 0;
      Set_Result := 0;
      Skew_Result := 0;
      Line_Result := 0;
      IArc_Result := 0;
      ISet_Result := 0;
      ILine_Result := 0;
      Pixel_Result := 0;
      Empty_Result := 0;
      Spline_Result := 0;
      Circle_Result := 0;
      Expand_Result := 0;
      Arc_3d_Result := 0;
      Put_3d_Result := 0;
      ICircle_Result := 0;
      ISpline_Result := 0;
      Line_3d_Result := 0;
      Exchange_Result := 0;
      Rotation_Result := 0;
      Pixel_3d_Result := 0;
      Circle_3d_Result := 0;
      Spline_3d_Result := 0;
      Substitute_Result := 0;
      Internal_Put_Result := 0;
      Filled_Circle_Result := 0;
      IFilled_Circle_Result := 0;
      Filled_Rectangle_Result := 0;
      Filled_3d_Circle_Result := 0;
      IFilled_Rectangle_Result := 0;
      Internal_Exchange_Result := 0;
      Filled_3d_Rectangle_Result := 0;
     { Set up the graphic mode. }
      Okay := Set_Graphics_Mode;
      If Okay
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Test_System: Starting Time test.' );
           {$EndIf}
            If Get_Number_CPUs > 1
              then
                Begin
                 {$IfNDef OS2}
                 { Reset thread priority for testing purposes }
                  My_Error_Code := Change_Thread_Priority( Nil, High, 127 );
                 {$IfNDef Linux}
                  If My_Error_Code <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TDoneInt( Trace_File, 'Test_System: Change_Thread_Priority error', My_Error_Code );
                       {$EndIf}
                        Severe_Error_Dialog( 'Test8.Test_System: Change_Thread_Priority error', My_Error_Code );
                        RunError( My_Error_Code );
                      End;
                 {$EndIf} {Linux}
                 {$EndIf} {OS/2}
                End;
           { Give program a chance to stabilize }
            Delay( 500 );
           { Start the empty test }
            Repeat
              Empty_Test_Amount := Empty_Test_Amount * 2;
             { Start the test }
              Current_Time := Start_Timer;
              Empty_Result := Empty_Test( Maximum_X, Maximum_Y );
              Total_Time := End_Timer( Current_Time );
            Until ( Total_Time > 6 ) or
                   {$IfDef FreePascal}
                    KeyPressed();  { FreePascal bug }
                   {$Else}
                    KeyPressed;
                   {$EndIf}
            Dump_Input_Queue;
            Limit := Empty_Result;
            If Limit < 1000
              then
                Limit := 1000;
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Test_System: Finished Time test' );
           {$EndIf}
            Test_Limit := Limit shr Shift_Amount;
           {$IfDef Pixels}
            Screen_Clear;
            Dot_Result := Pixel_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Lines}
            Screen_Clear;
            Line_Result := Line_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Circles}
            Screen_Clear;
            Circle_Result := Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Arcs}
            Screen_Clear;
            Arc_Result := Arc_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Spline}
            Screen_Clear;
            Spline_Result := Spline_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Circles}
            Screen_Clear;
            Filled_Circle_Result := Screen_Filled_Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            Screen_Clear;
            Filled_Rectangle_Result := Screen_Filled_Rectangle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Put}
            Screen_Clear;
            Put_Result := Put_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Exchange}
            Screen_Clear;
            Exchange_Result := Exchange_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Set}
            Screen_Clear;
            Set_Result := Set_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Pixels}
            Screen_Clear;
            Pixel_Result := Internal_Pixel_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Lines}
            Screen_Clear;
            ILine_Result := Internal_Line_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Circles}
            Screen_Clear;
            ICircle_Result := Internal_Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Arcs}
            Screen_Clear;
            IArc_Result := Internal_Arc_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Spline}
            Screen_Clear;
            ISpline_Result := Internal_Spline_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Circles}
            Screen_Clear;
            IFilled_Circle_Result := Internal_Filled_Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            Screen_Clear;
            IFilled_Rectangle_Result := Internal_Filled_Rectangle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Put}
            Screen_Clear;
            Internal_Put_Result := Internal_Put_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Exchange}
            Screen_Clear;
            Internal_Exchange_Result := Internal_Exchange_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Set}
            Screen_Clear;
            ISet_Result := Internal_Set_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Substitute}
            Screen_Clear;
            Substitute_Result := Substitute_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Rotate}
            Screen_Clear;
            Rotation_Result := Rotation_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Skew}
            Screen_Clear;
            Skew_Result := Skew_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Expand}
            Screen_Clear;
            Expand_Result := Expand_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Pixels}
            Screen_Clear;
            Pixel_3d_Result := Internal_3d_Pixel_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Lines}
            Screen_Clear;
            Line_3d_Result := Internal_3d_Line_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Circles}
            Screen_Clear;
            Circle_3d_Result := Internal_3d_Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Arcs}
            Screen_Clear;
            Arc_3d_Result := Internal_3d_Arc_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Spline}
            Screen_Clear;
            Spline_3d_Result := Internal_3d_Spline_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Circles}
            Screen_Clear;
            Filled_3d_Circle_Result := Internal_Filled_3d_Circle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            Screen_Clear;
            Filled_3d_Rectangle_Result := Internal_Filled_3d_Rectangle_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Put}
            Screen_Clear;
            Put_3d_Result := Internal_3d_Put_Test( Maximum_X, Maximum_Y, Test_Limit );
           {$EndIf}
           {$IfDef Exchange}
           {$EndIf}
            Restore_Mode;
            Sound( 1000, 500 );
           {$IfNDef SkipWrite}
            WriteLn( 'Testing of window system complete' );
            WriteLn( 'The system calls empty routines at approximately ', Empty_Result, ' calls per second.' );
            WriteLn( 'Direct to screen' );
           {$IfDef Pixels}
            WriteLn( ' Approximately ', Dot_Result, ' pixels per second.' );
           {$EndIf}
           {$IfDef Lines}
            WriteLn( ' Approximately ', Line_Result, ' lines per second.' );
           {$EndIf}
           {$IfDef Circles}
            WriteLn( ' Approximately ', Circle_Result, ' circles per second.' );
           {$EndIf}
           {$IfDef Arcs}
            WriteLn( ' Approximately ', Arc_Result, ' arcs per second.' );
           {$EndIf}
           {$IfDef Spline}
            WriteLn( ' Approximately ', Spline_Result, ' bezier splines per second.' );
           {$EndIf}
           {$IfDef Filled_Circles}
            WriteLn( ' Approximately ', Filled_Circle_Result, ' filled circles per second.' );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            WriteLn( ' Approximately ', Filled_Rectangle_Result, ' filled rectanges per second.' );
           {$EndIf}
           {$IfDef Set}
            WriteLn( ' Approximately ', Set_Result, ', images added per second.' );
           {$EndIf}
           {$IfDef Put}
            WriteLn( ' Approximately ', Put_Result, ' images inserted per second.' );
           {$EndIf}
           {$IfDef Exchange}
            WriteLn( ' Approximately ', Exchange_Result, ' images exchanged per second.' );
           {$EndIf}
            WriteLn( 'Internally to window' );
           {$IfDef Pixels}
            WriteLn( ' Approximately ', Pixel_Result, ' internal pixels per second.' );
           {$EndIf}
           {$IfDef Lines}
            WriteLn( ' Approximately ', ILine_Result, ' internal lines per second.' );
           {$EndIf}
           {$IfDef Circles}
            WriteLn( ' Approximately ', ICircle_Result, ' internal circles per second. ' );
           {$EndIf}
           {$IfDef Arcs}
            WriteLn( ' Approximately ', IArc_Result, ' internal arcs per second.' );
           {$EndIf}
           {$IfDef Spline}
            WriteLn( ' Approximately ', ISpline_Result, ' internal Bezier Splines per second.' );
           {$EndIf}
           {$IfDef Filled_Circles}
            WriteLn( ' Approximately ', IFilled_Circle_Result, ' internal filled circles per second.' );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            WriteLn( ' Approximately ', IFilled_Rectangle_Result, ' internal filled rectanges per second.' );
           {$EndIf}
           {$IfDef Set}
            WriteLn( ' Approximately ', ISet_Result, ' internal image puts per second' );
           {$EndIf}
           {$IfDef Put}
            WriteLn( ' Approximately ', Internal_Put_Result, ' internal image insertions per second' );
           {$EndIf}
           {$IfDef Exchange}
            WriteLn( ' Approximately ', Internal_Exchange_Result, ' internal image exchanges per second' );
           {$EndIf}
           {$IfDef Substitute}
            WriteLn( ' Approximately ', Substitute_Result, ' image substitutions per second' );
           {$EndIf}
           {$IfDef Rotate}
            WriteLn( ' Approximately ', Rotation_Result, ' images rotations per second.' );
           {$EndIf}
           {$IfDef Skew}
            WriteLn( ' Approximately ', Skew_Result, ' images skews per second.' );
           {$EndIf}
           {$IfDef Expand}
            WriteLn( ' Approximately ', Expand_Result, ' image expansions per second' );
           {$EndIf}
            WriteLn( 'internal to 3d window' );
           {$IfDef Pixels}
            WriteLn( ' Approximately ', Pixel_3d_Result, ' internal 3d pixels per second.' );
           {$EndIf}
           {$IfDef Lines}
            WriteLn( ' Approximately ', Line_3d_Result, ' internal 3d lines per second.' );
           {$EndIf}
           {$IfDef Circles}
            WriteLn( ' Approximately ', Circle_3d_Result, ' internal 3d circles per second.' );
           {$EndIf}
           {$IfDef Arcs}
            WriteLn( ' Approximately ', Arc_3d_Result, ' internal 3d arcs per second.' );
           {$EndIf}
           {$IfDef Spline}
            WriteLn( ' Approximately ', Spline_3d_Result, ' internal 3d Bezier Splines per second.' );
           {$EndIf}
           {$IfDef Filled_Circles}
            WriteLn( ' Approximately ', Filled_3d_Circle_Result, ' internal 3d filled circles per second.' );
           {$EndIf}
           {$IfDef Filled_Rectangles}
            WriteLn( ' Approximately ', Filled_3d_Rectangle_Result, ' internal 3d filled rectangles per second.' );
           {$EndIf}
           {$IfDef Put}
            WriteLn( ' Approximately ', Put_3d_Result, ' 3d images inserted per second.' );
           {$EndIf}
           {$IfNDef Linux}
            WriteLn( 'Please press ENTER to exit' );
            ReadLn;
           {$EndIf} {Linux}
           {$EndIf} {SkipWrite}
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Test_System: All tests finished' );
           {$EndIf}
          End
        else
          Begin
           {$IfNDef SkipWrite}
            WriteLn( 'Graphic mode unsupported!' );
           {$EndIf}
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Test_System: Graphic mode unsupported' );
           {$EndIf}
            Error_Dialog( 'Test_System: Graphic mode unsupported!', 1 );
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Test_System finished, results are...' );
      TWriteLn( Trace_File, 'The system calls empty routines at approximately ' +
                            ToStr( Empty_Result ) + ' calls per second.' );
      TWriteLn( Trace_File, 'Direct to screen' );
     {$IfDef Pixels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Dot_Result ) + ' pixels per second.' );
     {$EndIf}
     {$IfDef Lines}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Line_Result ) + ' lines per second.' );
     {$EndIf}
     {$IfDef Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Circle_Result ) + ' circles per second.' );
     {$EndIf}
     {$IfDef Arcs}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Arc_Result ) + ' arcs per second.' );
     {$EndIf}
     {$IfDef Spline}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Spline_Result ) + ' bezier splines per second.' );
     {$EndIf}
     {$IfDef Filled_Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Filled_Circle_Result ) + ' filled circles per second.' );
     {$EndIf}
     {$IfDef Filled_Rectangles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Filled_Rectangle_Result ) + ' filled rectanges per second.' );
     {$EndIf}
     {$IfDef Set}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Set_Result ) + ' images added per second.' );
     {$EndIf}
     {$IfDef Put}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Put_Result ) + ' images inserted per second.' );
     {$EndIf}
     {$IfDef Exchange}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Exchange_Result ) + ' images exchanged per second.' );
     {$EndIf}
      TWriteLn( Trace_File, 'Internally to window' );
     {$IfDef Pixels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Pixel_Result ) + ' internal pixels per second.' );
     {$EndIf}
     {$IfDef Lines}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( ILine_Result ) + ' internal lines per second.' );
     {$EndIf}
     {$IfDef Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( ICircle_Result ) + ' internal circles per second.' );
     {$EndIf}
     {$IfDef Arcs}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( IArc_Result ) + ' internal arcs per second.' );
     {$EndIf}
     {$IfDef Spline}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( ISpline_Result ) + ' internal Bezier Splines per second.' );
     {$EndIf}
     {$IfDef Filled_Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( IFilled_Circle_Result ) + ' internal filled circles per second.' );
     {$EndIf}
     {$IfDef Filled_Rectangles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( IFilled_Rectangle_Result ) + ' internal filled rectanges per second.' );
     {$EndIf}
     {$IfDef Set}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( ISet_Result ) + ' internal image puts per second' );
     {$EndIf}
     {$IfDef Put}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Internal_Put_Result ) + ' internal image insertions per second' );
     {$EndIf}
     {$IfDef Exchange}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Internal_Exchange_Result ) + ' internal image exchanges per second' );
     {$EndIf}
     {$IfDef Substitute}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Substitute_Result ) + ' image substitutions per second' );
     {$EndIf}
     {$IfDef Rotate}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Rotation_Result ) + ' images rotations per second.' );
     {$EndIf}
     {$IfDef Skew}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Skew_Result ) + ' images skews per second.' );
     {$EndIf}
     {$IfDef Expand}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Expand_Result ) + ' image expansions per second' );
     {$EndIf}
      TWriteLn( Trace_File, 'internal to 3d window' );
     {$IfDef Pixels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Pixel_3d_Result ) + ' internal 3d pixels per second.' );
     {$EndIf}
     {$IfDef Lines}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Line_3d_Result ) + ' internal 3d lines per second.' );
     {$EndIf}
     {$IfDef Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Circle_3d_Result ) + ' internal 3d circles per second.' );
     {$EndIf}
     {$IfDef Arcs}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Arc_3d_Result ) + ' internal 3d arcs per second.' );
     {$EndIf}
     {$IfDef Spline}
      TWriteLn( Trace_File, ' Approximately ' + ToStr(  Spline_3d_Result ) + ' internal 3d Bezier Splines per second.' );
     {$EndIf}
     {$IfDef Filled_Circles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr(  Filled_3d_Circle_Result ) +
                            ' internal 3d filled circles per second.' );
     {$EndIf}
     {$IfDef Filled_Rectangles}
      TWriteLn( Trace_File, ' Approximately ' + ToStr(  Filled_3d_Rectangle_Result ) +
                            ' internal 3d filled rectangles per second.' );
     {$EndIf}
     {$IfDef Put}
      TWriteLn( Trace_File, ' Approximately ' + ToStr(  Put_3d_Result ) + ' 3d images inserted per second.' );
     {$EndIf}
     {$EndIf} {Trace}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Program Main.

    Set up the trace file if necessary.
    Test the system.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'Test8.Txt', 'Program starting' );
   {$EndIf}
   { Set the window name }
    Name_Window( 'Test 8bit', 'Test Program' );
   { Setup background screen updating }
{    Direct_Update( False ); }
    Test_System;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


