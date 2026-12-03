(*****************************************************************************

  Sphere Test True Color
    Program version 1.5

  Purpose:
    This program is used to test the abilities of the various PPToolKit
    animation subsystems in a multi-tasking environment.

  Features:
    Performs graphical testing on the systems.

  Limitations:
    Needs minimum of CGA capable video subsystem to operate.

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi and Windows64.
    1.30 - Updated code for Linux.
    1.40 - Various improvments.
    1.41 - Minor tweak for faster performance.
    1.42 - Minor changes.
    1.50 - Updated code for new shading structure.

  Authors:
    Paul Renaud - 2024, 2019-2022, 2016-2017, 2000-2003.

  Dedication:
    In memory of St. Francis.

  Compilers:
    Speed Pascal/2 versions 1.51+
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

Program Sphere_Test_TrueColor( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { These determine the various tests to include }
  {$Define Color}
  {$Define ColorDepth}
  {$Define ColorShadedDepth}
  {$Define ColoredShadedDepth}

  {$Define Bitmapped}
  {$Define BitmapShadedDepth}
  {$Define BitmapColoredShaded}

 { Used for generating additional tracing information. }
  {$UnDef Trace}
  {$Define Trace}

 { Used for generating additional debugging code }
  {$UnDef Debug}
  {$Define noDebug}

 { Set up program to work in GUI if possible }
  {$IfNDef MSDOS}
   {$IfDef VirtualPascal}
    {$Define GUI}
    {&PMType PM}
    {$M 248000}
   {$Else}
    {$IfNDef SpeedPascal}
     {$Define GUI}
     {$AppType GUI}
    {$EndIf} {SP}
   {$EndIf} {VP}
   {$UnDef Debug}
  {$EndIf} {MSDOS}

 { Skip the writing if using GUI }
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Lnx}

 { Don't bother with debug for anything but DOS. }
  {$IfNDef MSDOS}
   {$UnDef Debug}
  {$EndIf}

  Uses
   {$IfDef Trace}
    Trace,
   {$EndIf}
    PPTCrt,
   {$IfNDef SpeedPascal}
    ImgCoreT,
   {$EndIf}
    Time,
    ECodes,
    Threads,
    ImagesT,
    SpheresT,
    ErrorBse,
    CheckCPU;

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
   { Defines the interval to update the screen for special tests. }
    Slip_Amount = 1999;

   { These are defined for the testing system }
    Empty_Test_Amount: LongInt = 1;
    Shift_Amount = 5;

   { Defines the Z-Depth to use }
    Max_Z_Depth = 21000000;

   { Defines the maximum time for a test }
    Max_Time = 15 * 60;

   { This defines the resolution to perform the tests at }
    Use_Resolution = Resolution800x600;  { Resolution7680x4320 }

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
    the beginning of this function. It
    returns true if successful,
    ohterwise false.

***************************************)

  Function Set_Graphics_Mode: Boolean;
    Const
      Title = 'Set_Graphics_Mode';
    Var
      Options: LongInt;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
      Options := 0;
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw  { or GraphicMode_UseFullScreen };
     {$EndIf}
      Okay := Graphic_Mode( Use_Resolution, Options );
     { Set return value }
      Set_Graphics_Mode := Okay;
     {$IfDef Trace}
      TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump Input Queue.

    This function is responsible for
    clearing the keyboard input queue.

***************************************)

  Procedure Dump_Input_Queue;
    Const
      Title = 'Dump_Input_Queue';
    Var
      Data: Char;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     {$IfDef FreePascal}
      While KeyPressed() do  { Free Pascal bug }
     {$Else}
      While KeyPressed do
     {$EndIf}
        Begin
         {$IfDef FreePascal}
          Data := ReadKey();  { Free Pascal bug }
         {$Else}
          Data := ReadKey;
         {$EndIf}
          If Data = #0
            then
              Begin
               {$IfDef FreePascal}
                Data := ReadKey();  { Free Pascal bug }
               {$Else}
                Data := ReadKey;
               {$EndIf}
              End;
        End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Empty.

    This procedure is responsible for
    doing absolutely nothing.

