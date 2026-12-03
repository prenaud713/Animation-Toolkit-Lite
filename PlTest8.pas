(*****************************************************************************

  Panel Test 8
    Program version 1.54

  Purpose:
    This program is used to test the abilities of the panel unit of PPToolKit
    animation subsystems in a multi-tasking environment.

  Features:
    Performs graphical testing on the systems.

  Limitations:
    Needs minimum of CGA capable video subsystem to operate.

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit.
    1.30 - Updated code for Delphi and Windows64.
    1.40 - Updated code for Linux.
    1.50 - Various minor improvements.
    1.51 - Minor updates for Turbo Pascal.
    1.52 - Minor tweaks.
    1.53 - Minor changes
    1.54 - Tweaks for the Turbo Pascal compiler.

  Notes:
    To compile with Turbo Pascal try a command line compile...
      tpc PlTest8 /M /L

  Authors:
    Paul Renaud - 2018-2025, 2015-2016, 2002-2003, 1999, 1996-1997, 1992.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.0+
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

Program Panel_Test_8( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { These determine the various tests to include }
  {$Define ColorPanels}
  {$Define ShadedPanels}
  {$Define GouraudPanels}

  {$Define TexturePanels}
  {$Define TextureShadedPanels}
  {$Define TextureGouraudPanels}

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
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf}
   {$IfDef GUI}
    {&PMType PM}
   {$Else}
    {&PMType NoVIO}
   {$EndIf} {GUI}
   {$UnDef Debug} { Virtual Pascal has internal memory leaks }
   {$M 64000 }
   {$J+}          { Make constants writeable }
  {$EndIf} {VP}
  {$IfDef FreePascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Free Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf}
   {$IfDef GUI}
    {$AppType GUI}
   {$Else}
    {$AppType Console}
   {$EndIf} {GUI}
  {$EndIf} {FP}
  {$IfDef Delphi}
   {$Define GUI}
   {$AppType GUI}
  {$EndIf} {D}
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Lnx}

 { Don't bother looking for memory leaks with Windows }
  {$IfDef WindowsAll}
   {$UnDef Debug}
  {$EndIf} {Windows}
 { Don't bother looking for memory leaks with Linux }
  {$IfDef Linux}
   {$UnDef Debug}
  {$EndIf} {Lnx}

 { Set the DOS requirements }
  {$IfDef TurboPascal}
   {$N+,E+}                  { Use Numeric co-processor or emulation }
   {$Define OverLay}         { Overlay units to increase available memory }
   {$R-}                     { Turn off range checking }
   {$M 65520,128000,655360}  { Set stack and required heap sizes }
  {$Else}
   {$R+}
  {$EndIf} {TP}

  Uses
   {$IfDef Overlay}
    Over,  { This unit must be loaded first or program will crash }
   {$EndIf}
    CheckCPU,
    ECodes,
    ErrorBse,
    Images8,
    MiscBase,
    Panels8,
    PPTCrt,
   {$IfDef Trace}
    StrngUtl,
    Trace,
   {$EndIf}
    Threads,
    Time;

   {$IfDef Overlay}
    {$O CGALow8}
    {$O CheckCPU}
    {$O EGALow8}
    {$O ErrorBse}
    {$O FastMath}
    {$O ImgBase}
    {$O ImgBase8}
    {$O ImgCore8}
    {$O ImgDef8}
    {$O ImgSprt8}
    {$O MemLock}
    {$O MiscBase}
    {$O Palette8}
    {$O Panels8}
    {$O Pixels8}
    {$O PnlClr8}
    {$O PnlCore}
    {$O PnlSort}
    {$O PnlTxt8}
    {$O PPTCrt}
    {$O ScrnBse8}
    {$O ScrnHld8}
    {$O Semaphor}
    {$O Shades8}
    {$O Threads}
    {$O Time}
    {$O TName}
    {$O VESA8}
    {$O VGALow8}
    {$O WrkCore8}
    {$O WrkCoreC}
   {$EndIf}

  Const
   { Defines the interval to update the screen for special tests. }
    Slip_Amount = 2999;

   { These are defined for the testing system }
    Empty_Test_Amount: LongInt = 1;
    Shift_Amount = 4;

   { Defines the maximum time for a test }
    Max_Time = 15 * 60;

  Type
   { Defines an array of long Integers }
    IntArray6 = packed Array[ 0 .. 5 ] of LongInt;

   { Defines an array of bytes }
    ByteArray6 = packed Array[ 0 .. 5 ] of Byte;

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
    returns true if successful, other-
    wise false.

***************************************)

  Function Set_Graphics_Mode: Boolean;
    Const
      title = 'Set_Graphic_Mode';
    Var
      Options: LongInt;
      Color_Value: Graph_Colors_Range;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw {or GraphicMode_UseFullScreen};
     {$Else}
      Options := 0;
     {$EndIf}
     { possible values are Low_Colors, Medium_Colors, High_Colors, VESA_Colors }
     {$IfDef MSDOS}
      Color_Value := High_Colors;
     {$Else}
      Color_Value := VESA_Colors;
     {$EndIf}
      Repeat
        Okay := Graphic_Mode( Color_Value, Options );
        If not Okay
          then
            Dec( Color_Value );
      Until Okay or ( Color_Value < Low_Colors );
     { Set the return value }
      Set_Graphics_Mode := Okay;
     {$IfDef Trace}
      TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump Input Queue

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

  Procedure Empty( Value1, Value2, Value3: Integer ); Far;
    Begin
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Empty test.

    This function is responsible for
    testing the system.  It returns the
    calls per second.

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
     { Set default return value }
      Empty_Test := 0;
     { Create and display the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Image creation error' );
           {$EndIf}
            Severe_Error_Dialog( 'PlTest8.' + Title + ': Image creation error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     { Fill the image with color }
      Image_Fill( Image, Yellow );
     { Draw the image on the screen }
      If not Screen_Set_Image( Image, 0, 0 )
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Screen_Set_Image error' );
           {$EndIf}
            Severe_Error_Dialog( 'PlTest8.' + Title + ': Screen_Set_Image error', Invalid_Structure );
            RunError( Invalid_Structure );
          End;
     { Repeatedly perform procedure calls }
      Count := 0;
      Time_Data := Start_Timer;
      Repeat
        Empty( Random( X_Range ), Random( Y_Range ), Random( 256 ) );
        Inc( Count );
      Until Count >= Empty_Test_Amount;
     { Calculate time for the test }
      Current_Time := End_Timer( Time_Data );
      Image_Dispose( Image );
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

  Function:  Panel 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Panel_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, invalid image' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with color }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
          End;
       { Draw the panel }
        Draw_Color_Panel_3D( Image, X_Values, Y_Values, Z_Values, Random( 5 ), Random( 255 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Depth panel 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Depth_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Panel_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Depth_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exitign, Image is nil' );
           {$EndIf}
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { generate panel location }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
          End;
       { Draw the panel }
        Draw_Color_Panel_3D_Depth( Image, X_Values, Y_Values, Z_Values, Random( 5 ), Random( 255 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the panel on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test result }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Gouraud_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Gouraud_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      S_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Gouraud_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            S_Values[ Count2 ] := Random( 255 );
          End;
       { Draw the panel }
        Draw_Gouraud_Panel_3D( Image, X_Values, Y_Values, Z_Values, S_Values, Random( 5 ), Random( 255 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title +'--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Gouraud_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Depth Gouraud 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Depth_Gouraud_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Gouraud_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      S_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Depth_Gouraud_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates for panel }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            S_Values[ Count2 ] := Random( 255 );
          End;
       { Draw the panel }
        Draw_Gouraud_Panel_3D_Depth( Image, X_Values, Y_Values, Z_Values, S_Values, Random( 5 ), Random( 255 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Gouraud_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Color gouraud 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Color_Gouraud_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Color_Gouraud_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      Red_Values,
      Blue_Values,
      Green_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return value }
      Color_Gouraud_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image is nil' );
           {$EndIf}
            Color_Gouraud_3D_Test := Out_Of_Memory;
            Exit;
          End;
     { Clear the image }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates for the panel }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            Red_Values[ Count2 ] := Random( 255 );
            Blue_Values[ Count2 ] := Random( 255 );
            Green_Values[ Count2 ] := Random( 255 );
          End;
       { Draw the panel }
        Draw_Gouraud_Color_Panel_3D( Image, X_Values, Y_Values, Z_Values, Red_Values, Blue_Values, Green_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Color_Gouraud_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth color gouraud 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Depth_Color_Gouraud_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Color_Gouraud_3D_Test';
    Var
      Image: Pointer;
      Count,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values: IntArray6;
      Current_Time: Real_Type;
      Red_Values,
      Blue_Values,
      Green_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Depth_Color_Gouraud_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image := Image_Create_3D( X_Range, Y_Range );
      While ( Image = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with color }
      Image_Fill( Image, White );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Calculate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            Red_Values[ Count2 ] := Random( 255 );
            Blue_Values[ Count2 ] := Random( 255 );
            Green_Values[ Count2 ] := Random( 255 );
          End;
       { Draw the panel }
        Draw_Gouraud_Color_Panel_3D_Depth( Image, X_Values, Y_Values, Z_Values, Red_Values,
                                           Blue_Values, Green_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Set the image on the screen }
              Okay := Screen_Set_Image( Image, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the image }
      Image_Dispose( Image );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Color_Gouraud_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Texture panel 3-D test.

    This function returns the amount of
    panels that the graphical sub-system
    can draw per second.

***************************************)

  Function Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( White );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Clear image }
      Image_Fill( Image1, White );
     { Initialize data for the texture }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the texture image }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Fill texture with color }
      Image_Dither_Ellipse( Image2, Red, Blue, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates for panel }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Draw the panel }
        Draw_Texture_Panel_3D( Image1, Image2, X_Values, Y_Values, Z_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on the screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth texture panel 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Depth_Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Depth_Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( Gray );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with color }
      Image_Fill( Image1, Gray );
     { Initialize data for the texture }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the texture }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Color the texture }
      Image_Dither_Ellipse( Image2, Light_Red, Light_Green, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates for panel }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Put panel on the screen }
        Draw_Texture_Panel_3D_Depth( Image1, Image2, X_Values, Y_Values, Z_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put image on the screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Shaded texture panel 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Shaded_Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Shaded_Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      S_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Shaded_Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( Gray );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with color }
      Image_Fill( Image1, Gray );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlying window }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Paint the panel }
      Image_Dither_Ellipse( Image2, Yellow, Blue, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Calcuate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            S_Values[ Count2 ] := Random( 255 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Draw the panel }
        Draw_Shaded_Texture_Panel_3D( Image1, Image2, X_Values, Y_Values, Z_Values,
                                      S_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on the screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Shaded_Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth shaded texture panel 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Depth_Shaded_Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Shaded_Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      S_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Depth_Shaded_Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( Gray );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill image with color }
      Image_Fill( Image1, Gray );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlying window }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Paint the image }
      Image_Dither_Ellipse( Image2, Light_Red, Light_Blue, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate coordinates for the panel }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            S_Values[ Count2 ] := Random( 255 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Draw the panel }
        Draw_Shaded_Texture_Panel_3D_Depth( Image1, Image2, X_Values, Y_Values, Z_Values,
                                            S_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on the screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate the test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Shaded_Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth colored texture panel 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Colored_Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Colored_Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      R_Values,
      B_Values,
      G_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set the default return code }
      Colored_Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( Gray );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill the image with color }
      Image_Fill( Image1, Gray );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlying window }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Paint the image }
      Image_Dither_Ellipse( Image2, Light_Magenta, Light_Cyan, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            R_Values[ Count2 ] := Random( 255 );
            B_Values[ Count2 ] := Random( 255 );
            G_Values[ Count2 ] := Random( 255 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Draw the panel }
        Draw_Colored_Texture_Panel_3D( Image1, Image2, X_Values, Y_Values, Z_Values, R_Values,
                                       B_Values, G_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Colored_Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_Memory );
            RunError( Out_Of_Memory );
          End;
     {$EndIf} {Debug}
     {$IfDef Trace}
      TWriteLnReal( Trace_File, Title + ': Time: ', Current_Time );
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth colored texture panel 3-D test.

    This function returns the amount of panels
    that the graphical subsystem can draw per
    second.

*************************************************)

  Function Depth_Colored_Texture_Panel_3D_Test( X_Range, Y_Range: Integer; Limit: LongInt ): LongInt;
    Const
      Title = 'Depth_Colored_Texture_Panel_3D_Test';
    Var
      Image1,
      Image2: Pointer;
      Count,
      X_Hold,
      Y_Hold,
      My_Result,
      Time_Data: LongInt;
     {$IfDef Debug}
      Start_Memory,
      Finish_Memory: LongInt;
     {$EndIf}
      X_Values,
      Y_Values,
      Z_Values,
      I_Values,
      J_Values: IntArray6;
      Current_Time: Real_Type;
      R_Values,
      B_Values,
      G_Values: ByteArray6;
      Count2: Word_Type;
      Okay,
      Done: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     { Set default return code }
      Depth_Colored_Texture_Panel_3D_Test := 0;
     {$IfDef Debug}
      Start_Memory := MemAvail;
     {$EndIf}
     { Initialize variables }
      My_Result := 0;
      Okay := True;
      Done := False;
      Generate_Shade_Table( Gray );
     { Create the underlying window }
      Image1 := Image_Create_3D( X_Range, Y_Range );
      While ( Image1 = Nil ) and ( X_Range > 4 ) do
        Begin
          Dec( X_Range );
          Dec( Y_Range );
          Image1 := Image_Create_3D( X_Range, Y_Range );
        End;
      If Image1 = Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image1 is nil' );
           {$EndIf}
            Exit;
          End;
     { Fill image with color }
      Image_Fill( Image1, Gray );
     { Initialize data for the small image }
      Y_Hold := Y_Range div 2;
      X_Hold := X_Range div 2;
     { Create and initialize the overlying window }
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
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, Image2 is nil' );
           {$EndIf}
            Image_Dispose( Image1 );
            Exit;
          End;
     { Color the image }
      Image_Dither_Ellipse( Image2, Grey, White, 0, 0 );
      Count := 0;
      Sound( 1000, 500 );
     { Start the test }
      Time_Data := Start_Timer;
      Repeat
       { Generate panel coordinates }
        For Count2 := 0 to 5 do
          Begin
            X_Values[ Count2 ] := Generate( X_Range, 40 );
            Y_Values[ Count2 ] := Generate( Y_Range, 40 );
            Z_Values[ Count2 ] := Random( 32000 );
            R_Values[ Count2 ] := Random( 255 );
            B_Values[ Count2 ] := Random( 255 );
            G_Values[ Count2 ] := Random( 255 );
            I_Values[ Count2 ] := 0;
            J_Values[ Count2 ] := 0;
          End;
        I_Values[ 1 ] := Pred( X_Hold );
        I_Values[ 2 ] := Pred( X_Hold );
        J_Values[ 2 ] := Pred( Y_Hold );
        J_Values[ 3 ] := Pred( Y_Hold );
       { Draw the panel }
        Draw_Colored_Texture_Panel_3D_Depth( Image1, Image2, X_Values, Y_Values, Z_Values, R_Values,
                                             B_Values, G_Values, I_Values, J_Values, Random( 5 ) );
        If ( Count mod Slip_Amount ) = 0
          then
            Begin
             { Put the image on screen }
              Okay := Screen_Set_Image( Image1, 0, 0 );
             { Get the current seconds }
              Current_Time := End_Timer( Time_Data );
             { Determine if done }
              Done := ( Current_Time > Max_Time ) or
                     {$IfDef FreePascal}
                      KeyPressed();  { Free Pascal bug }
                     {$Else}
                      KeyPressed;
                     {$EndIf}
             {$IfDef Trace}
              If Done
                then
                  TWriteLn( Trace_File, Title + '--- Key pressed for exit' );
             {$EndIf}
            End;
        Inc( Count );
      Until ( Count > Limit ) or ( not Okay ) or Done;
      Current_Time := End_Timer( Time_Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + '--- Test complete' );
     {$EndIf}
     { Dispose of the images }
      Image_Dispose( Image1 );
      Image_Dispose( Image2 );
      Dump_Input_Queue;
     { Calculate test results }
      If Current_Time > 0.0
        then
          My_Result := Round( Count / Current_Time );
     { Set return value }
      Depth_Colored_Texture_Panel_3D_Test := My_Result;
     {$IfDef Debug}
      Finish_Memory := MemAvail;
      If Start_Memory <> Finish_Memory
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Memory check error' );
           {$EndIf}
            Severe_Error_Dialog( 'PLText8.' + Title + ': Memory check error', Out_Of_MEmory );
            RunError( Out_Of_Memory );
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
      Current_Time,
      Test_Amount,
      Empty_Result,
      My_Error_Code,
      Panel_3D_Result,
      Gouraud_3D_Result,
      Depth_Panel_3D_Result,
      Depth_Gouraud_3D_Result,
      Texture_Panel_3D_Result,
      Color_Gouraud_3D_Result,
      Depth_Color_Gouraud_3D_Result,
      Depth_Texture_Panel_3D_Result,
      Shaded_Texture_Panel_3D_Result,
      Colored_Texture_Panel_3D_Result,
      Depth_Shaded_Texture_Panel_3D_Result,
      Depth_Colored_Texture_Panel_3D_Result: LongInt;
      Total_Time: Real_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     {$IfNDef SkipWrite}
      WriteLn( 'Starting tests, please wait...' );
     {$EndIf}
     { Initialize variables }
      Empty_Result := 0;
      Panel_3D_Result := 0;
      Gouraud_3D_Result := 0;
      Depth_Panel_3D_Result := 0;
      Depth_Gouraud_3D_Result := 0;
      Texture_Panel_3D_Result := 0;
      Color_Gouraud_3D_Result := 0;
      Depth_Texture_Panel_3D_Result := 0;
      Depth_Color_Gouraud_3D_Result := 0;
      Shaded_Texture_Panel_3D_Result := 0;
      Colored_Texture_Panel_3D_Result := 0;
      Depth_Shaded_Texture_Panel_3D_Result := 0;
      Depth_Colored_Texture_Panel_3D_Result := 0;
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
                        TWriteLnInt( Trace_File, Title + ': Change_Thread_Priority error', My_Error_Code );
                       {$EndIf}
                        Severe_Error_Dialog( 'PLTest8.' + Title + ': Change_Thread_Priority error', My_Error_Code );
                        RunError( My_Error_Code );
                      End;
                 {$EndIf} {Linux}
                 {$EndIf} {OS/2}
                End;
           { Give program a chance to stabilize }
            Delay( 2000 );
           { Perform empty test a few times to get sense of speed }
            Repeat
              Empty_Test_Amount := Empty_Test_Amount * 2;
              Current_Time := Start_Timer;
              Empty_Result := Empty_Test( Maximum_X, Maximum_Y );
              Total_Time := End_Timer( Current_Time );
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
           { Start various tests }
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Finished time test' );
           {$EndIf}
            Test_Amount := Limit shr Shift_Amount;
           {$IfDef ColorPanels}
            Screen_Clear;
            Panel_3D_Result := Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Panel_3D_Result := Depth_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           {$IfDef ShadedPanels}
            Screen_Clear;
            Gouraud_3D_Result := Gouraud_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Gouraud_3D_Result := Depth_Gouraud_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           {$IfDef GouraudPanels}
            Screen_Clear;
            Color_Gouraud_3D_Result := Color_Gouraud_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Color_Gouraud_3D_Result := Depth_Color_Gouraud_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           {$IfDef TexturePanels}
            Screen_Clear;
            Texture_Panel_3D_Result := Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Texture_Panel_3D_Result := Depth_Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           {$IfDef TextureShadedPanels}
            Screen_Clear;
            Shaded_Texture_Panel_3D_Result := Shaded_Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Shaded_Texture_Panel_3D_Result := Depth_Shaded_Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           {$IfDef TextureGouraudPanels}
            Screen_Clear;
            Colored_Texture_Panel_3D_Result := Colored_Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
            Screen_Clear;
            Depth_Colored_Texture_Panel_3D_Result := Depth_Colored_Texture_Panel_3D_Test( Maximum_X, Maximum_Y, Test_Amount );
           {$EndIf}
           { Restore text mode }
            Restore_Mode;
            Sound( 1000, 500 );
           { Write test results }
           {$IfNDef SkipWrite}
            WriteLn( 'Testing of window system complete' );
            WriteLn( 'The system calls empty routines at approximately ', Empty_Result, ' calls per second.' );
            WriteLn( 'Direct to screen' );
           {$IfDef ColorPanels}
            WriteLn( ' Approximately ', Panel_3D_Result, ' 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Panel_3D_Result, ' depth shaded 3-D panels per second' );
           {$EndIf}
           {$IfDef ShadedPanels}
            WriteLn( ' Approximately ', Gouraud_3D_Result, ' Gouraud shaded 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Gouraud_3D_Result, ' Gouraud depth shaded 3-D panels per second' );
           {$EndIf}
           {$IfDef GouraudPanels}
            WriteLn( ' Approximately ', Color_Gouraud_3D_Result, ' Gouraud colored 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Color_Gouraud_3D_Result, ' Gouraud depth shaded colored 3-D panels per second' );
           {$EndIf}
           {$IfDef TexturePanels}
            WriteLn( ' Approximately ', Texture_Panel_3D_Result, ' textured 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Texture_Panel_3D_Result, ' depth textured 3-D panels per second' );
           {$EndIf}
           {$IfDef TextureShadedPanels}
            WriteLn( ' Approximately ', Shaded_Texture_Panel_3D_Result, ' shaded Textured 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Shaded_Texture_Panel_3D_Result, ' Depth shaded Textured 3-D panels per second' );
           {$EndIf}
           {$IfDef TextureGouraudPanels}
            WriteLn( ' Approximately ', Colored_Texture_Panel_3D_Result,' Colored textured 3-D panels per second' );
            WriteLn( ' Approximately ', Depth_Colored_Texture_Panel_3D_Result,
                     ' Depth colored textured 3-D panels per second' );
           {$EndIf}
           {$IfNDef Linux}
            WriteLn( 'Please press ENTER to exit' );
            ReadLn;
           {$EndIf} {Linux}
           {$EndIf} {SkipWrite}
          End
        else
          Begin
           {$IfNDef SkipWrite}
            WriteLn( 'Graphic mode unsupported' );
           {$EndIf}
            Error_Dialog( 'Graphic mode unsupported ', 1 );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Graphic mode unsupported' );
           {$EndIf}
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' finished, results are...' );
      TWriteLn( Trace_File, 'The system calls empty routines at approximately ' +
                ToStr( Empty_Result ) + ' calls per second.' );
      TWriteLn( Trace_File, 'Direct to screen' );
     {$IfDef ColorPanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Panel_3D_Result ) + ' 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Panel_3D_Result ) + ' depth shaded 3-D panels per second' );
     {$EndIf}
     {$IfDef ShadedPanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Gouraud_3D_Result ) + ' Gouraud shaded 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Gouraud_3D_Result ) +
                ' Gouraud depth shaded 3-D panels per second' );
     {$EndIf}
     {$IfDef GouraudPanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Color_Gouraud_3D_Result ) + ' Gouraud colored 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Color_Gouraud_3D_Result ) +
                ' Gouraud depth shaded colored 3-D panels per second' );
     {$EndIf}
     {$IfDef TexturePanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Texture_Panel_3D_Result ) + ' textured 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Texture_Panel_3D_Result ) +
                ' depth textured 3-D panels per second' );
     {$EndIf}
     {$IfDef TextureShadedPanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Shaded_Texture_Panel_3D_Result ) +
                ' shaded Textured 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Shaded_Texture_Panel_3D_Result ) +
                ' Depth shaded Textured 3-D panels per second' );
     {$EndIf}
     {$IfDef TextureGouraudPanels}
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Colored_Texture_Panel_3D_Result ) +
                ' Colored textured 3-D panels per second' );
      TWriteLn( Trace_File, ' Approximately ' + ToStr( Depth_Colored_Texture_Panel_3D_Result ) +
                ' Depth colored textured 3-D panels per second' );
     {$EndIf} {TextureGouraudPanels}
     {$EndIf} {Trace}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Main program.

    Set up the trace file if necessary.
    Start the background threads.
    Test the system.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PLTest8.Txt', 'Program starting' );
   {$EndIf}
   { Set the window name }
    Name_Window( 'Panel Test 8bit', 'Panel Test Program' );
   { Start background threads }
    Start_Background_Panel_Threads;
   { Do the tests }
    Test_System;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