***************************************)

  Procedure Empty( Value1, Value2, Value3: Integer );
    Begin
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Empty test.

    This function is responsible for
    testing the systems speed.

***************************************)

  Function Empty_Test( X_Range, Y_Range: Integer ): LongInt;
    Const
      Title = 'Empty_Test';
    Var
      Image: Pointer;
      Count,
      Time_Data: LongInt;
      Current_Time: Real_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Empty_Test := 0;
      Count := 0;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3d( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Image creation error' );
           {$EndIf}
            Severe_Error_Dialog( 'SPTestT.' + Title + ': Image creation error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     { Clear the image }
      Image_Fill( Image, Yellow );
     { Put image on the screen }
      If not Screen_Set_Image( Image, 0, 0 )
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Screen_Set_Image error' );
           {$EndIf}
            Severe_Error_Dialog( 'SPTestT.' + Title + ': Screen_Set_Image error', Out_Of_Range );
            RunError( Out_Of_Range );
          End;
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Perform empty call }
        Empty( Random( X_Range ), Random( Y_Range ), Random( 256 ) );
        Inc( Count );
      Until Count >= Empty_Test_Amount;
      Current_Time := End_Timer( Time_Data );
     { Dispose of image }
      Image_Dispose( Image );
     { Calculate test result }
      If Current_Time > 0.0
        then
          Empty_Test := Round( Count / Current_Time );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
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

  Function:  Generate color.

    This function returns a random color

***************************************)

  Function Generate_Color: LongInt;
   {$IfDef FreePascal} Inline; {$EndIf}
   {$IfDef VirtualPascal} Inline; {$EndIf}
    Begin
      Generate_Color := Map_Color( Random( 256 ), Random( 256 ), Random( 256 ), Random( 256 ) );
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal colored 3-d globe test.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Colored_3d_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Colored_3d_Globe_Test';
    Var
      Image: Pointer;
      Size,
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf} {Debug}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Colored_3d_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf} {Debug}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Colored_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                               Random( Max_Z_Depth ) + 100.0, Random( Size ), Generate_Color );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Colored_3D_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, Result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal colored 3-d globe test 2.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Colored_3d_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Colored_3d_Globe_Test2';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf} {Debug}
      Current_Time: Real_Type;
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Colored_3d_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf} {Debug}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Colored_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                               Random( Max_Z_Depth ), My_R, Generate_Color );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Colored_3d_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal depth colored 3-d globe test.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Depth_Colored_3d_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Colored_3d_Globe_Test';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf} {Debug}
      Current_Time: Real_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Depth_Colored_3d_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Colored_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                     Random( Max_Z_Depth ) + 100.0, Random( Size ), Generate_Color, White );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Colored_3d_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal colored 3-d globe test 2.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Depth_Colored_3d_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Colored_3d_Globe_Test2';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Depth_Colored_3d_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Colored_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                     Random( Max_Z_Depth ), My_R, Generate_Color, White );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Colored_3d_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Internal depth color shaded 3-d globe test.

    This function returns the amount of spheres per second
    that the system can draw.

***********************************************************)

  Function Internal_Depth_Color_Shaded_3d_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Color_Shaded_3d_Globe_Test';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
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
      Internal_Depth_Color_Shaded_3d_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Color_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                          Random( Max_Z_Depth ) + 100.0, Random( Size ),
                                                          Generate_Color, White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Color_Shaded_3d_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Internal color shaded 3-d globe test 2.

    This function returns the amount of spheres per second
    that the system can draw.

***********************************************************)

  Function Internal_Depth_Color_Shaded_3d_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Color_Shaded_3d_Globe_Test2';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Depth_Color_Shaded_3d_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Color_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                          Random( Max_Z_Depth ), My_R, Generate_Color,
                                                          White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Color_Shaded_3d_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Internal depth colored shaded 3-d globe test.

    This function returns the amount of spheres per second
    that the system can draw.

***********************************************************)

  Function Internal_Depth_Colored_Shaded_3d_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Colored_Shaded_3d_Globe_Test';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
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
      Internal_Depth_Colored_Shaded_3d_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Colored_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                            Random( Max_Z_Depth ) + 100.0, Random( Size ),
                                                            Generate_Color, White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Colored_Shaded_3d_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Internal colored shaded 3-d globe test 2.

    This function returns the amount of spheres per second
    that the system can draw.

***********************************************************)

  Function Internal_Depth_Colored_Shaded_3d_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Depth_Colored_Shaded_3d_Globe_Test2';
    Var
      Image: Pointer;
      Size,
      Count,
      Time_Data,
      My_Result: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      Current_Time: Real_Type;
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Depth_Colored_Shaded_3d_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
      Size := Y_Range div 2;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Colored_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                            Random( Max_Z_Depth ), My_R, Generate_Color,
                                                            White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Depth_Colored_Shaded_3d_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal bitmapped 3-d globe test.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Bitmapped_3d_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Bitmapped_3d_Globe_Test';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Bitmapped_3d_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, Red, Blue );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_3d_Bitmap_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                 Random( Max_Z_Depth ) + 100.0, Random( Size ), Bitmap );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Bitmapped_3d_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal bitmapped 3-d globe test 2.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Bitmapped_3d_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Bitmapped_3d_Globe_Test2';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Bitmapped_3d_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, Blue, Red );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_3d_Bitmap_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                 Random( Max_Z_Depth ), My_R, Bitmap );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Bitmapped_3d_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal shaded bitmap globe test.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Shaded_Bitmap_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Shaded_Bitmap_Globe_Test';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Shaded_Bitmap_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, Light_Green, Light_Blue );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Bitmap_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                           Random( Max_Z_Depth ) + 101.0, Random( Size ),
                                                           Bitmap, White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Shaded_Bitmap_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal shaded bitmap globe test 2.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Shaded_Bitmap_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Shaded_Bitmap_Globe_Test2';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Shaded_Bitmap_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, Light_Blue, Light_Green );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Bitmap_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                           Random( Max_Z_Depth ), My_R, Bitmap,
                                                           White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Shaded_Bitmap_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal color shaded bitmap globe test.

    This function returns the amount of spheres
    per second that the system can draw.

*************************************************)

  Function Internal_Color_Shaded_Bitmap_Globe_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Color_Shaded_Bitmap_Globe_Test';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Color_Shaded_Bitmap_Globe_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, White, Black );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Bitmap_Colored_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                                   Random( Max_Z_Depth ) + 101.0, Random( Size ),
                                                                   Bitmap, White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Color_Shaded_Bitmap_Globe_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***********************************************************

  Function:  Internal color shaded bitmap globe test 2.

    This function returns the amount of spheres per second
    that the system can draw.

***********************************************************)

  Function Internal_Color_Shaded_Bitmap_Globe_Test2( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Internal_Color_Shaded_Bitmap_Globe_Test2';
    Var
      Image,
      Bitmap: Pointer;
      Size,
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
      My_R: Integer;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Internal_Color_Shaded_Bitmap_Globe_Test2 := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Create the underlying window }
      Image := Image_Create_3d( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 10 ) do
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
     { Create and setup the overlaying bitmap }
      My_X_Range := X_Range;
      My_Y_Range := Y_Range;
      Repeat
        Bitmap := Image_Create( My_X_Range, My_Y_Range );
        Dec( My_X_Range );
        Dec( My_Y_Range );
      Until ( Bitmap <> Nil ) or ( My_X_Range < 10 ) or ( My_Y_Range < 10 );
      If Bitmap = Nil
        then
          Begin
            Image_Dispose( Image );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid bitmap' );
           {$EndIf}
            Exit;
          End;
     { Color the bitmap }
      Image_Dither_Horizontal( Bitmap, Black, White );
     { Okay, start the test }
      Okay := True;
      Done := False;
      Count := 0;
      Size := Y_Range div 2;
      Sound( 1000, 500 );
      Time_Data := Start_Timer;
      Repeat
       {$IfDef SpeedPascal}
        My_R := Random( Size );
        My_R := -My_R;            { Virtual Pascal bug: chokes on this line }
       {$Else}
        My_R := -Random( Size );  { Speed Pascal/2 bug: chokes on this line }
       {$EndIf}
       { Draw the sphere }
        My_Result := Image_Draw_Depth_Bitmap_Colored_Shaded_Globe( Image, Random( X_Range ), Random( Y_Range ),
                                                                   Random( Max_Z_Depth ), My_R, Bitmap,
                                                                   White, Default_Shader );
        Inc( Count );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on screen }
              Okay := Screen_Set_Image( Image, 1, 1 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
            End;
      Until ( Count > Limit ) or ( not Okay ) or Done;
     { Test is done, figure out the time used }
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the resources }
      Image_Dispose( Image );
      Image_Dispose( Bitmap );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set the return value }
      Internal_Color_Shaded_Bitmap_Globe_Test2 := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'SpTestT.' + Title + ': Memory check error', 8 );
            RunError( 8 );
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
    Const
      Title = 'Test_System';
    Var
      Limit,
      Start_Time,
      Test_Amount,
      Empty_Result,
      My_Error_Code: LongInt;
     {$IfDef Color}
      Globe_Color_Result,
      Globe_Color_Result2: LongInt;
     {$EndIf}
     {$IfDef Bitmapped}
      Globe_Bitmap_Result,
      Globe_Bitmap_Result2: LongInt;
     {$EndIf}
     {$IfDef ColorDepth}
      Globe_Color_Depth_Result,
      Globe_Color_Depth_Result2: LongInt;
     {$EndIf}
     {$IfDef ColorShadedDepth}
      Globe_Depth_Color_Shaded_Result,
      Globe_Depth_Color_Shaded_Result2: LongInt;
     {$EndIf}
     {$IfDef BitmapShadedDepth}
      Globe_Depth_Bitmap_Shaded_Result,
      Globe_Depth_Bitmap_Shaded_Result2: LongInt;
     {$EndIf}
     {$IfDef ColoredShadedDepth}
      Globe_Depth_Colored_Shaded_Result,
      Globe_Depth_Colored_Shaded_Result2: LongInt;
     {$EndIf}
     {$IfDef BitmapColoredShaded}
      Globe_Depth_Bitmap_Color_Shaded_Result,
      Globe_Depth_Bitmap_Color_Shaded_Result2: LongInt;
     {$EndIf}
      Total_Time: Real_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set the window name }
      Name_Window( 'Sphere Test TrueColor', 'Sphere Test Program' );
     {$IfNDef SkipWrite}
      WriteLn( 'Starting tests, please wait...' );
     {$EndIf} {SkipWrite}
     { Initialize variables }
      Empty_Result := 0;
     { Set up the graphic mode. }
      If Set_Graphics_Mode
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Starting time test' );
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
                        TDoneInt( Trace_File, Title + ': Change_Thread_Priority error', My_Error_Code );
                       {$EndIf}
                        Severe_Error_Dialog( 'SPTestT.' + Title + ': Change_Thread_Priority error', My_Error_Code );
                        RunError( My_Error_Code );
                      End;
                 {$EndIf} {Lnx}
                 {$EndIf} {OS/2}
                End;
           { Give program a change to stabilize }
            Delay( 500 );
           { Perform test }
            Repeat
              Empty_Test_Amount := Empty_Test_Amount * 2;
              Start_Time := Start_Timer;
              Empty_Result := Empty_Test( Maximum_X, Maximum_Y );
              Total_Time := End_Timer( Start_Time );
            Until ( Total_Time > 6 ) or
                   {$IfDef FreePascal}
                    KeyPressed();  { Free Pascal bug }
                   {$Else}
                    KeyPressed;
                   {$EndIf}
            Dump_Input_Queue;
            Limit := Empty_Result;
            If Limit < 1000
              then
                Limit := 1000;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Finished time test' );
           {$EndIf}
            Test_Amount := Limit shr Shift_Amount;
           {$IfDef Color}
            Screen_Clear;
            Globe_Color_Result := Internal_Colored_3d_Globe_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Globe_Color_Result2 := Internal_Colored_3d_Globe_Test2( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf} {Color}
           {$IfDef ColorDepth}
            Screen_Clear;
            Globe_Color_Depth_Result := Internal_Depth_Colored_3d_Globe_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Globe_Color_Depth_Result2 := Internal_Depth_Colored_3d_Globe_Test2( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf} {ColorDepth}
           {$IfDef ColorShadedDepth}
            Screen_Clear;
            Globe_Depth_Color_Shaded_Result := Internal_Depth_Color_Shaded_3d_Globe_Test( Maximum_X, Maximum_Y,
                                                                                          Test_Amount );
            Screen_Clear;
            Globe_Depth_Color_Shaded_Result2 := Internal_Depth_Color_Shaded_3d_Globe_Test2( Maximum_X, Maximum_Y,
                                                                                            Test_Amount );
           {$EndIf} {ColorShadedDepth}
           {$IfDef ColoredShadedDepth}
            Screen_Clear;
            Globe_Depth_Colored_Shaded_Result := Internal_Depth_Colored_Shaded_3d_Globe_Test( Maximum_X, Maximum_Y,
                                                                                              Test_Amount );
            Screen_Clear;
            Globe_Depth_Colored_Shaded_Result2 := Internal_Depth_Colored_Shaded_3d_Globe_Test2( Maximum_X, Maximum_Y,
                                                                                                Test_Amount );
           {$EndIf} {ColoredShadedDepth}
           {$IfDef Bitmapped}
            Screen_Clear;
            Globe_Bitmap_Result := Internal_Bitmapped_3d_Globe_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Globe_Bitmap_Result2 := Internal_Bitmapped_3d_Globe_Test2( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf} {Bitmapped}
           {$IfDef BitmapShadedDepth}
            Screen_Clear;
            Globe_Depth_Bitmap_Shaded_Result := Internal_Shaded_Bitmap_Globe_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Globe_Depth_Bitmap_Shaded_Result2 := Internal_Shaded_Bitmap_Globe_Test2( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf} {BitmapShadedDepth}
           {$IfDef BitmapColoredShaded}
            Screen_Clear;
            Globe_Depth_Bitmap_Color_Shaded_Result := Internal_Color_Shaded_Bitmap_Globe_Test( Maximum_X, Maximum_Y,
                                                                                               Test_Amount );
            Screen_Clear;
            Globe_Depth_Bitmap_Color_Shaded_Result2 := Internal_Color_Shaded_Bitmap_Globe_Test2( Maximum_X, Maximum_Y,
                                                                                                 Test_Amount );
           {$EndIf} {BitmapColoredShaded}
            Restore_Mode;
            Sound( 1000, 500 );
           {$IfNDef SkipWrite}
            WriteLn( 'Testing of window system complete' );
            WriteLn( 'The system calls empty routines at approximately ', Empty_Result, ' calls per second.' );
            WriteLn( 'Direct to screen' );
           {$IfDef Color}
            WriteLn( ' Approximately ', Globe_Color_Result, ' colored globes per second.' );
            WriteLn( ' Approximately ', Globe_Color_Result2, ' colored globes per second.' );
           {$EndIf} {Color}
           {$IfDef ColorDepth}
            WriteLn( ' Approximately ', Globe_Color_Depth_Result, ' depth colored globes per second.' );
            WriteLn( ' Approximately ', Globe_Color_Depth_Result2, ' depth colored globes per second.' );
           {$EndIf} {ColorDepth}
           {$IfDef ColorShadedDepth}
            WriteLn( ' Approximately ', Globe_Depth_Color_Shaded_Result, ' depth color shaded globes per second.' );
            WriteLn( ' Approximately ', Globe_Depth_Color_Shaded_Result2, ' depth color shaded globes per second.' );
           {$EndIf} {ColorShadedDepth}
           {$IfDef ColoredShadedDepth}
            WriteLn( ' Approximately ', Globe_Depth_Colored_Shaded_Result, ' depth colored shaded globes per second.' );
            WriteLn( ' Approximately ', Globe_Depth_Colored_Shaded_Result2, ' depth colored shaded globes per second.' );
           {$EndIf} {ColoredShadedDepth}
           {$IfDef Bitmapped}
            WriteLn( ' Approximately ', Globe_Bitmap_Result, ' bitmapped globes per second.' );
            WriteLn( ' Approximately ', Globe_Bitmap_Result2, ' bitmapped globes per second.' );
           {$EndIf} {Bitmapped}
           {$IfDef BitmapShadedDepth}
            WriteLn( ' Approximately ', Globe_Depth_Bitmap_Shaded_Result, ' shaded bitmap globes per second.' );
            WriteLn( ' Approximately ', Globe_Depth_Bitmap_Shaded_Result2, ' shaded bitmap globes per second.' );
           {$EndIf} {BitmapShadedDepth}
           {$IfDef BitmapColoredShaded}
            WriteLn( ' Approximately ', Globe_Depth_Bitmap_Color_Shaded_Result, ' shaded bitmap globes per second.' );
            WriteLn( ' Approximately ', Globe_Depth_Bitmap_Color_Shaded_Result2, ' shaded bitmap globes per second.' );
           {$EndIf} {BitmapColoredShaded}
           {$IfNDef Linux}
            WriteLn( 'Please press ENTER to exit' );
            ReadLn;
           {$EndIf} {Lnx}
           {$EndIf} {SkipWrite}
           {$IfDef Trace}
           {$IfDef Color}
            TWriteLnInt( Trace_File, 'Colored Globes per second is ', Globe_Color_Result );
            TWriteLnInt( Trace_File, 'Colored Globes per second is ', Globe_Color_Result2 );
           {$EndIf}
           {$IfDef ColorDepth}
            TWriteLnInt( Trace_File, 'Depth Colored Globes per second is ', Globe_Color_Depth_Result );
            TWriteLnInt( Trace_File, 'Depth Colored Globes per second is ', Globe_Color_Depth_Result2 );
           {$EndIf}
           {$IfDef ColorShadedDepth}
            TWriteLnInt( Trace_File, 'Depth Color Shaded Globes per second is ', Globe_Depth_Color_Shaded_Result );
            TWriteLnInt( Trace_File, 'Depth Color Shaded Globes per second is ', Globe_Depth_Color_Shaded_Result2 );
           {$EndIf}
           {$IfDef ColoredShadedDepth}
            TWriteLnInt( Trace_File, 'Depth Colored Shaded Globes per second is ', Globe_Depth_Colored_Shaded_Result );
            TWriteLnInt( Trace_File, 'Depth Colored Shaded Globes per second is ', Globe_Depth_Colored_Shaded_Result2 );
           {$EndIf}
           {$IfDef Bitmapped}
            TWriteLnInt( Trace_File, 'Bitmapped Globes per second is ', Globe_Bitmap_Result );
            TWriteLnInt( Trace_File, 'Bitmapped Globes per second is ', Globe_Bitmap_Result2 );
           {$EndIf}
           {$IfDef BitmapShadedDepth}
            TWriteLnInt( Trace_File, 'Shaded Bitmapped Globes per second is ', Globe_Depth_Bitmap_Shaded_Result );
            TWriteLnInt( Trace_File, 'Shaded Bitmapped Globes per second is ', Globe_Depth_Bitmap_Shaded_Result2 );
           {$EndIf}
           {$IfDef BitmapColoredShaded}
            TWriteLnInt( Trace_File, 'Shaded Colored Bitmapped Globes per second is ',
                         Globe_Depth_Bitmap_Color_Shaded_Result );
            TWriteLnInt( Trace_File, 'Shaded Colored Bitmapped Globes per second is ',
                         Globe_Depth_Bitmap_Color_Shaded_Result2 );
           {$EndIf}
            TWriteLn( Trace_File, Title + ': done with tests' );
           {$EndIf} {Trace}
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Graphic mode unsupported' );
           {$EndIf}
           {$IfDef SkipWrite}
            Error_Dialog( 'Graphic mode unsupported', 1 );
           {$Else}
            WriteLn( 'Graphic mode unsupported' );
           {$EndIf} {SkipWrite}
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Program Main.

    Set up the trace file if necessary.
    Do the tests.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'SpTestT.Txt', 'Program starting' );
   {$EndIf}
    Test_System;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


