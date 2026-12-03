(*****************************************************************************

  VESA TrueColor
    Unit version 3.36

  This unit is designed to allow direct minupulation of regions of the
    graphic screen for use with Images, animation and such.

  How it works:
    This unit relies directly on several other units to operate.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.
    This unit can handle various resolutions.

  Features:
    Screen images are stored as arrays, one array element devoted to each
    pixel.  Although this takes up more space and decreases memory efficiency,
    the advantage is faster data minipulation and extensive support for many
    different colors at the same time.
    All colors are supported in all images plus a transparent color.
    Extensive use of assembly code for maximum speed.
    Can works directly with graphic screen hardware for maximum speed.

  Limitations:
    As some of this unit is written in assembler, normal pascal
      programming is limited.
    The OS/2 fullscreen support was never finished, This code does work
      with OS/2's presentation manager through the DIVE system.

  Warning!
    Debugging and altering of assembly code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - Original duplicated in part from VESA unit.
    1.10 - Altered code to control call sequence and ensure graphic mode
           reset before changing resolutions.
    1.20 - Altered code to support alpha channels.
    1.30 - Altered code to eliminate memory errors.
    1.40 - Added wait state to make more reliable on faster machines.
    2.00 - Updated windows portion to support DirectDraw
    2.10 - Updated code to support Free Pascal compiler.
    3.00 - Updated code to use Trace and other enhancements.
    3.10 - Updated code to either bypass DirectDraw in Windows if the
           requested screen size exceeds the physical one or to override
           the sizes.
    3.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    3.20 - Updated code for Linux.
    3.21 - Updated code for tracing.
    3.22 - Altered internal code to improve performance.
    3.23 - Updated code to work with DirectDraw windows 64.
    3.24 - Updated 64 bit code for faster performance.
    3.25 - Various code improvements.
    3.26 - Minor assembler alterations for speed.
    3.30 - Alteraions to improve performance and added Arm32 assembler code.
    3.31 - Minor adjustments to increase speed.
    3.32 - revised AMD-64 bit code for faster performance.
    3.33 - Optimized Arm 64-bit assembler code.
    3.34 - Optimized Intel assembler code.
    3.35 - Optimized AMD 64-bit assembler code.
    3.36 - More enhancements.

  Authors:
    Paul Renaud - 2015-2025, 2003-2000, 1997, 1996, 1992.

  Dedication
    To my cousin Shelley.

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

Unit VESATrue;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgCoreT;

    Const
     { Defines available colors to be used with the system }
      VESA_Red: Image_Element = ( Blue: 0; Green: 0; Red: 170; Alpha: 255 );
      VESA_Blue: Image_Element = ( Blue: 170; Green: 0; Red: 0; Alpha: 255 );
      VESA_Cyan: Image_Element = ( Blue: 170; Green: 170; Red: 0; Alpha: 255 );
      VESA_Grey: Image_Element = ( Blue: 85; Green: 85; Red: 85; Alpha: 255 );
      VESA_Clear: Image_Element = ( Blue: 0; Green: 0; Red: 0; Alpha: 0 );
      VESA_Black: Image_Element = ( Blue: 0; Green: 0; Red: 0; Alpha: 255 );
      VESA_Green: Image_Element = ( Blue: 0; Green: 170; Red: 0; Alpha: 255 );
      VESA_Brown: Image_Element = ( Blue: 0; Green: 85; Red: 170; Alpha: 255 );
      VESA_White: Image_Element = ( Blue: 255; Green: 255; Red: 255; Alpha: 255 );
      VESA_Yellow: Image_Element = ( Blue: 85; Green: 255; Red: 255; Alpha: 255 );
      VESA_Orange: Image_Element = ( Blue: 0; Green: 85; Red: 170; Alpha: 255 );
      VESA_Magenta: Image_Element = ( Blue: 170; Green: 0; Red: 170; Alpha: 255 );
      VESA_Light_Red: Image_Element = ( Blue: 85; Green: 85; Red: 255; Alpha: 255 );
      VESA_Dark_Grey: Image_Element = ( Blue: 85; Green: 85; Red: 85; Alpha: 255 );
      VESA_Light_Cyan: Image_Element = ( Blue: 255; Green: 255; Red: 85; Alpha: 255 );
      VESA_Light_Grey: Image_Element = ( Blue: 170; Green: 170; Red: 170; Alpha: 255 );
      VESA_Light_Blue: Image_Element = ( Blue: 255; Green: 85; Red: 85; Alpha: 255 );
      VESA_Light_Green: Image_Element = ( Blue: 85; Green: 255; Red: 85; Alpha: 255 );
      VESA_Light_Magenta: Image_Element = ( Blue: 255; Green: 85; Red: 255; Alpha: 255 );

     { Defines the VESA high resolution aspect ratio }
      VESA_Xasp = 9999;
      VESA_Yasp = 10000;

(***************************************

  Function:  VESA graphic mode.

    This function attempts to change the
    graphic mode to the VESA low
    resolution screen.  The VESA
    resolution screen allows True Color
    screen colors on a grid of the
    specified resolution.  If the
    specified values are zero, special
    care is taken to use the current
    screen dimensions.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function VESA_Graphic_Mode( VESA_Max_X, VESA_Max_Y: Word ): LongInt;

(***************************************

  Function:  VESA restore mode.

    This function returns the screen
    mode to whichever one was being used
    before it was altered by
    VESA_Graphic_Mode.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function VESA_Restore_Mode: LongInt;

(***************************************

  Function:  VESA get resolution.

    This function returns the screen
    resolution used.

***************************************)

    Function VESA_Get_Resolution( Var X, Y: Word ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Allows generation of alternate assembler code. }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates alternative faster AMD64 assembler code. }
    {$UnDef Faster}
    {$Define Faster}

   { Generates alternative faster Arm64 assembler code }
    {$UnDef Faster2}
    {$Define Faster2}

   { Generates additional debugging code. }
    {$UnDef Debug}
    {$Define noDebug}

   { This switch generates additional tracing code. }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { This switch generates additional AMD64 code hopefully to improve speed }
    {$Define PreFetch}

   { Allows for overriding the requested screen sizes or bypassing DirectDraw }
    {$UnDef OverRide}
    {$Define OverRide}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImgBase,
      ImgBaseT,
      ImgSprtT,
      MemLock,
      MiscBase,
      PaletteT,
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef OS2}
      DIVE,
     {$IfDef SpeedPascal}
      PMWin,
      BseDOS,
     {$EndIf}
     {$IfDef VirtualPascal}
      OS2Base,
      OS2PMAPI,
     {$EndIf}
     {$IfDef FreePascal}
      PMWin,
     {$EndIf}
      OS2Supp,
     {$EndIf} {OS2}
     {$IfDef WindowsAll}
      DDraw,
     {$IfDef SpeedPascal}
      WinNT,
      WinCon,
      WinGDI,
      WinDef,
      WinBase,
      WinUser,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$IfDef Delphi}
      Messages,
     {$EndIf}
     {$EndIf} {Windows}
     {$IfDef Linux}
      X_Lib,
      LnXStart,
     {$Endif} {Lnx}
      ScrnBufC,
      ScrnBufT,
      ScrnBseT,
      Semaphor;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Holds the minimim coordinates for the screen }
      VESA_Min_Y = 0;
      VESA_Min_X = 0;

     { Holds the size of the image element }
      Image_Element_Size = SizeOf( Image_Element );

     { Used for loading the image from the screen }
      My_Alpha: Image_Element = ( Blue: 0; Green: 0; Red: 0; Alpha: 255 );

     { Defines error codes }
      Other_Error = 1000;

    Type
     {$IfDef VirtualPascal}
      Int64 = Comp;
     {$EndIf}

     { Used for remapping data - DO NOT CHANGE! }
      Array_Type = packed Array[ 0 .. Maximum_Width ] of Image_Element;
      Data_Type = ^Array_Type;

     { Defines the new screen object type }
      VESA_Screen_Type = Object( Palette_Screen_Type )
                           Constructor Start( Width, Height: Word; Data: Pointer; Var My_Result: LongInt );
                          {$IfDef FreePascal}
                           Destructor Finish; virtual;
                          {$Else}
                           Destructor Finish( Var My_Result: LongInt ); virtual;
                          {$EndIf}
                           Function  Draw_Horizontal_Line( Left, Top, Right: LongInt;
                                                           Color: Image_Element ): LongInt; virtual;
                           Procedure Internal_Fill_Image( Color: Image_Element ); virtual;
                           Procedure Internal_Plot_Pixel( X, Y: LongInt; Color: Image_Element ); virtual;
                           Procedure Internal_Put_Pixel( X, Y: LongInt; Color: Image_Element ); virtual;
                          Private
                           Extra_Data: Data_Type;
                          { This holds internal information for the VESA system }
                           Video_Read_Window,
                           Video_Write_Window: Byte;
                           Procedure Exchange_Line( Var Source, Destination; Length: Word_Type );
                           Function  Get_Address( Row, Column: Word_Type ): Pointer;
                           Procedure Get_Line( Var Source, Destination; Length: Word_Type );
                           Procedure Get_Next_Address( Var Where: Pointer );
                           Procedure Internal_Exchange( Var Area: DImage_Type; Hold: Pointer; Number,
                                                        Position: Word_Type; NX_Area, Amount: LongInt );
                           Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                              Var My_Data: Quick_Object ); virtual;
                           Procedure Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data ); virtual;
                           Procedure Internal_Get( Var Area: DImage_Type; Hold: Pointer;
                                                   Number, Position: Word_Type; NX_Area, Amount: LongInt );
                           Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Internal_Put( Var Area: DImage_Type; Hold: Pointer; Number,
                                                   Position: Word_Type; NX_Area, Amount: LongInt );
                           Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt; virtual;
                           Procedure Internal_Set( Var Area: DImage_Type; Hold: Pointer; Number,
                                                   Position: Word_Type; NX_Area, Amount: LongInt );
                           Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Put_Destination( Var Source, Destination; Length: Word_Type );
                           Procedure Put_Line( Var Source, Destination; Length: Word_Type );
                           Procedure Set_Line( Var Source, Destination; Length: Word_Type );
                           Procedure Store( Var Destination; Length: Word_Type; Var Data: Image_Element );
                         End;

     { Defines the screen holder type for this unit }
      Screen_Saver_Type = Object( Semaphore_Object_Type )
                            Hold: ^Screen_Type;
                           {$IfDef OS2}
                            Last_Mode: Video_Mode_Info_Type;
                           {$EndIf}
                           {$IfDef WindowsAll}
                            Last_Mode: LongInt;
                           {$EndIf}
                          End;

    Var
     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { This variable holds the screen pointer and old screen mode and
       is used to coordinate access to the procedures in this unit }
      Old_Screen: Screen_Saver_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA Internal restore mode.

    This function handles the internal
    job of shutting down the graphic
    system.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function VESA_Internal_Restore_Mode: LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'VESA_Internal_Restore_Mode';
      Var
        My_Result: LongInt;
       {$IfDef Linux}
        New_Event: TXEvent;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
       { This code closes the X window }
        If Use_DIVE
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Graphic disposal starting' );
             {$EndIf}
             { Inform the DIVE thread that it's time to finish. }
              My_Result := Reset_Signal_Semaphore( Go_DIVE_Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                   {$EndIf}
                   { This is a trival error, ignore }
                  End;
             { Tell the X window that it's time to exit. }
              My_Result := Post_Signal_Semaphore( Time_To_Leave );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                   {$EndIf}
                  End;
             { Tell the X window that it's time to close. }
              FillChar( New_Event, SizeOf( New_Event ), #0 );
              If DIVE_Window_Handle <> 0
                then
                  Begin
                   { Tell the X-Window system that an expose occured, but this is on a rectange of no size }
                    With New_Event.XExpose do
                      Begin
                        _Type := Expose;
                        Serial := 0;
                        Send_Event := True;
                        Display := The_X_Display;
                        Window := DIVE_Window_Handle;
                        X := 0;
                        Y := 0;
                        Width := 0;
                        Height := 0;
                        Count := 0;
                      End;
                   { Send the event to the window, but it may fail if the window has already closed }
                    My_Result := XSendEvent( The_X_Display, DIVE_Window_Handle, False, ExposureMask, @New_Event );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLn( Trace_File, Title + ': XSendEvent failure' );
                   {$EndIf}
                   { This extra call makes the update immediate }
                    My_Result := XFlush( The_X_Display );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLn( Trace_File, Title + ': XFlush failure' );
                   {$EndIf}
                    My_Result := 0;
                  End;
             { Wait until the DIVE thread tells us it's finished. }
              If My_Result = 0
                then
                  Begin
                    My_Result := Wait_Signal_Semaphore( DIVE_Thread_Finished );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title +
                                       ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VESA_Internal_Restore_Mode := My_Result;
                          Exit;
                        End;
                   {$IfDef FreePascal}
                    Screen^.Finish;
                    My_Result := Screen^.Get_Error_Code;
                   {$Else}
                    My_Result := 0;
                    Screen^.Finish( My_Result );
                   {$EndIf}
                    Memory_Lock;
                    Dispose( Screen );
                    Memory_Unlock;
                    If My_Result = 0
                      then
                        Begin
                          Screen := Old_Screen.Hold;
                          Old_Screen.Hold := Nil;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                        End;
                    If DIVE_Buffer <> Nil
                      then
                        FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                    DIVE_Buffer := Nil;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Graphic disposal finished, result is', My_Result );
             {$EndIf}
            End
          else
            My_Result := 0;
       {$EndIf} {Lnx}

       {$IfDef OS2}
       { This code shuts down the OS/2 graphic system }
        If Use_DIVE
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': DIVE Disposal starting' );
             {$EndIf}
             { Disable the DIVE system. }
              If not WinPostMsg( DIVE_Window_Handle, WM_VRNDisabled,
                                {$IfDef FreePascal}
                                 Nil, Nil )
                                {$Else}
                                 0, 0 )
                                {$EndIf}
                then
                  Begin
                    My_Result := WinGetLastError( HWND_Desktop );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': WinPostMsg error', My_Result );
                   {$EndIf}
                   { This is a trival error, ignore }
                  End;
             { Inform the DIVE thread that it's time to finish. }
              My_Result := Reset_Signal_Semaphore( Go_DIVE_Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                   {$EndIf}
                   { This is a trival error, ignore }
                  End;
             { Tell the DIVE window that it must close now. }
              If WinPostMsg( DIVE_Window_Handle, WM_Close,
                            {$IfDef FreePascal}
                             Nil, Nil )
                            {$Else}
                             0, 0 )
                            {$EndIf}
                then
                  Begin
                   { Wait until the DIVE thread tells us it's finished. }
                    My_Result := Wait_Signal_Semaphore( DIVE_Thread_Finished );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title +
                                       ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VESA_Internal_Restore_Mode := My_Result;
                          Exit;
                        End;
                   {$IfDef FreePascal}
                    Screen^.Finish;
                    My_Result := Screen^.Get_Error_Code;
                   {$Else}
                    My_Result := 0;
                    Screen^.Finish( My_Result );
                   {$EndIf}
                    Memory_Lock;
                    Dispose( Screen );
                    Memory_Unlock;
                    If My_Result = 0
                      then
                        Begin
                          Screen := Old_Screen.Hold;
                          Old_Screen.Hold := Nil;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                        End;
                    My_Result := DIVEFreeImageBuffer( DIVE_Instance, DIVE_Buffer_Number );
                    If My_Result = 0
                      then
                        Begin
                         { If there is a memory buffer, free it }
                          If DIVE_Buffer <> Nil
                            then
                              FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                          DIVE_Buffer := Nil;
                          My_Result := DIVEClose( DIVE_Instance );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': DIVEClose error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'VESATrue.' + Title + ': DIVEClose error', My_Result  );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DIVEFreeImageBuffer error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': DIVEFreeImageBuffer error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                    My_Result := WinGetLastError( HWND_Desktop );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': WinPostMsg error', My_Result );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Disposal finished, result is', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef FreePascal}
              Screen^.Finish;
              My_Result := Screen^.Get_Error_Code;
             {$Else}
              My_Result := 0;
              Screen^.Finish( My_Result );
             {$EndIf}
              Memory_Lock;
              Dispose( Screen );
              Memory_Unlock;
              If My_Result = 0
                then
                  Begin
                   { Return system to previous graphic mode }
                    If not My_Video_Set_Mode( Old_Screen.Last_Mode )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': My_Video_Set_Mode( Old_Screen.Last_Mode ) error' );
                         {$EndIf}
                        End;
                    Screen := Old_Screen.Hold;
                    Old_Screen.Hold := Nil;
                    Drop_Screen_Buffer;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': Screen.Finish error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { This code shuts down the windows graphic system }
        If Use_DIVE
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Graphic disposal starting' );
             {$EndIf}
             { Inform the DIVE thread that it's time to finish. }
              My_Result := Reset_Signal_Semaphore( Go_DIVE_Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title +
                                 ': Reset_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                   {$EndIf}
                   { This is a trival error, ignore }
                  End;
             { Tell the Window that it must close now. }
              If not PostMessage( DIVE_Window_Handle, WM_Close, 0, 0 )
                then
                  Begin
                    My_REsult := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': PostMessage error is', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': PostMessage error', My_Result );
                   {$EndIf}
                  End;
             { Wait until the DIVE thread tells us it's finished. }
              If My_Result = 0
                then
                  Begin
                    My_Result := Wait_Signal_Semaphore( DIVE_Thread_Finished );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title +
                                       ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VESA_Internal_Restore_Mode := My_Result;
                          Exit;
                        End;
                   {$IfDef FreePascal}
                    Screen^.Finish;
                    My_Result := Screen^.Get_Error_Code;
                   {$Else}
                    My_Result := 0;
                    Screen^.Finish( My_Result );
                   {$EndIf}
                    Memory_Lock;
                    Dispose( Screen );
                    Memory_Unlock;
                    If My_Result = 0
                      then
                        Begin
                          Screen := Old_Screen.Hold;
                          Old_Screen.Hold := Nil;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': Screen.Finish error', My_Result );
                         {$EndIf}
                        End;
                    If DIVE_Buffer <> Nil
                      then
                        FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                    DIVE_Buffer := Nil;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Graphic disposal finished, result is', My_Result );
             {$EndIf}
            End
          else
            My_Result := 0;
       {$EndIf} {Win}

       { Set the return code }
        VESA_Internal_Restore_Mode := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA graphic mode.

    As previously defined.

***************************************)

    Function VESA_Graphic_Mode( VESA_Max_X, VESA_Max_Y: Word ): LongInt;
      Var
        VESA_Screen: ^VESA_Screen_Type absolute Screen;

     {$IfDef OS2}
     (* This sub-function starts the fullscreen video mode *)
      Function Go_OS2_FullScreen( Var Info: Video_Mode_Info_Type ): LongInt;
        Const
          Title = 'VESA_Graphic_Mode.Go_OS2_FullScreen';
        Var
          My_Result: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize variables }
          My_Result := 0;
          Screen_Buffer_Size := ( VESA_Max_Y * VESA_Max_X ) * Image_Element_Size;
          FillChar( Info, SizeOf( Info ), #0 );
          With Info do
            Begin
              Type_Mask := 11;
              Bits_Per_Pixel := 32;
              Text_Rows := 30;
              Text_Columns := 80;
              Attribute_Format := 0;
              Attribute_Number := 0;  { 0 or 1 }
              Vertical_Resolution := VESA_Max_Y;
              Horizontal_Resolution := VESA_Max_X;
              Buffer_Address := Pointer( $A0000 );
              Buffer_Length := Screen_Buffer_Size;
              Full_Buffer_Size := Screen_Buffer_Size;
              Partual_Buffer_Size := $FFFF;
              Extended_Pointer := Nil;
            End;
         { Attempt to set the mode }
          If My_Video_Set_Mode( Info )
            then
              Begin
                If not My_Video_Get_Mode( Info )  {VioSetMode}
                  then
                    My_Result := Other_Error;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': My_Video_Set_Mode error 6' );
               {$EndIf}
                My_Result := Other_Error;
              End;
         { Set return code }
          Go_OS2_FullScreen := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function finishes setting up the fullscreen video mode *)
      Function Finish_FullScreen( Var Info: Video_Mode_Info_Type ): LongInt;
        Const
          Title = 'VESA_Graphic_Mode.Finish_FullScreen';
        Var
          My_Result: LongInt;
          Buffer_Information: Buffer_Information_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Get the screen buffer }
          FillChar( Buffer_Information, SizeOf( Buffer_Information ), #0 );
          Buffer_Information.Core.CB := Info.Buffer_Length;
          Buffer_Information.Core.PBuf := Info.Buffer_Address;
          My_Result := Get_Screen_Buffer( Buffer_Information );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + 'exiting, Get_Screen_Buffer error', My_Result );
               {$EndIf}
                Finish_FullScreen := My_Result;
                Exit;
              End;
          Old_Screen.Hold := VESA_Screen;
         { Attempt structure allocation }
          If SizeOf( VESA_Screen_Type ) > BlockAvail
            then
              VESA_Screen := Nil
            else
              Begin
                Memory_Lock;
                New( VESA_Screen );
                Memory_Unlock;
              End;
         { Check allocation }
          If VESA_Screen = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + 'exiting, Memory allocation error' );
               {$EndIf}
                Finish_FullScreen := Out_Of_Memory;
                Exit;
              End;
         { Set up structure }
          VESA_Screen^.Start( VESA_Max_X, VESA_Max_Y, Screen_Buffer, My_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + 'exiting, VESA_Screen.Start error', My_Result );
               {$EndIf}
                Finish_FullScreen := My_Result;
                Exit;
              End;
         { Set the background color and clear the screen }
          With VESA_Screen^ do
            Begin
              Background_Color := VESA_Black;
              My_Result := Clear_Screen;
            End;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
               {$EndIf}
              End;
         { Set the return code }
          Finish_FullScreen := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* this sub-function starts the OS2 dive system *)
      Function Go_DIVE( Var Info: Video_Mode_Info_Type ): LongInt;
        Const
          Title = 'VESA_Graphic_Mode.Go_DIVE';
        Var
          My_Result: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := Reset_Signal_Semaphore( Screen_Started );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Screen_Started ) error', My_Result );
               {$EndIf}
              End;
         { Lets poll the system for DIVE information }
          Info := Old_screen.Last_Mode;
          FillChar( DIVE_Query, SizeOf( DIVE_Query ), 0 );
          DIVE_Query.pFormatData := @DIVEPalette;
          DIVE_Query.ulFormatLength := SizeOf( DIVEPalette );
          DIVE_Query.ulStructLen := SizeOf( DIVE_CAPS );
          My_Result := DIVEQueryCaps( @DIVE_Query, DIVE_BUFFER_SCREEN );
         {$IfDef Debug}
          If My_Result = 0
            then
              Begin
                WriteLn( '* Result of DIVEQueryCaps...' );
                WriteLn( '  ulStructLen  = ', DIVE_Query.UlStructLen );
                WriteLn( '  ulPlaneCount = ', DIVE_Query.ulPlaneCount );
                If DIVE_Query.fScreenDirect
                  then
                    WriteLn( '  fScreenDirect = True' )
                  else
                    WriteLn( '  fScreenDirect = False' );
                If DIVE_Query.fBankSwitched
                  then
                    WriteLn( '  fBankSwitched = True' )
                  else
                    WriteLn( '  fBankSwitched = False' );
                WriteLn( '  ulDepth = ', DIVE_Query.ulDepth );
                WriteLn( '  ulHorizontalResolution = ', DIVE_Query.ulHorizontalResolution );
                WriteLn( '  ulVerticalResolution = ', DIVE_Query.ulVerticalResolution );
                WriteLn( '  ulScanLineBytes = ', DIVE_Query.ulScanLineBytes );
                WriteLn( '  fccColorEncoding = ', Output_Format_Type( DIVE_Query.fccColorEncoding ) );
                WriteLn( '  ulApertureSize = ', DIVE_Query.ulApertureSize );
                If ( ( DIVE_Query.ulInputFormats + DIVE_Query.ulOutputFormats ) * 4 ) = DIVE_Query.ulFormatLength
                  then
                    Begin
                      Write( '   input formats... ' );
                      For Count := 1 to DIVE_Query.ulInputFormats do
                        Begin
                          Output := Format_Array_Type( DIVE_Query.pFormatData^ )[ Count ];
                          Write( Output_Format_Type( Output ), ',' );
                        End;
                      WriteLn;
                      Write( '   output formats... ');
                      For Count := 1 to DIVE_Query.ulOutputFormats do
                        Begin
                          Output := Format_Array_Type( DIVE_Query.pFormatData^ )[ Count + Dive_Query.ulInputFormats ];
                          Write( Output_Format_Type( Output ), ',' );
                        End;
                      WriteLn;
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
              End;
         {$EndIf} {Debug}
          If VESA_Max_X = 0
            then
              VESA_Max_X := DIVE_Query.ulHorizontalResolution;
          If VESA_Max_Y = 0
            then
              VESA_Max_Y := DIVE_Query.ulVerticalResolution;
         {$IfDef OverRide}
         { Compare requested screen size to system and override if necessary }
          If VESA_Max_X > DIVE_Query.ulHorizontalResolution
            then
              VESA_Max_X := DIVE_Query.ulHorizontalResolution;
          If VESA_Max_Y > DIVE_Query.ulVerticalResolution
            then
              VESA_Max_Y := DIVE_Query.ulVerticalResolution;
         {$EndIf} {OverRide}
          If ( My_Result = 0 ) and ( DIVE_Query.ulDepth > 7 )
            then
              Begin
                DIVE_Pixel_Depth := DIVE_Query.ulDepth;
                My_Result := DIVEOpen( DIVE_Instance, False, Nil );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': DIVEOpen error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'VESATrue.' + Title + ': DIVEOpen error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
                My_Result := Other_Error;
              End;
          Use_DIVE := My_Result = 0;
         { Set the return code }
          Go_DIVE := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* this sub-function finishes up starting the OS2 dive system *)
      Function Finish_DIVE: LongInt;
        Const
          Title = 'VESA_Graphic_Mode.Finish_DIVE';
        Var
          My_Result: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          DIVE_Source_Format := FOURCC_BGR4;
          DIVE_Width := VESA_Max_X;
          DIVE_Height := VESA_Max_Y;
          DIVE_Buffer_Number := 0;
          Screen_Buffer_Size := ( DIVE_Width * DIVE_Height ) * Image_Element_Size;
         { Try to allocate a system memory buffer for DIVE }
          If BlockAvail < Screen_Buffer_Size
            then
              DIVE_Buffer := Nil
            else
              GetMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
         { Check allocation }
          If DIVE_Buffer = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, GetMem error!' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': GetMem error', Out_Of_Memory );
               {$EndIf}
                Finish_DIVE := Out_Of_Memory;
                Exit;
              End;
          If DIVE_Query.UlDepth <> 32
            then
              Begin
                DIVE_Buffer_Scan_Line_Bytes := 0;
                DIVE_Source_Format := FourCC_BGR3;
                My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format,
                                                   DIVE_Width, DIVE_Height, DIVE_Buffer_Scan_Line_Bytes, Nil );
                DIVE_Real_Buffer := My_Result = 0;
              End
            else
              Begin
                DIVE_Buffer_Scan_Line_Bytes := DIVE_Width * Image_Element_Size;
                My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format, DIVE_Width,
                                                   DIVE_Height, DIVE_Buffer_Scan_Line_Bytes, DIVE_Buffer );
              End;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, DIVEAllocImageBuffer error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DIVEAllocImageBuffer error', My_Result );
               {$EndIf}
                Finish_DIVE := My_Result;
                FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                DIVE_Buffer := Nil;
                Exit;
              End;
          Old_Screen.Hold := VESA_Screen;
         { Attempt structure allocation }
          If SizeOf( VESA_Screen_Type ) > BlockAvail
            then
              VESA_Screen := Nil
            else
              Begin
                Memory_Lock;
                New( VESA_Screen );
                Memory_Unlock;
              End;
         { Check allocation }
          If VESA_Screen = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, DIVEAllocImageBuffer error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DIVEAllocImageBuffer error', My_Result );
               {$EndIf}
                Finish_DIVE := My_Result;
                FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                DIVE_Buffer := Nil;
                Exit;
              End;
         { Set up structure }
          VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Start error', My_Result );
               {$EndIf}
              End;
         { Set values and start the thread }
          DIVE_Buffer_Scan_Lines := DIVE_Height;
          My_Result := Post_Signal_Semaphore( Go_DIVE_Thread );
          If My_Result = 0
            then
              Begin
                My_Result := Wait_Signal_Semaphore( DIVE_Ready );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'VESATrue.' + Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
               {$EndIf}
              End;
          If My_Result = 0
            then
              Begin
               { Wait for the system to catch up }
                My_Result := Wait_Signal_Semaphore( Screen_Started );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'VESATrue.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                     {$EndIf}
                    End;
               { Set the background color and clear the screen }
                VESA_Screen^.Background_Color := VESA_Black;
                My_Result := VESA_Screen^.Clear_Screen;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
                     {$EndIf}
                    End;
              End;
         { Set the return code }
          Finish_DIVE := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
         {$EndIf}
        End;
     {$EndIf} {OS/2}

     {$IfDef WindowsAll}
     (* This sub-function starts up the DirectDraw system *)
      Function Go_DirectDraw: LongInt;
        Const
          Title = 'VESA_Graphic_Mode.Go_DirectDraw';
        Var
          My_Result,
          Cooperative_Level: LongInt;
          DirectDrawSurfaceDescription: TDDSurfaceDesc2;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set up the cooperative level }
          Cooperative_Level := DDSCL_Normal or DDSCL_AllowReboot or DDSCL_MultiThreaded;
          My_Result := DirectDraw_System^^.SetCooperativeLevel( DirectDraw_System, DIVE_Window_Handle, Cooperative_Level );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^.SetCooperativeLevel error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_System^.SetCooperativeLevel error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': SetCooperativeLevel finished' );
         {$EndIf}
         { Create the primary surface }
          FillChar( DirectDrawSurfaceDescription, SizeOf( DirectDrawSurfaceDescription ), #0 );
          DirectDrawSurfaceDescription.dwSize := SizeOf( DirectDrawSurfaceDescription );
          DirectDrawSurfaceDescription.dwFlags := DDSD_Caps;
          DirectDrawSurfaceDescription.DdsCaps.DwCaps := DDSCaps_PrimarySurface;
          My_Result := DirectDraw_System^^.CreateSurface( DirectDraw_System, DirectDrawSurfaceDescription,
                                                          DirectDraw_MainBuffer, Nil );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^.CreateSurface( primary ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_System^.CreateSurface( primary ) error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Primary surface created successfully' );
         {$EndIf}
         { Get a pointer to the back buffer }
          FillChar( DirectDrawSurfaceDescription, SizeOf( DirectDrawSurfaceDescription ), #0 );
          DirectDrawSurfaceDescription.dwSize := SizeOf( DirectDrawSurfaceDescription );
          DirectDrawSurfaceDescription.DwFlags := DDSD_Caps or DDSD_Height or DDSD_Width;
          DirectDrawSurfaceDescription.DDsCaps.DwCaps := DDSCaps_OffScreenPlain;
          DirectDraw_BackBuffer_Height := GetSystemMetrics( Sm_CyScreen );
          DirectDrawSurfaceDescription.DwHeight := DirectDraw_BackBuffer_Height;
          DirectDraw_BackBuffer_Width := GetSystemMetrics( SM_CXScreen );
          DirectDrawSurfaceDescription.DwWidth := DirectDraw_BackBuffer_Width;
          My_Result := DirectDraw_System^^.CreateSurface( DirectDraw_System, DirectDrawSurfaceDescription,
                                                          DirectDraw_BackBuffer, Nil );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^.CreateSurface( secondary ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_System^.CreateSurface( secondary ) error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Secondary surface created successfully' );
         {$EndIf}
         { Create a clipper object }
          My_Result := DirectDraw_System^^.CreateClipper( DirectDraw_System, 0, DirectDraw_Clipper, Nil );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^.CreateClipper error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_System^.CreateClipper error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Clipper created successfully' );
         {$EndIf}
          My_Result := DirectDraw_Clipper^^.SetHWnd( DirectDraw_Clipper, 0, DIVE_Window_Handle );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_Clipper^.SetHWnd error', My_Result );
                TWriteLn( Trace_File, Title + '---  DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_Clipper^.SetHWnd error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Clipper linked with window successfully' );
         {$EndIf}
          My_Result := DirectDraw_MainBuffer^^.SetClipper( DirectDraw_MainBuffer, DirectDraw_Clipper );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_MainBuffer^.SetClipper error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESATrue.' + Title + ': DirectDraw_MainBuffer^.SetClipper error', My_Result );
               {$EndIf}
                Go_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': MainBuffer linked with Clipper successfully' );
         {$EndIf}
          Go_DirectDraw := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {Win}

      Const
        Title = 'VESA_Graphic_Mode';
      Type
        Format_Array_Type = packed Array[ 1 .. 100 ] of LongInt;
        Output_Format_Type = packed Array[ 1 .. 4 ] of Char;
      Var
        My_Result: LongInt;
       {$IfDef OS2}
       {$IfDef Debug}
        Count,
        Output: LongWord;
       {$EndIf} {Debug}
        Mode_Information: Video_Mode_Info_Type;
       {$EndIf} {OS/2}
       {$IfDef WindowsAll}
        Hold: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              VESA_Graphic_Mode := My_Result;
              Exit;
            End;
       { If the system is already in graphic mode then restore it to test mode }
        If Old_Screen.Hold <> Nil
          then
            Begin
              My_Result := VESA_Internal_Restore_Mode;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VESA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': VESA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                    VESA_Graphic_Mode := My_Result;
                    Exit;
                  End;
            End;

       {$IfDef Linux}
       { This code starts the X-windows graphic system }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '--- Graphics initializing starting' );
       {$EndIf}
        If VESA_Max_Y = 0
          then
            VESA_Max_Y := 320;
        If VESA_Max_X = 0
          then
            VESA_Max_X := 200;
       { Calculate the necessary buffer size }
        Screen_Buffer_Size := ( VESA_Max_Y * VESA_Max_X ) * Image_Element_Size;
        DIVE_Pixel_Depth := 32;
        Use_DIVE := True;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- Graphics initializing finished: Screen_Buffer_Size is', Screen_Buffer_Size );
        TWriteLn( Trace_File, Title + '--- Screen allocation starting' );
       {$EndIf}
        My_Result := Reset_Signal_Semaphore( Screen_Started );
       {$IfDef Trace}
        If My_Result <> 0
          then
            TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Screen_Started ) error', My_Result );
       {$EndIf}
        DIVE_Width := VESA_Max_X;
        DIVE_Height := VESA_Max_Y;
       { Try to allocate a system memory buffer for DIVE }
        If BlockAvail < Screen_Buffer_Size
          then
            DIVE_Buffer := Nil
          else
            GetMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
       { Check allocation }
        If DIVE_Buffer <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- DIVE_Buffer memory allocation successful' );
             {$EndIf}
              Old_Screen.Hold := VESA_Screen;
             { Attempt memory allocation }
              If SizeOf( VESA_Screen_Type ) > BlockAvail
                then
                  VESA_Screen := Nil
                else
                  Begin
                    Memory_Lock;
                    New( VESA_Screen );
                    Memory_Unlock;
                  End;
             { Check the allocation }
              If VESA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- VESA_Screen memory allocation successful' );
                   {$EndIf}
                    VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Start error', My_Result );
                         {$EndIf}
                        End;
                  End;
              If My_Result = 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- Starting the DIVE_Thread' );
                   {$EndIf}
                    My_Result := Post_Signal_Semaphore( Go_DIVE_Thread );
                    If My_Result = 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Post_Signal_Semaphore( GO_DIVE_Thread ) successful' );
                          TWriteLn( Trace_File, Title + '--- Starting the wait for the window' );
                         {$EndIf}
                         { Wait until the window is ready }
                          My_Result := Wait_Signal_Semaphore( DIVE_Ready );
                          If My_Result = 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, Title + '--- Wait_Signal_Semaphore successful' );
                               {$EndIf}
                              End
                            else
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'VESATrue.' + Title +
                                              ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                         {$EndIf}
                        End;
                  End;
            End
          else
            Begin
              My_Result := Out_Of_Memory;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': GetMem error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': GetMem error', My_Result );
             {$EndIf}
            End;
        If My_Result = 0
          then
            Begin
             { Wait for the system to catch up }
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + '--- Waiting for the screen to start' );
             {$EndIf}
              My_Result := Wait_Signal_Semaphore( Screen_Started );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                   {$EndIf}
                  End;
             { Set the background color and clear the screen }
              VESA_Screen^.Background_Color := VESA_Black;
              My_Result := VESA_Screen^.Clear_Screen;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
            End;
       {$EndIf} {Lnx}

       {$IfDef OS2}
       { This code starts the OS/2 graphic system }
        If My_Video_Get_Mode( Old_Screen.Last_Mode )
          then
            Begin
             { Initialize variables }
              If VESA_Max_Y = 0
                then
                  VESA_Max_Y := 320;
              If VESA_Max_X = 0
                then
                  VESA_Max_X := 200;
             { We're in fullscreen mode, attempt fullscreen video }
              My_Result := Go_OS2_FullScreen( Mode_Information );
              If My_Result <> 0
                then
                  Begin
                   { Fullscreen failure, reset back to last mode }
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': FullScreen problem, resetting video mode!' );
                   {$EndIf}
                    If not My_Video_Set_Mode( Old_Screen.Last_Mode )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': My_Video_Set_Mode error!' );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': My_Video_Set_Mode error', Other_Error );
                         {$EndIf}
                        End;
                  End;
            End
          else
            Begin
             { Start setting up the PM DIVE system }
              My_Result := GO_DIVE( Mode_Information );
            End;
        If My_Result = 0
          then
            If not Use_DIVE
              then
                Begin
                 { Finish setting up the fullscreen mode }
                  My_Result := Finish_FullScreen( Mode_Information );
                End
              else
                Begin
                 { Finish setting up the PM DIVE system }
                  My_Result := Finish_DIVE;
                End;
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
       { This code starts the windows graphic system }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Graphics initializing starting' );
       {$EndIf}
        If VESA_Max_Y = 0
          then
            VESA_Max_Y := 320;
        If VESA_Max_X = 0
          then
            VESA_Max_X := 200;
       { Compare requested screen size to system and override if necessary }
        Hold := GetSystemMetrics( SM_CXFullScreen );
        If VESA_Max_X > Hold
          then
            Begin
             {$IfDef OverRide}
              VESA_Max_X := Hold;
             {$Else}
              Use_DirectDraw := False;
             {$EndIf}
            End;
        Hold := GetSystemMetrics( SM_CYFullScreen );
        If VESA_Max_Y > Hold
          then
            Begin
             {$IfDef OverRide}
              VESA_Max_Y := Hold;
             {$Else}
              Use_DirectDraw := False;
             {$EndIf}
            End;
        { Calculate the necessary buffer size }
        Screen_Buffer_Size := ( VESA_Max_Y * VESA_Max_X ) * Image_Element_Size;
        DIVE_Pixel_Depth := 32;
        Use_DIVE := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Graphics initializing finished' );
       {$EndIf}
        If Use_DIVE
          then
            Begin
             { Please note that this code is used for both normal and DirectDraw modes.
               The code is designed to fall-back to normal mode if DirectDraw is unavailable }
              If not DirectDrawAvailable
                then
                  Use_DirectDraw := False;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Screen allocation starting' );
             {$EndIf}
              My_Result := Reset_Signal_Semaphore( Screen_Started );
             {$IfDef Trace}
              If My_Result <> 0
                then
                  TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
              DIVE_Width := VESA_Max_X;
              DIVE_Height := VESA_Max_Y;
             { Try to allocate a system memory buffer for DIVE }
              If Screen_Buffer_Size > BlockAvail
                then
                  DIVE_Buffer := Nil
                else
                  GetMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
             { Check allocation }
              If DIVE_Buffer <> Nil
                then
                  Begin
                    Old_Screen.Hold := VESA_Screen;
                   { Attempt allocation }
                    If SizeOf( VESA_Screen_Type ) > BlockAvail
                      then
                        VESA_Screen := Nil
                      else
                        Begin
                          Memory_Lock;
                          New( VESA_Screen );
                          Memory_Unlock;
                        End;
                   { Check allocation }
                    If VESA_Screen = Nil
                      then
                        My_Result := Out_Of_Memory
                      else
                        Begin
                          VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
                          If My_Result <> 0
                            then
                               Begin
                                {$IfDef Trace}
                                 TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
                                {$EndIf}
                                {$IfDef ErrorDialog}
                                 Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Start error', My_Result );
                                {$EndIf}
                               End;
                        End;
                    If My_Result = 0
                      then
                        Begin
                          My_Result := Post_Signal_Semaphore( Go_DIVE_Thread );
                          If My_Result = 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, Title + ': Post_Signal_Semaphore( GO_DIVE_Thread ) successful' );
                               {$EndIf}
                               { Wait until the window is ready }
                                My_Result := Wait_Signal_Semaphore( DIVE_Ready );
                                If My_Result = 0
                                  then
                                    If Use_DirectDraw
                                      then
                                        My_Result := Go_DirectDraw
                                      else
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLn( Trace_File, Title + ': Using DIB code instead' );
                                         {$EndIf}
                                        End
                                  else
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLnInt( Trace_File, Title +
                                                   ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                                     {$EndIf}
                                     {$IfDef ErrorDialog}
                                      Error_Dialog( 'VESATrue.' + Title +
                                                    ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                                     {$EndIf}
                                    End;
                              End
                            else
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title +
                                             ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'VESATrue.' + Title +
                                              ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                               {$EndIf}
                              End;
                        End;
                  End
                else
                  Begin
                    My_Result := Out_Of_Memory;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': GetMem error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESATrue.' + Title + ': GetMem error', My_Result );
                   {$EndIf}
                  End;
              If My_Result = 0
                then
                  Begin
                   { Wait for the system to catch up }
                    My_Result := Wait_Signal_Semaphore( Screen_Started );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                         {$EndIf}
                        End;
                   { Set the background color and clear the screen }
                    VESA_Screen^.Background_Color := VESA_Black;
                    My_Result := VESA_Screen^.Clear_Screen;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESATrue.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
                         {$EndIf}
                        End;
                  End;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
             {$EndIf}
            End
          else
            Begin
              My_Result := Other_Error;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Use_DIVE failed' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Use_DIVE error', My_Result );
             {$EndIf}
            End;
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
          End;
       {$EndIf} {Win}

       { Set the return code }
        VESA_Graphic_Mode := My_Result;
       { Release the screen }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              VESA_Graphic_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA restore mode.

    As previously defined.

***************************************)

    Function VESA_Restore_Mode: LongInt;
      Const
        Title = 'VESA_Restore_Mode';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the screen }
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              VESA_Restore_Mode := My_Result;
              Exit;
            End;
       { Restore to previous mode }
        VESA_Restore_Mode := VESA_Internal_Restore_Mode;
       { Release the screen }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              VESA_Restore_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA Get resolution.

    As previously defined.

***************************************)

    Function VESA_Get_Resolution( Var X, Y: Word ): LongInt;
      Const
        Title = 'VESA_Get_Resolution';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Screen^ do
          Begin
           { Lock the screen }
            My_Result := Reserve_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'VESATrue.' + Title + ': Reserve_Fast error', My_Result );
                 {$EndIf}
                  VESA_Get_Resolution := My_Result;
                  X := 0;
                  Y := 0;
                  Exit;
                End;
           { Get the dimensions }
            X := X_Area;
            Y := Y_Area;
           { Release the screen }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'VESATrue.' + Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                End;
          End;
       { Set the return code }
        VESA_Get_Resolution := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Initialize get.

    This procedure initializes the data structure
    into which the get command will read.

*************************************************)

    Procedure Initialize_Get( Var Area: DImage_Type; X_Area, Y_Area: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get starting' );
       {$EndIf}
        FillChar( Area[ 1 ], ( X_Area * Y_Area ) * Image_Element_Size, #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  VESA screen type - Start.

    This method initializes the screen structure
    and allocates the extra data structure for it.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Constructor VESA_Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: LongInt );
      Const
        Title = 'VESA_Screen_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the structure }
        Palette_Screen_Type.Start( Width, Height, Data, My_Result );
        If My_Result = 0
          then
            Begin
             { Initialize new structure variables }
              If BlockAvail < SizeOf( Array_Type )
                then
                  Extra_Data := Nil
                else
                  Begin
                    Memory_Lock;
                    New( Extra_Data );
                    Memory_Unlock;
                  End;
             { Check allocation }
              If Extra_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              Video_Read_Window := 0;
              Video_Write_Window := 0;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

   Destructor:  VESA screen type - Finish.

     This method deallocates the screen structure
     and frees up the memory.

*************************************************)

    Destructor VESA_Screen_Type.Finish;
      Const
        Title = 'VESA_Screen_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: LongInt;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of the structure }
       {$IfDef FreePascal}
        Palette_Screen_Type.Finish;
        My_Result := Palette_Screen_Type.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Palette_Screen_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Screen_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Palette_Screen_Type.Finish error', My_Result );
             {$EndIf}
            End;
       { Release the structure's data }
        If Extra_Data <> Nil
          then
            Begin
              Memory_Lock;
              Dispose( Extra_Data );
              Memory_Unlock;
              Extra_Data := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Internal plot pixel.

    This procedure takes care of the task of
    putting a pixel of the specified color in the
    location defined by the supplied coordinates.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Plot_Pixel( X, Y: LongInt; Color: Image_Element );
      Const
        Title = 'VESA_Screen_Type.Internal_Plot_Pixel';
      Var
        Where: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
       {$IfDef AMD64}
        Asm
         { If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) then }
          MovSX RCx, X
          MovSX RDx, Y
          Test RCx, RCx
          JNGE @Over
          Mov R8, Self
          Test RDx, RDx
          JNGE @Over
          MovZX RAx, [ R8 ].VESA_Screen_Type.X_Area
          MovZX RBx, [ R8 ].VESA_Screen_Type.Y_Area
          Cmp RCx, RAx
          JNL @Over
          Cmp RDx, RBx
          JNL @Over
         { Image_Area^[ Succ ( ( Y * X_Area ) + X ) ] := Color }
          Mul RDx
          Mov R8, [ R8 ].VESA_Screen_Type.Image_Area
          Mov EDx, Color
          Add RAx, RCx
          Mov [ R8 + RAx * 4 - 4 ], EDx
           @Over:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'R8' ];
       {$Else}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          XOr EAx, EAx
          Mov ECx, X
          Mov EDx, Y
          Cmp ECx, EAx
          JNGE !Over
          Mov ESi, Self
          Cmp EDx, EAx
          JNGE !Over
          MovZX EAx, [ ESi ].VESA_Screen_Type.X_Area
          MovZX EBx, [ ESi ].VESA_Screen_Type.Y_Area
          Cmp ECx, EAx
          JNL !Over
          Cmp EDx, EBx
          JNL !Over
          Mul EDx
          Mov EDi, [ ESi ].VESA_Screen_Type.Image_Area
          Mov EDx, Color
          Add EAx, ECx
          Mov [ EDi + EAx * 4 - 4 ], EDx
          !Over:
         {$Else}
          PushAD
         { If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) then }
          Mov ECx, X
          Mov EDx, Y
          Test ECx, ECx
          JNGE @Over
          Mov ESi, Self
          Test EDx, EDx
          JNGE @Over
          MovZX EAx, [ ESi ].VESA_Screen_Type.X_Area
          MovZX EBx, [ ESi ].VESA_Screen_Type.Y_Area
          Cmp ECx, EAx
          JNL @Over
          Cmp EDx, EBx
          JNL @Over
         { Image_Area^[ Succ ( ( Y * X_Area ) + X ) ] := Color }
          Mul EDx
          Mov EDi, [ ESi ].VESA_Screen_Type.Image_Area
          Mov EDx, Color
          Add EAx, ECx
          Mov [ EDi + EAx * 4 - 4 ], EDx
          @Over:
          PopAD
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) then *)
          LdR R0, X
          LdR R1, Y
          LdR R2, __Self
          Cmp R0, #0
          BLt .LOver
          Cmp R1, #0
          BLt .LOver
          LdRH R3, [ R2, VESA_Screen_Type.X_Area ]
          LdRH R4, [ R2, VESA_Screen_Type.Y_Area ]
          Cmp R0, R3
          BGE .LOver
          Cmp R1, R4
          BGE .LOver
         (* Image_Area^[ Succ ( ( Y * X_Area ) + X ) ] := Color *)
          LdR R4, [ R2, VESA_Screen_Type.Image_Area ]
          LdR R5, Color
          MlA R0, R3, R1, R0
          StR R5, [ R4, R0, LSL #2 ]
          .LOver:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) then *)
          LdR W0, X
          LdR W1, Y
          LdR X2, __Self
          Cmp W0, WZR
          B.Lt .LOver
          Cmp W1, WZR
          B.Lt .LOver
          LdRH W3, [ X2, VESA_Screen_Type.X_Area ]
          LdRH W4, [ X2, VESA_Screen_Type.Y_Area ]
          Cmp W0, W3
          B.GE .LOver
          Cmp W1, W4
          B.GE .LOver
         (* Image_Area^[ Succ ( ( Y * X_Area ) + X ) ] := Color *)
          LdR X4, [ X2, VESA_Screen_Type.Image_Area ]! (* Bypass alignment problem *)
          LdR W5, Color
          UMAddL X0, W3, W1, X0
          StR W5, [ X4, X0, LSL #2 ]
          .LOver:
        End [ 'X0', 'W1', 'X2', 'W3', 'W4', 'W5' ];
       {$Else}
        If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area )
          then
            Image_Area^[ Succ( ( Y * X_Area ) + X ) ] := Color;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$Else}
        If ( Y < Y_Area ) and ( X < X_Area ) and ( Y >= 0 ) and ( X >= 0 )
          then
            Begin
              Where := Get_Address( Y, X );
              Put_Destination( Color, Where^, 1 );
            End;
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Internal put pixel.

    This procedure takes care of the task of
    putting a pixel of the specified color in the
    location defined by the supplied coordinates.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Put_Pixel( X, Y: LongInt; Color: Image_Element );
      Const
        Title = 'VESA_Screen_Type.Internal_Put_Pixel';
      Var
        Where: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
        If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) and ( Color.Alpha <> 0 )
          then
            Internal_Blend_Color( Image_Area^[ Succ( ( Y * X_Area ) + X ) ], Color );
       {$Else}
        If ( Y >= 0 ) and ( Y < Y_Area ) and ( X >= 0 ) and ( X < X_Area ) and ( Color.Alpha <> 0 )
          then
            Begin
              Where := Get_Address( Y, X );
              Internal_Blend_Color( Image_Element( Where^ ), Color );
            End;
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Internal fill image.

    This procedure fills the entire image area
    with the specified color.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Fill_Image( Color: Image_Element );
      Const
        Title = 'VESA_Screen_Type.Internal_Fill_Image';
      Var
        Hold: Pointer;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
        Hold := Get_Address( 0, 0 );
        For Indexer := 1 to Y_Area do
          Begin
            Store( Hold^, X_Area, Color );
            Get_Next_Address( Hold );
          End;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ESi, Self
          ClD
          MovZX EAx, word ptr [ ESi ].VESA_Screen_Type.X_Area
          MovZX EBx, word ptr [ ESi ].VESA_Screen_Type.Y_Area
          Mov EDi, [ ESI ].VESA_Screen_Type.Image_Area
          Mul EBx
          Mov ECx, EAx
          Mov EAx, Color
          JECxZ !Out
          Rep
            StoSD
          !Out:
        End;
       {$Else}
        Asm
          PushAD
          Mov ESi, Self
          ClD
          MovZX ECx, [ ESi ].VESA_Screen_Type.X_Area
          MovZX EDx, [ ESi ].VESA_Screen_Type.Y_Area
          Mov EAx, Color
          IMul ECx, EDx
          Mov EDi, [ ESI ].VESA_Screen_Type.Image_Area
          JECxZ @Over
          Rep
            StoSD
          @Over:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          Mov EAx, Color
          MovZX RCx, [ RSi ].VESA_Screen_Type.X_Area
          MovZX RDx, [ RSi ].VESA_Screen_Type.Y_Area
          Mov RDi, [ RSI ].VESA_Screen_Type.Image_Area
          IMul RCx, RDx
          ClD
          JRCxZ @Over
          Rep
            StoSD
          @Over:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
          LdRH R1, [ R0, VESA_Screen_Type.X_Area ]
          LdRH R2, [ R0, VESA_Screen_Type.Y_Area ]
          LdR R0, [ R0, VESA_Screen_Type.Image_Area ]
          Mul R1, R1, R2
          LdR R2, Color
          Cmp R1, #0
          BLE .LDone
          .Loop:
          StR R2, [ R0 ], #4
          SubS R1, R1, #1
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdRH W1, [ X0, VESA_Screen_Type.X_Area ]
          LdRH W2, [ X0, VESA_Screen_Type.Y_Area ]
          LdR X3, [ X0, VESA_Screen_Type.Image_Area ]! (* Bypass alignment problem *)
          Mul W1, W1, W2
          LdR W4, Color
          Cmp W1, WZR
          B.LE .LDone
          .Loop:
          StR W4, [ X3 ], #4
          SubS W1, W1, #1
          B.Gt .Loop
          .LDone:
        End [ 'X0', 'W1', 'W2', 'X3', 'W4' ];
       {$Else}
        Hold := Get_Address( 0, 0 );
        For Indexer := 1 to Y_Area do
          Begin
            Store( Hold^, X_Area, Color );
            Get_Next_Address( Hold );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Set line.

    This procedure copies a single line of data
    from the source area to the destination
    (screen) area while checking for area breaks.

*************************************************)

    Procedure VESA_Screen_Type.Set_Line( Var Source, Destination; Length: Word_Type );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        Mov ESi, Source
        Mov EDi, Destination
        JECxZ !Finished
        ClD
        Rep
          MovSD
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Set_Line starting' );
       {$EndIf}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          Mov ESi, Source
          Mov EDi, Destination
          JECxZ @Finished
          ClD
          Rep
            MovSD
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Set_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Set_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          XOr RCx, RCx
          Mov RSi, Source
          Mov ECx, Length
          Mov RDi, Destination
          JRCxZ @Finished
          ClD
         {$IfDef Faster}
          SAR RCx, 1
          JNC @Skip_DWord
          MovSD
          @Skip_DWord:
          JRCxZ @Finished
          Rep
            MovSQ
         {$Else}
          Rep
            MovSD
         {$EndIf}
          @Finished:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R3, Length
          LdR R1, Source
          Cmp R3, #0
          BEq .LDone
          LdR R2, Destination
          .Loop:
          LdR R0, [ R1 ], #4
          SubS R3, R3, #1
          StR R0, [ R2 ], #4
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W3, Length
          LdR X1, Source
          LdR X2, Destination
          TBZ W3, #0, .LOver1
          LdR W0, [ X1 ], #4
          Sub W3, W3, #1
          StR W0, [ X2 ], #4
          .LOver1:
          CBZ W3, .LDone
          .Loop:
          LdR X0, [ X1 ], #8
          SubS W3, W3, #2
          StR X0, [ X2 ], #8
          B.Gt .Loop
          .LDone:
        End [ 'W0', 'X1', 'X2', 'W3' ];
       {$Else}
        Move( Source, Destination, Length * Image_Element_Size );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Set_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

(*************************************************

  Procedure:  VESA screen type - Internal set.

    This procedure copies the image onto the
    screen at the specified predetermined location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Set( Var Area: DImage_Type; Hold: Pointer; Number,
                                             Position: Word_Type; NX_Area, Amount: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Source_Add,
        Destination_Add: LongInt;
      Asm
       { If Amount > 0 then }
        Cmp dword ptr Amount, 0
        Mov ECx, Number
        JLE !Exit
        JECxZ !Exit
       { Source_Pointer := Addr( Area[ Position ] ) }
        Mov EAx, Position
        Mov ECx, Image_Element_Size
        Dec EAx
        Mul ECx
        Mov ESi, Self
        Add EAx, Area
        Push EAx
       { Source_Add := NX_Area * Image_Element_Size }
        Mov EAx, NX_Area
        Mul ECx
        Mov Source_Add, EAx
       { Destination_Add := X_Area * Image_Element_Size }
        MovZX EAx, word ptr [ ESi ].VESA_Screen_Type.X_Area
        Mul ECx
        Mov Destination_Add, EAx
       { Repeat }
        ClD
        Mov ECx, Number
        Pop EAx
        Mov EBx, Hold
        Mov ESi, EAx
        Mov EDi, EBx
        Mov EDx, Amount
        !My_Repeat:
       { Set_Line( Source_Pointer^, Hold^, Number ) }
        Rep
          MovSD
       { Position := Position + NX_Area }
        Add EAx, Source_Add
       { Get_Next_Address( Hold ) }
        Add EBx, Destination_Add
        Mov ECx, Number
        Mov ESi, EAx
       { Dec( Amount ) }
        Dec EDx
        Mov EDi, EBx
       { Until Amount <= 0 }
        JG !My_Repeat
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        Asm
          PushAD
         { While Amount > 0 do }
          Cmp Amount, 0
          JLE @Exit
          Cmp Number, 0
          JLE @Exit
          ClD
          Mov ESi, Self
          Mov EAx, Position
          MovZX EBx, [ ESi ].VESA_Screen_Type.X_Area
          Dec EAx
          LEA EDx, [ EBx * Image_Element_Size ]
          Mov EBx, Hold
          @My_Repeat:
         { Set_Line( Area[ Position ], Hold^, Number ) }
          Mov ESi, Area
          Mov ECx, Number
          LEA ESi, [ ESi + EAx * Image_Element_Size ]
          Mov EDi, EBx
          Rep
            MovSD
         { Get_Next_Address( Hold ) }
          Add EBx, EDx
         { Position := Position + NX_Area }
          Add EAx, NX_Area
         { Dec Amount }
          Dec Amount
          JG @My_Repeat
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { While Amount > 0 do }
          Cmp Amount, 0
          JLE @Exit
          Cmp Number, 0
          JLE @Exit
          Mov RSi, Self
          Mov EAx, Position
          MovZX RBx, [ RSi ].VESA_Screen_Type.X_Area
          LEA RAx, [ EAx - 1 ]
          LEA RDx, [ RBx * Image_Element_Size ]
          Mov RBx, Hold
          MovZX R8, NX_Area
          ClD
          @My_Repeat:
         { Set_Line( Area[ Position ], Hold^, Number ) }
          Mov ECx, Number
          Mov RSi, Area
          LEA RCx, [ ECx ]
          LEA RSi, [ RSi + RAx * Image_Element_Size ]
          Mov RDi, RBx
         {$IfDef Faster}
          SAR RCx, 1
          JNC @Skip_DWord
          MovSD
          @Skip_DWord:
          JRCxZ @Over
          Rep
            MovSQ
          @Over:
         {$Else}
          Rep
            MovSD
         {$EndIf}
         { Get_Next_Address( Hold ) }
          Add RBx, RDx
         { Position := Position + NX_Area }
          Add RAx, R8
         { Dec Amount }
          Dec Amount
          JG @My_Repeat
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* While Amount > 0 do *)
          LdR R0, Amount
          Cmp R0, #0
          BLE .LOut
          LdR R1, Number
          Cmp R1, #0
          BLE .LOut
          LdR R2, Position
          LdR R5, __Self
          Sub R2, R2, #1
          LdRH R6, [ R5, VESA_Screen_Type.X_Area ]
          LdR R4, Hold
          LSL R7, R6, #2
          LdR R8, NX_Area
          LdR R9, Area
          .LRepeat:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          LdR R1, Number
          Add R3, R9, R2, LSL #2
          Mov R5, R4
          .Loop:
          LdR R6, [ R3 ], #4
          SubS R1, R1, #1
          StR R6, [ R5 ], #4
          BGt .Loop
          .LDone:
         (* Get_Next_Address( Hold ) *)
          Add R4, R4, R7
         (* Position := Position + NX_Area *)
          Add R2, R2, R8
         (* Dec( Amount ) *)
          SubS R0, R0, #1
          BGt .LRepeat
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
         (* While Amount > 0 do *)
          LdRSW X0, Amount
          Cmp X0, XZR
          B.LE .LOut
          LdR W1, Number
          Cmp W1, WZR
          B.LE .LOut
          LdR W2, Position
          LdR X5, __Self
          Sub X2, X2, #1
          LdRH W6, [ X5, VESA_Screen_Type.X_Area ]
          LdR X4, Hold
          LSL X7, X6, #2
          LdRSW X8, NX_Area
          LdR X9, Area
          LdR W10, Number
          .LRepeat:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          Add X3, X9, X2, LSL #2
          Mov W1, W10
          Mov X5, X4
          TBZ W1, #0, .LOver1
          LdR W6, [ X3 ], #4
          StR W6, [ X5 ], #4
          Sub W1, W1, #1
          .LOver1:
          CBZ W1, .LOver2
          .Loop:
          LdR X6, [ X3 ], #8
          StR X6, [ X5 ], #8
          SubS W1, W1, #2
          B.Gt .Loop
          .LOver2:
         (* Get_Next_Address( Hold ) *)
          Add X4, X4, X7
         (* Position := Position + NX_Area *)
          Add X2, X2, X8
         (* Dec( Amount ) *)
          SubS X0, X0, #1
          B.Gt .LRepeat
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'W10' ];
{$Else}
        Asm
         (* While Amount > 0 do *)
          LdR W0, Amount
          LdR W1, Number
          Cmp W0, WZR
          B.LE .LOut
          Cmp W1, WZR
          B.LE .LOut
          LdR W2, Position
          LdR X5, __Self
          Sub X2, X2, #1
          LdRH W6, [ X5, VESA_Screen_Type.X_Area ]
          LdR X4, Hold
          LSL X7, X6, #2
          LdRSW X8, NX_Area
          LdR X9, Area
          LdR W10, Number
          .LRepeat:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          Add X3, X9, X2, LSL #2
          Mov W1, W10
          Mov X5, X4
          TBZ W1, #0, .LOver1
          LdR W6, [ X3 ], #4
          Sub W1, W1, #1
          StR W6, [ X5 ], #4
          .LOver1:
          TBZ W1, #1, .LOver2
          LdR X6, [ X3 ], #8
          Sub W1, W1, #2
          StR X6, [ X5 ], #8
          .LOver2:
          CBZ W1, .LOver3
          .Loop:
          LdP X6, X11, [ X3 ], #16
          SubS W1, W1, #4
          StP X6, X11, [ X5 ], #16
          B.Gt .Loop
          .LOver3:
         (* Get_Next_Address( Hold ) *)
          Add X4, X4, X7
         (* Position := Position + NX_Area *)
          Add X2, X2, X8
         (* Dec( Amount ) *)
          SubS W0, W0, #1
          B.Gt .LRepeat
          .LOut:
        End [ 'W0', 'W1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'W10', 'X11' ];
{$EndIf}
       {$Else}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Set finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal set image.

    This procedure copies the image to the screen
    at the specified coordinates taking care to
    clip the image area off the screen if any.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VESA_Screen_Type.Internal_Set_Image';
      Var
        Hold: Pointer;
        First,
        Right,
        Width,
        Length,
        Bottom,
        Height: LongInt;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right >= X_Area
          then
            Right := Pred( X_Area );
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            First := 1;
        If Bottom >= Y_Area
          then
            Bottom := Pred( Y_Area );
        If Top < VESA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := VESA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Length := Succ( Right - Left );
        If Adjustment
          then
            Dec( Length );
        If ( Height > 0 ) and ( Length > 0 )
          then
            Begin
             { Set the image }
              Hold := Get_Address( Top, Left );
              Internal_Set( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Get line.

    This procedure reads a row of data off the
    screen and returns it in the given array.

*************************************************)

    Procedure VESA_Screen_Type.Get_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Stuff: DImage_Type absolute Source;
        Destination_Stuff: DImage_Type absolute Destination;
        My_Alpha_Integer: LongInt absolute My_Alpha;
        Temporary: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line starting' );
       {$EndIf}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            Temporary := LongInt( Destination_Stuff[ Indexer ] ) or My_Alpha_Integer;
            Source_Stuff[ Indexer ] := Image_Element( Temporary );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        Mov EDi, Source
        Mov ESi, Destination
        JECxZ !Done
        Mov EDx, My_Alpha
        ClD
        !Big_Repeat:
        LodSD
        Or EAx, EDx
        StoSD
        Loop !Big_Repeat
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ECx, Length
          Mov EDi, Source
          Mov ESi, Destination
          JECxZ @Done
          Mov EDx, My_Alpha
          ClD
          @Big_Repeat:
          LodSD
          Or EAx, EDx
          StoSD
          Loop @Big_Repeat
          @Done:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Source_Stuff: DImage_Type absolute Source;
        Destination_Stuff: DImage_Type absolute Destination;
        My_Alpha_Integer: LongInt absolute My_Alpha;
       {$IfDef AMD64}
        My_Alpha_Local: Image_Element;
       {$EndIf}
       {$IfDef Arm}
        My_Alpha_Local: Image_Element;
       {$EndIf}
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        My_Alpha_Local := My_Alpha;
        Asm
          XOr RCx, RCx
          Mov RDi, Source
          Mov ECx, Length
          Mov RSi, Destination
          JRCxZ @Done
          Mov EDx, My_Alpha_Local
          ClD
          @Repeat1:
         {$IfDef PreFetch}
          PreFetch [ RSi + 32 ]
          PreFetchW [ RDi + 32 ]
         {$EndIf}
          LodSD
          Or EAx, EDx
          StoSD
          Loop @Repeat1
          @Done:
        End [ 'RAx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        My_Alpha_Local := My_Alpha;
        Asm
          LdR R0, Length
          Cmp R0, #0
          BLE .LDone
          LdR R1, Source
          LdR R2, Destination
          LdR R3, My_Alpha_Local
          .Loop:
          LdR R4, [ R2 ], #4
          OrR R5, R4, R3
          SubS R0, R0, #1
          StR R5, [ R1 ], #4
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        My_Alpha_Local := My_Alpha;
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          LdR W3, My_Alpha_Local
          CBZ W0, .LDone
          .Loop:
          LdR W4, [ X2 ], #4
          OrR W5, W4, W3
          SubS W0, W0, #1
          StR W5, [ X1 ], #4
          B.Gt .Loop
          .LDone:
        End [ 'W0', 'X1', 'X2', 'W3', 'W4', 'W5' ];
       {$Else}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            Source_Stuff[ Indexer ] := Image_Element( LongInt( Destination_Stuff[ Indexer ] ) or My_Alpha_Integer );
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal get.

    This procedure read the pixel black off the
    screen and returns it in the image structure
    from the predetermined location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Get( Var Area: DImage_Type; Hold: Pointer; Number,
                                             Position: Word_Type; NX_Area, Amount: LongInt );
      Const
        Title = 'VESA_Screen_Type.Internal_Get';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Amount > 0
          then
            Repeat
              Get_Line( Area[ Position ], Hold^, Number );
              Get_Next_Address( Hold );
              Inc( Position, NX_Area );
              Dec( Amount );
            Until Amount < 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Internal get image.

    This procedure attempts to read the image area
    off of the screen at the specified coordinates
    and return it.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VESA_Screen_Type.Internal_Get_Image';
      Var
        Hold: Pointer;
        Right,
        Bottom,
        Temporary: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > X_Area
          then
            Right := X_Area;
        If Bottom > Y_Area
          then
            Bottom := Y_Area;
        If Left > Right
          then
            Begin
              Temporary := Left;
              Left := Right;
              Right := Temporary;
            End;
        If Top > Bottom
          then
            Begin
              Temporary := Top;
              Top := Bottom;
              Bottom := Temporary;
            End;
        Initialize_Get( Image.Image_Area^, Image.X_Area, Bottom - Top );
       { Get the image }
        Hold := Get_Address( Top, Left );
        Internal_Get( Image.Image_Area^, Hold, Succ( Right - Left ), 1, Image.X_Area, Bottom - Top );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Put line.

    This procedure attemtps to copy the row of
    image information onto the screen at the
    specifed location, taking care to skip all of
    the transparent pixel values.

*************************************************)

    Procedure VESA_Screen_Type.Put_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Stuff: DImage_Type absolute Source;
        Destination_Stuff: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            If Source_Stuff[ Indexer ].Alpha <> 0
              then
                Internal_Blend_Color( Destination_Stuff[ Indexer ], Source_Stuff[ Indexer ] );
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Blend_Destination: LongInt;
      Asm
        Mov ECx, Length
        Mov ESi, Source
        JECxZ !Exit
        Mov EDi, Destination
        ClD
        !My_Repeat:
        MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
        Test Al, Al
        JZ !Skip1
        Cmp Al, $FF
        JNE !Skip2
        MovSD
        Loop !My_Repeat
        Jmp !Exit
        !Skip2:
        PushAD
       { Blend_Destination := $100 - Blend_Source }
        Mov Bx, $100
       { Blend_Source := Source.Alpha }
        Mov Cl, Al
        Sub Bx, Ax
       { Destination.Alpha := Source.Alpha }
        Mov [ EDi ].Image_Element.Alpha, Al
        Mov Ch, Bl
       { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Red
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Red
        Mul Ch
        Add Bx, Ax
       { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Blue
       { Destination.Red := byte( Calculate_Red shr 8 ) }
        Mov [ EDi ].Image_Element.Red, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Blue
        Mul Ch
        Add Bx, Ax
       { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Green
       { Destination.Blue := byte( Calculate_Blue shr 8 ) }
        Mov [ EDi ].Image_Element.Blue, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Green
        Mul Ch
        Add Bx, Ax
       { Destination.Green := byte( Calculate_Green shr 8 ) }
        Mov [ EDi ].Image_Element.Green, Bh
        PopAD
        !Skip1:
        Add ESi, Image_Element_Size
        Add EDi, Image_Element_Size
        Loop !My_Repeat
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
        Asm
          PushAD
          Mov ECx, Length
          Mov ESi, Source
          JECxZ @Exit
          Mov EDi, Destination
          ClD
          @My_Repeat:
          MovZX EAx, [ ESi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JNE @Skip2
          MovSD
          Loop @My_Repeat
          Jmp @Exit
          @Skip2:
          Push ECx
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          Pop ECx
          @Skip1:
          Add ESi, Image_Element_Size
          Add EDi, Image_Element_Size
          Loop @My_Repeat
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Source_Stuff: DImage_Type absolute Source;
        Destination_Stuff: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          XOr RCx, RCx
          Mov ECx, Length
          Mov RSi, Source
          JRCxZ @Exit
          Mov RDi, Destination
          ClD
          @My_Repeat:
          MovZX EAx, [ RSi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JNE @Skip2
          MovSD
          Loop @My_Repeat
          Jmp @Exit
          @Skip2:
          Push RCx
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Red
          MovZX EAx, [ RSi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, [ RSi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, [ RSi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ RDi ].Image_Element.Green, Ah
          Pop RCx
          @Skip1:
          Add RSi, Image_Element_Size
          Add RDi, Image_Element_Size
         {$IfDef Prefetch}
          PreFetch [ RSi + 32 ]
          PreFetch [ RDi + 32 ]
         {$EndIf}
          Loop @My_Repeat
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LExit
          .LRepeat:
          LdRB R3, [ R1, Image_Element.Alpha ]
          Cmp R3, #0
          BEq .LSkip1
          Cmp R3, #0xFF
          BNE .LSkip2
          LdR R4, [ R1 ], #4
          StR R4, [ R2 ], #4
          SubS R0, R0, #1
          BGt .LRepeat
          B .LExit
          .LSkip2:
         (* Blend_Destination := $100 - Source.Alpha *)
          RSb R4, R3, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB R3, [ R2, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R5, [ R1, Image_Element.Red ]
          LdRB R7, [ R2, Image_Element.Red ]
          Mul R6, R5, R3
          MLA R6, R4, R7, R6
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R6, R6, #8
          StRB R6, [ R2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R5, [ R1, Image_Element.Blue ]
          LdRB R7, [ R2, Image_Element.Blue ]
          Mul R6, R5, R3
          MLA R6, R4, R7, R6
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R6, R6, #8
          StRB R6, [ R2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R5, [ R1, Image_Element.Green ]
          LdRB R7, [ R2, Image_Element.Green ]
          Mul R6, R5, R3
          MLA R6, R4, R7, R6
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R6, R6, #8
          StRB R6, [ R2, Image_Element.Green ]
          .LSkip1:
          Add R1, R1, #4
          Add R2, R2, #4
          SubS R0, R0, #1
          BGt .LRepeat
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          CBZ W0, .LExit
          .LRepeat:
          LdRB W3, [ X1, Image_Element.Alpha ]
          CBZ W3, .LSkip1
          Cmp W3, #0xFF
          B.NE .LSkip2
          LdR W4, [ X1 ], #4
          StR W4, [ X2 ], #4
          SubS W0, W0, #1
          B.Gt .LRepeat
          B .LExit
          .LSkip2:
         {$IfDef Faster2}
          LdR S0, [ X1 ]
          Mov W4, #0x100
          LdR S1, [ X2 ]
          Sub W4, W4, W3
         {$IfDef Neon}
          Dup V2.8B, W3              (* Blend_Source *)
          Dup V3.8B, W4              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C62  (* Dup V2.8B,W3 *)
          .Long 0x0E010C83  (* Dup V3.8B,W4 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X2 ]
          StRB W3, [ X2, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Source.Alpha *)
          Mov W4, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB W3, [ X2, Image_Element.Alpha ]
          Sub W4, W4, W3
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W5, [ X1, Image_Element.Red ]
          LdRB W7, [ X2, Image_Element.Red ]
          Mul W6, W5, W3
          MAdd W6, W7, W4, W6
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W6, W6, #8
          StRB W6, [ X2, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W5, [ X1, Image_Element.Blue ]
          LdRB W7, [ X2, Image_Element.Blue ]
          Mul W6, W5, W3
          MAdd W6, W7, W4, W6
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W6, W6, #8
          StRB W6, [ X2, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W5, [ X1, Image_Element.Green ]
          LdRB W7, [ X2, Image_Element.Green ]
          Mul W6, W5, W3
          MAdd W6, W7, W4, W6
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W6, W6, #8
          StRB W6, [ X2, Image_Element.Green ]
         {$EndIf}
          .LSkip1:
          Add X1, X1, #4
          Add X2, X2, #4
          SubS W0, W0, #1
          B.Gt .LRepeat
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            If Source_Stuff[ Indexer ].Alpha <> 0
              then
                Internal_Blend_Color( Destination_Stuff[ Indexer ], Source_Stuff[ Indexer ] );
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal put.

    This procedure attempts to copy the given
    image to the screen (skipping the transparent
    pixels) at the specified location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Put( Var Area: DImage_Type; Hold: Pointer; Number,
                                             Position: Word_Type; NX_Area, Amount: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Source_Pointer: Pointer;
        Source_Add,
        Destination_Add,
        Blend_Destination: LongInt;
      Asm
       { Source_Pointer := Addr( Area[ Position ] ) }
        Mov EAx, Position
        Mov ECx, Image_Element_Size
        Dec EAx
        Mul ECx
        Mov ESi, Self
        Add EAx, Area
        Mov Source_Pointer, EAx
       { Source_Add := NX_Area * Image_Element_Size }
        Mov EAx, NX_Area
        Mul ECx
        Mov Source_Add, EAx
       { Destination_Add := X_Area * Image_Element_Size }
        MovZX EAx, word ptr [ ESi ].VESA_Screen_Type.X_Area
        Mul ECx
       { If Amount > 0 then }
        Cmp dword ptr Amount, 0
        Mov Destination_Add, EAx
        JLE !Finished
        ClD
       { Repeat }
        !My_Repeat1:
       { Put_Line( Source_Pointer^, Hold^, Number ) }
        Mov ECx, Number
        Mov ESi, Source_Pointer
        Mov EDi, Hold
        JECxZ !Exit
        !My_Repeat2:
        MovZX EAx, byte ptr [ ESi ].Image_Element.Alpha
        Test Al, Al
        JZ !Skip1
        Cmp Al, $FF
        JNE !Skip2
        MovSD
        Loop !My_Repeat2
        Jmp !Exit
        !Skip2:
        Push ECx
       { Blend_Destination := $100 - Blend_Source }
        Mov Bx, $100
       { Blend_Source := Source.Alpha }
        Mov Cl, Al
        Sub Bx, Ax
       { Destination.Alpha := Source.Alpha }
        Mov [ EDi ].Image_Element.Alpha, Al
        Mov Ch, Bl
       { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Red
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Red
        Mul Ch
        Add Bx, Ax
       { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Blue
       { Destination.Red := byte( Calculate_Red shr 8 ) }
        Mov [ EDi ].Image_Element.Red, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Blue
        Mul Ch
        Add Bx, Ax
       { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
        Mov Al, [ ESi ].Image_Element.Green
       { Destination.Blue := byte( Calculate_Blue shr 8 ) }
        Mov [ EDi ].Image_Element.Blue, Bh
        Mul Cl
        Mov EBx, EAx
        Mov Al, [ EDi ].Image_Element.Green
        Mul Ch
        Add Bx, Ax
       { Destination.Green := byte( Calculate_Green shr 8 ) }
        Mov [ EDi ].Image_Element.Green, Bh
        Pop ECx
        !Skip1:
        Add ESi, Image_Element_Size
        Add EDi, Image_Element_Size
        Loop !My_Repeat2
        !Exit:
       { Get_Next_Address( Hold ) }
        Mov EAx, Destination_Add
       { Position := Position + NX_Area }
        Mov EBx, Source_Add
        Add Hold, EAx
        Add Source_Pointer, EBx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount <= 0 }
        JG !My_Repeat1
        !Finished:
      End;
     {$Else}
      Var
        Source_Pointer: Pointer;
        Source_Add,
        Destination_Add: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        Asm
          PushAD
         { Source_Pointer := Addr( Area[ Position ] ) }
          Mov EAx, Position
          Dec EAx
          LEA EAx, [ EAx * Image_Element_Size ]
          Mov ESi, Self
          Add EAx, Area
          Mov Source_Pointer, EAx
         { Source_Add := NX_Area * Image_Element_Size }
          Mov EAx, NX_Area
          LEA EAx, [ EAx * Image_Element_Size ]
          Mov Source_Add, EAx
         { Destination_Add := X_Area * Image_Element_Size }
          MovZX EAx, [ ESi ].VESA_Screen_Type.X_Area
          LEA EAx, [ EAx * Image_Element_Size ]
         { If Amount > 0 then }
          Cmp dword ptr Amount, 0
          Mov Destination_Add, EAx
          JLE @Finished
          ClD
         { Repeat }
          @My_Repeat1:
         { Put_Line( Source_Pointer^, Hold^, Number ) }
          Mov ECx, Number
          Mov ESi, Source_Pointer
          Mov EDi, Hold
          JECxZ @Exit
          @My_Repeat2:
          MovZX EAx, [ ESi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JNE @Skip2
          MovSD
          Loop @My_Repeat2
          Jmp @Exit
          @Skip2:
          Push ECx
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ EDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Red
          MovZX EAx, [ ESi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ EDi ].Image_Element.Red, Ah
          MovZX EAx, [ ESi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ EDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ EDi ].Image_Element.Blue, Ah
          MovZX EAx, [ ESi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ EDi ].Image_Element.Green, Ah
          Pop ECx
          @Skip1:
          Add ESi, Image_Element_Size
          Add EDi, Image_Element_Size
          Loop @My_Repeat2
          @Exit:
         { Get_Next_Address( Hold ) }
          Mov EAx, Destination_Add
         { Position := Position + NX_Area }
          Mov EBx, Source_Add
          Add Hold, EAx
          Add Source_Pointer, EBx
         { Dec( Amount ) }
          Dec dword ptr Amount
         { Until Amount <= 0 }
          JG @My_Repeat1
          @Finished:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Source_Pointer := Addr( Area[ Position ] ) }
          Mov EAx, Position
          Mov R9d, Amount
          Dec EAx
          LEA RAx, [ EAx * Image_Element_Size ]
          Mov RSi, Self
          Add RAx, Area
          Mov R10, RAx
         { Source_Add := NX_Area * Image_Element_Size }
          Mov EAx, NX_Area
          LEA RAx, [ EAx * Image_Element_Size ]
          Mov R13, RAx
         { Destination_Add := X_Area * Image_Element_Size }
          MovZX RAx, [ RSi ].VESA_Screen_Type.X_Area
          Mov R8, Hold
          LEA RAx, [ RAx * Image_Element_Size ]
         { If Amount > 0 then }
          Test R9d, R9d
          Mov R12, RAx
          JLE @Finished
          ClD
         { Repeat }
         {$IfDef PreFetch}
          PreFetch [ R8 + 32 ]
          PreFetch [ R10 + 32 ]
         {$EndIf}
          @My_Repeat1:
         { Put_Line( Source_Pointer^, Hold^, Number ) }
          XOr RCx, RCx
          Mov RSi, R10
          Mov ECx, Number
          Mov RDi, R8
          JRCxZ @Exit
          @My_Repeat2:
          MovZX EAx, [ RSi ].Image_Element.Alpha
          Test Al, Al
          JZ @Skip1
          Cmp Al, $FF
          JNE @Skip2
          MovSD
          Loop @My_Repeat2
          Jmp @Exit
          @Skip2:
          Mov R11, RCx
         {$IfDef Faster}
          Mov EBx, $100
          PMovZXBD Xmm0, [ RSi ]
          Sub EBx, EAx
          PMovZXBD Xmm2, [ RDi ]
          MovD Xmm1, EAx
          MovD Xmm3, EBx
          PShufD Xmm1, Xmm1, 0
          PShufD Xmm3, Xmm3, 0
          PMulLD Xmm0, Xmm1
          PMulLD Xmm2, Xmm3
          PAddD Xmm0, Xmm2
          Mov [ RDi ].Image_Element.Alpha, Al
          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
         {$Else}
          Mov EBx, $100
         { Blend_Source := Source.Alpha }
          Mov ECx, EAx
         { Destination.Alpha := Source.Alpha }
          Mov [ RDi ].Image_Element.Alpha, Al
          Sub EBx, EAx
         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Red
          MovZX EAx, [ RSi ].Image_Element.Red
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Blue
         { Destination.Red := byte( Calculate_Red shr 8 ) }
          Mov [ RDi ].Image_Element.Red, Ah
          MovZX EAx, [ RSi ].Image_Element.Blue
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
          MovZX EDx, [ RDi ].Image_Element.Green
         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
          Mov [ RDi ].Image_Element.Blue, Ah
          MovZX EAx, [ RSi ].Image_Element.Green
          IMul EDx, EBx
          IMul EAx, ECx
          Add EAx, EDx
         { Destination.Green := byte( Calculate_Green shr 8 ) }
          Mov [ RDi ].Image_Element.Green, Ah
         {$EndIf} {Faster}
          Mov RCx, R11
          @Skip1:
          Add RSi, Image_Element_Size
          Add RDi, Image_Element_Size
         {$IfDef PreFetch }
          Prefetch [ RSi + 32 ]
          Prefetch [ RDi + 32 ]
         {$EndIf}
          Loop @My_Repeat2
          @Exit:
         { Get_Next_Address( Hold ) }
          Add R8, R12
         { Position := Position + NX_Area }
          Add R10, R13
         {$IfDef PreFetch}
          PreFetch [ R8 + 32 ]
          PreFetch [ R10 + 32 ]
         {$EndIf}
         { Dec( Amount ) }
          Dec R9d
         { Until Amount <= 0 }
          JG @My_Repeat1
          @Finished:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
              'R11', 'R12', 'R13', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Source_Pointer := Addr( Area[ Position ] ) *)
          LdR R1, Position
          LdR R2, Area
          Mov R3, Image_Element_Size
          Sub R1, R1, #1
          LdR R5, __Self
          MlA R7, R1, R3, R2
         (* Source_Add := NX_Area * Image_Element_Size *)
          LdR R1, NX_Area
          Mul R8, R1, R3
         (* Destination_Add := X_Area * Image_Element_Size *)
          LdRH R1, [ R5, VESA_Screen_Type.X_Area ]
          Mul R9, R1, R3
         (* If Amount > 0 then *)
          LdR R0, Amount
          Cmp R0, #0
          BLE .LFinished
         (* Repeat *)
          .LRepeat1:
         (* Put_Line( Source_Pointer^, Hold^, Number ) *)
          LdR R3, Number
          Mov R5, R7
          LdR R6, Hold
          Cmp R3, #0
          BEq .LExit
          .LRepeat2:
          LdRB R1, [ R5, Image_Element.Alpha ]
          Cmp R1, #0
          BEq .LSkip1
          Cmp R1, #0xFF
          BNE .LSkip2
          LdR R0, [ R5 ], #4
          StR R0, [ R6 ], #4
          SubS R3, R3, #1
          BGt .LRepeat2
          B .LExit
          .LSkip2:
         (* Blend_Destination := $100 - Source.Alpha *)
          RSb R2, R1, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB R1, [ R6, Image_Element.Alpha ]
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Red ]
          LdRB R4, [ R6, Image_Element.Red ]
          Mul R0, R0, R1
          MLA R0, R4, R2, R0
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR R0, R0, #8
          StRB R0, [ R6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Blue ]
          LdRB R4, [ R6, Image_Element.Blue ]
          Mul R0, R0, R1
          MLA R0, R4, R2, R0
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR R0, R0, #8
          StRB R0, [ R6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB R0, [ R5, Image_Element.Green ]
          LdRB R4, [ R6, Image_Element.Green ]
          Mul R0, R0, R1
          MLA R0, R4, R2, R0
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR R0, R0, #8
          StRB R0, [ R6, Image_Element.Green ]
          .LSkip1:
          Add R5, R5, #4
          Add R6, R6, #4
          SubS R3, R3, #1
          BGt .LRepeat2
          .LExit:
         (* Get_Next_Address( Hold ) *)
          LdR R0, Hold
          Add R0, R0, R9
          StR R0, Hold
         (* Position := Position + NX_Area *)
          Add R7, R7, R8
         (* Dec( Amount ) *)
          LdR R0, Amount
          SubS R0, R0, #1
          StR R0, Amount
         (* Until Amount <= 0 *)
          BGt .LRepeat1
          .LFinished:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
         (* Source_Pointer := Addr( Area[ Position ] ) *)
          LdR W1, Position
          LdR X2, Area
          Mov X3, Image_Element_Size
          Sub X1, X1, #1
          LdR X5, __Self
          MAdd X7, X1, X3, X2
         (* Source_Add := NX_Area * Image_Element_Size *)
          LdRSW X1, NX_Area
          Mul X8, X1, X3
         (* Destination_Add := X_Area * Image_Element_Size *)
          LdRH W1, [ X5, VESA_Screen_Type.X_Area ]
          Mul X9, X1, X3
         (* If Amount > 0 then *)
          LdR W10, Amount
          LdR W11, Number
          Cmp W10, WZR
          B.LE .LFinished
          CBZ W11, .LFinished
          LdR X12, Hold
         (* Repeat *)
          .LRepeat1:
         (* Put_Line( Source_Pointer^, Hold^, Number ) *)
          Mov W3, W11
          Mov X5, X7
          Mov X6, X12
          .LRepeat2:
          LdRB W1, [ X5, Image_Element.Alpha ]
          CBZ W1, .LSkip1
          Cmp W1, #0xFF
          B.NE .LSkip2
          LdR W0, [ X5 ], #4
          StR W0, [ X6 ], #4
          SubS W3, W3, #1
          B.Gt .LRepeat2
          B .LExit
          .LSkip2:
         {$IfDef Faster2}
          LdR S0, [ X5 ]  (* Source *)
          Mov W2, #0x100
          LdR S1, [ X6 ]  (* Destination *)
          Sub W2, W2, W1
         {$IfDef Neon}
          Dup V2.8B, W1              (* Blend_Source *)
          Dup V3.8B, W2              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C22  (* Dup V2.8B,W1 *)
          .Long 0x0E010C43  (* Dup V3.8B,W2 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X6 ]
          StRB W1, [ X6, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Source.Alpha *)
          Mov W2, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB W1, [ X6, Image_Element.Alpha ]
          Sub W2, W2, W1
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Red ]
          LdRB W4, [ X6, Image_Element.Red ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Blue ]
          LdRB W4, [ X6, Image_Element.Blue ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Green ]
          LdRB W4, [ X6, Image_Element.Green ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Green ]
         {$EndIf} {Faster}
          .LSkip1:
          Add X5, X5, #4
          Add X6, X6, #4
          SubS W3, W3, #1
          B.Gt .LRepeat2
          .LExit:
         (* Get_Next_Address( Hold ) *)
          Add X12, X12, X9
         (* Position := Position + NX_Area *)
          Add X7, X7, X8
         (* Dec( Amount ) *)
          SubS W10, W10, #1
         (* Until Amount <= 0 *)
          B.Gt .LRepeat1
          .LFinished:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9',
              'W10', 'W11', 'X12', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
{$Else}
        Asm
         (* Source_Pointer := Addr( Area[ Position ] ) *)
          LdR W1, Position
          LdR X2, Area
          Mov X3, Image_Element_Size
          Sub W1, W1, #1
          LdR X5, __Self
          UMAddL X7, W1, W3, X2
         (* Source_Add := NX_Area * Image_Element_Size *)
          LdRSW X1, NX_Area
          Mul X8, X1, X3
         (* Destination_Add := X_Area * Image_Element_Size *)
          LdRH W1, [ X5, VESA_Screen_Type.X_Area ]
          Mul X9, X1, X3
         (* If Amount > 0 then *)
          LdR W10, Amount
          LdR W11, Number
          Cmp W10, WZR
          B.LE .LFinished
          CBZ W11, .LFinished
          LdR X12, Hold
         (* Repeat *)
          .LRepeat1:
         (* Put_Line( Source_Pointer^, Hold^, Number ) *)
          Mov W3, W11
          Mov X5, X7
          Mov X6, X12
          .LRepeat2:
          LdRB W1, [ X5, Image_Element.Alpha ]
          CBZ W1, .LSkip1
          Cmp W1, #0xFF
          B.NE .LSkip2
          LdR W0, [ X5 ], #4
          SubS W3, W3, #1
          StR W0, [ X6 ], #4
          B.Gt .LRepeat2
          B .LExit
          .LSkip2:
         {$IfDef Faster2}
          LdR S0, [ X5 ]
          Mov W2, #0x100
          LdR S1, [ X6 ]
          Sub W2, W2, W1
         {$IfDef Neon}
          Dup V2.8B, W1              (* Blend_Source *)
          Dup V3.8B, W2              (* Blend_Destination *)
          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
          UMulL V1.8H, V1.8B, V3.8B  (* Destination * Blend_Destination *)
          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
         {$Else}
          .Long 0x0E010C22  (* Dup V2.8B,W1 *)
          .Long 0x0E010C43  (* Dup V3.8B,W2 *)
          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
         {$EndIf}
          StR S0, [ X6 ]
          StRB W1, [ X6, Image_Element.Alpha ]
         {$Else}
         (* Blend_Destination := $100 - Source.Alpha *)
          Mov W2, #0x100
         (* Destination.Alpha := Source.Alpha *)
          StRB W1, [ X6, Image_Element.Alpha ]
          Sub W2, W2, W1
         (* Calculate_Red := ( Source.Red * Source.Alpha ) + ( Destination.Red * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Red ]
          LdRB W4, [ X6, Image_Element.Red ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Red ]
         (* Calculate_Blue := ( Source.Blue * Source.Alpha ) + ( Destination.Blue * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Blue ]
          LdRB W4, [ X6, Image_Element.Blue ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Blue ]
         (* Calculate_Green := ( Source.Green * Source.Alpha ) + ( Destination.Green * Blend_Destination ) *)
          LdRB W0, [ X5, Image_Element.Green ]
          LdRB W4, [ X6, Image_Element.Green ]
          Mul W0, W0, W1
          MAdd W0, W4, W2, W0
         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
          LSR W0, W0, #8
          StRB W0, [ X6, Image_Element.Green ]
         {$EndIf} {Faster}
          .LSkip1:
          Add X5, X5, #4
          Add X6, X6, #4
          SubS W3, W3, #1
          B.Gt .LRepeat2
          .LExit:
         (* Get_Next_Address( Hold ) *)
          Add X12, X12, X9
         (* Position := Position + NX_Area *)
          Add X7, X7, X8
         (* Dec( Amount ) *)
          SubS W10, W10, #1
         (* Until Amount <= 0 *)
          B.Gt .LRepeat1
          .LFinished:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9',
              'W10', 'W11', 'X12', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
{$EndIf}
       {$Else}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal put image.

    This procedure attempts to copy the given image
    at the specified coordinates while taking care
    to skip the transparent pixels.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VESA_Screen_Type.Internal_Put_Image';
      Var
        Hold: Pointer;
        Right,
        Bottom,
        Length,
        Height,
        My_X_Size: LongInt;
        First: Word_Type;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right >= X_Area
          then
            Right := Pred( X_Area );
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            First := 1;
        If Bottom >= Y_Area
          then
            Bottom := Pred( Y_Area );
        If Top < VESA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              My_X_Size := Image.X_Area;
              Dec( First, ( My_X_Size * Pred( Top ) ) );
              Top := VESA_Min_Y;
            End
          else
            Height := Bottom - Top;
        Length := Succ( Right - Left );
        If Adjustment
          then
            Dec( Length );
        If ( Height > 0 ) and ( Length > 0 )
          then
            Begin
             { Put the image }
              Hold := Get_Address( Top, Left );
              Internal_Put( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Exchange line.

    This procedure attempts to exchange a row of
    pixels with those of the supplied row taking
    care to skip the transparent pixels in both
    area.

*************************************************)

    Procedure VESA_Screen_Type.Exchange_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        My_Source: DImage_Type absolute Source;
        My_Destination: DImage_Type absolute Destination;
        Indexer: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            If ( My_Source[ Indexer ].Alpha <> 0 ) and ( My_Destination[ Indexer ].Alpha <> 0 )
              then
                Begin
                  Temporary := My_Source[ Indexer ];
                  My_Source[ Indexer ] := My_Destination[ Indexer ];
                  My_Destination[ Indexer ] := Temporary;
                End;
            Inc( Indexer );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ECx, Length
        Mov EDi, Destination
        Mov ESi, Source
        JECxZ !Done
        !Big_Repeat:
        Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
        JE !Skip
        Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
        JE !Skip
        Mov EAx, [ ESi ]
        XChg EAx, [ EDi ]
        Mov [ ESi ], EAx
        !Skip:
        Add EDi, Image_Element_Size
        Add ESi, Image_Element_Size
        Loop !Big_Repeat
        !Done:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          Mov EDi, Destination
          Mov ESi, Source
          JECxZ @Done
          @Big_Repeat:
          Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
          JE @Skip
          Mov EAx, [ ESi ]
          XChg EAx, [ EDi ]
          Mov [ ESi ], EAx
          @Skip:
          Add EDi, Image_Element_Size
          Add ESi, Image_Element_Size
          Loop @Big_Repeat
          @Done:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        My_Source: DImage_Type absolute Source;
        My_Destination: DImage_Type absolute Destination;
        Temporary: Image_Element;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RBx, Image_Element_Size
          Mov ECx, Length
          Mov RDi, Destination
          LEA RCx, [ ECx ]
          Mov RSi, Source
          JRCxZ @Done
         {$IfDef Prefetch}
          Prefetch [ RDi + RBx ]
          Prefetch [ RSi + RBx ]
         {$EndIf}
          @Big_Repeat:
          Cmp byte ptr [ RSi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ RDi ].Image_Element.Alpha, 0
          JE @Skip
          Mov EAx, [ RSi ]
          XChg EAx, [ RDi ]
          Mov [ RSi ], EAx
          @Skip:
          LEA RDi, [ RDi + RBx ]
          LEA RSi, [ RSi + RBx ]
         {$IfDef Prefetch}
          Prefetch [ RDi + RBx ]
          Prefetch [ RSi + RBx ]
         {$EndIf}
          Loop @Big_Repeat
          @Done:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          Cmp R0, #0
          BEq .LDone
          LdR R1, Source
          LdR R2, Destination
          .Loop1:
          LdRB R3, [ R1, Image_Element.Alpha ]
          LdRB R4, [ R2, Image_Element.Alpha ]
          Cmp R3, #0
          BEq .LSkip
          Cmp R4, #0
          BEq .LSkip
          LdR R3, [ R1 ]
          LdR R4, [ R2 ]
          StR R3, [ R2 ]
          StR R4, [ R1 ]
          .LSkip:
          Add R1, R1, #4
          Add R2, R2, #4
          SubS R0, R0, #1
          BGt .Loop1
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdR X1, Source
          LdR X2, Destination
          CBZ W0, .LDone
          .Loop1:
          LdRB W3, [ X1, Image_Element.Alpha ]
          LdRB W4, [ X2, Image_Element.Alpha ]
          CBZ W3, .LSkip
          CBZ W4, .LSkip
          LdR W3, [ X1 ]
          LdR W4, [ X2 ]
          StR W3, [ X2 ]
          StR W4, [ X1 ]
          .LSkip:
          Add X1, X1, #4
          Add X2, X2, #4
          SubS W0, W0, #1
          B.Gt .Loop1
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Indexer := 1;
        While Indexer <= Length do
          Begin
            If ( My_Source[ Indexer ].Alpha <> 0 ) and ( My_Destination[ Indexer ].Alpha <> 0 )
              then
                Begin
                  Temporary := My_Source[ Indexer ];
                  My_Source[ Indexer ] := My_Destination[ Indexer ];
                  My_Destination[ Indexer ] := Temporary;
                End;
            Inc( Indexer );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal exchange.

    This procedure attempts to exchange the image
    pixels with those on the screen taking care to
    skip transparent ones at the pre-determined
    location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Exchange( Var Area: DImage_Type; Hold: Pointer; Number,
                                                  Position: Word_Type; NX_Area, Amount: LongInt );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Var
        Source_Pointer: Pointer;
        Source_Add,
        Destination_Add: LongInt;
      Asm
       { Source_Pointer := Addr( Area[ Position ] ) }
        Mov EAx, Position
        Mov ECx, Image_Element_Size
        Dec EAx
        Mul ECx
        Mov ESi, Self
        Add EAx, Area
        Mov Source_Pointer, EAx
       { Source_Add := NX_Area * Image_Element_Size }
        Mov EAx, NX_Area
        Mul ECx
        Mov Source_Add, EAx
       { Destination_Add := X_Area * Image_Element_Size }
        MovZX EAx, word ptr [ ESi ].VESA_Screen_Type.X_Area
        Mul ECx
        Mov Destination_Add, EAx
       { If Amount > 0 then }
        Cmp Amount, 0
        ClD
        JLE !Exit
       { Repeat }
        !Repeat1:
       { Exchange_Line( Source_Pointer^, Hold^, Number ) }
        Mov ECx, Number
        Mov EDi, Hold
        Mov ESi, Source_Pointer
        JECxZ !Done
        !Repeat2:
        Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
        JE !Skip
        Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
        JE !Skip
        Mov EAx, [ ESi ]
        XChg EAx, [ EDi ]
        Mov [ ESi ], EAx
        !Skip:
        Add EDi, Image_Element_Size
        Add ESi, Image_Element_Size
        Loop !Repeat2
        !Done:
       { Get_Next_Address( Hold ) }
        Mov EBx, Destination_Add
       { Position := Position + NX_Area }
        Mov EAx, Source_Add
        Add Hold, EBx
        Add Source_Pointer, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount <= 0 }
        JG !Repeat1
        !Exit:
      End;
     {$Else}
      Var
        Source_Pointer: Pointer;
        Source_Add,
        Destination_Add: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        Asm
          PushAD
         { Source_Pointer := Addr( Area[ Position ] ) }
          Mov EAx, Position
          Mov ESi, Self
          Dec EAx
         { Source_Add := NX_Area * Image_Element_Size }
          Mov EBx, NX_Area
          LEA EAx, [ EAx * Image_Element_Size ]
          LEA EBx, [ EBx * Image_Element_Size ]
          Add EAx, Area
         { Destination_Add := X_Area * Image_Element_Size }
          MovZX ECx, [ ESi ].VESA_Screen_Type.X_Area
          Mov Source_Add, EBx
          LEA ECx, [ ECx * Image_Element_Size ]
          Mov Source_Pointer, EAx
          Mov Destination_Add, ECx
         { If Amount > 0 then }
          Cmp Amount, 0
          ClD
          JLE @Exit
         { Repeat }
          @Repeat1:
         { Exchange_Line( Source_Pointer^, Hold^, Number ) }
          Mov ECx, Number
          Mov ESi, Source_Pointer
          Mov EDi, Hold
          JECxZ @Done
          @Repeat2:
          Cmp byte ptr [ ESi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ EDi ].Image_Element.Alpha, 0
          JE @Skip
          Mov EAx, [ ESi ]
          XChg EAx, [ EDi ]
          Mov [ ESi ], EAx
          @Skip:
          Add ESi, Image_Element_Size
          Add EDi, Image_Element_Size
          Loop @Repeat2
          @Done:
         { Get_Next_Address( Hold ) }
          Mov EBx, Destination_Add
         { Position := Position + NX_Area }
          Mov EAx, Source_Add
          Add Hold, EBx
          Add Source_Pointer, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Repeat1
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Source_Pointer := Addr( Area[ Position ] ) }
          Mov EAx, Position
          Mov RSi, Self
          Dec EAx
         { Source_Add := NX_Area * Image_Element_Size }
          Mov EBx, NX_Area
          LEA RAx, [ EAx * Image_Element_Size ]
          LEA RBx, [ EBx * Image_Element_Size ]
          Add RAx, Area
         { Destination_Add := X_Area * Image_Element_Size }
          MovZX RCx, [ RSi ].VESA_Screen_Type.X_Area
          Mov R8, RBx
          LEA RCx, [ RCx * Image_Element_Size ]
          Mov R9, RAx
          Mov R10, RCx
         { If Amount > 0 then }
          Cmp Amount, 0
          JLE @Exit
         {$IfDef PreFetch}
          PreFetch [ R11 ]
          PreFetch [ R9 ]
         {$EndIf}
         { Repeat }
          Mov R11, Hold
          Mov RBx, Image_Element_Size
          ClD
          @Repeat1:
         { Exchange_Line( Source_Pointer^, Hold^, Number ) }
          Mov ECx, Number
          Mov RDi, R11
          LEA RCx, [ ECx ]
          Mov RSi, R9
          JRCxZ @Done
          @Repeat2:
          Cmp byte ptr [ RSi ].Image_Element.Alpha, 0
          JE @Skip
          Cmp byte ptr [ RDi ].Image_Element.Alpha, 0
          JE @Skip
          Mov EAx, [ RSi ]
          XChg EAx, [ RDi ]
          Mov [ RSi ], EAx
          @Skip:
         {$IfDef PreFetch}
          PreFetch [ RSi + RBx ]
          PreFetch [ RDi + RBx ]
         {$EndIf}
          Add RSi, RBx
          Add RDi, RBx
          Loop @Repeat2
          @Done:
         { Get_Next_Address( Hold ) }
          Add R11, R10
         { Position := Position + NX_Area }
          Add R9, R8
         {$IfDef PreFetch}
          PreFetch [ R11 ]
          PreFetch [ R9 ]
         {$EndIf}
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Repeat1
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Source_Pointer := Addr( Area[ Position ] ) *)
          LdR R1, Position
          Mov R3, Image_Element_Size
          LdR R0, Area
          Sub R1, R1, #1
          MlA R8, R1, R3, R0
         (* Source_Add := NX_Area * Image_Element_Size *)
          LdR R1, NX_Area
          LdR R5, __Self
          Mul R6, R1, R3
         (* Destination_Add := X_Area * Image_Element_Size *)
          LdRH R1, [ R5, VESA_Screen_Type.X_Area ]
         (* If Amount > 0 then *)
          LdR R9, Amount
          Mul R7, R1, R3
          Cmp R9, #0
          BLE .LExit
         (* Repeat *)
          .LRepeat1:
         (* Exchange_Line( Source_Pointer^, Hold^, Number ) *)
          LdR R3, Number
          Mov R5, R8
          LdR R2, Hold
          Cmp R3, #0
          BLE .LDone
          .LRepeat2:
          LdRB R0, [ R5, Image_Element.Alpha ]
          LdRB R1, [ R2, Image_Element.Alpha ]
          Cmp R0, #0
          BEq .LSkip
          Cmp R1, #0
          BEq .LSkip
          LdR R1, [ R5 ]
          LdR R0, [ R2 ]
          StR R1, [ R2 ]
          StR R0, [ R5 ]
          .LSkip:
          Add R5, R5, Image_Element_Size
          Add R2, R2, Image_Element_Size
          SubS R3, R3, #1
          BGt .LRepeat2
          .LDone:
         (* Get_Next_Address( Hold ) *)
          LdR R0, Hold
         (* Position := Position + NX_Area *)
          Add R8, R8, R6
          Add R0, R0, R7
         (* Dec( Amount ) *)
          SubS R9, R9, #1
          StR R0, Hold
         (* Until Amount <= 0 *)
          BGt .LRepeat1
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Source_Pointer := Addr( Area[ Position ] ) *)
          LdR W1, Position
          Mov W3, Image_Element_Size
          LdR X0, Area
          Sub W1, W1, #1
          UMAddL X8, W1, W3, X0
         (* Source_Add := NX_Area * Image_Element_Size *)
          LdRSW X1, NX_Area
          LdR X5, __Self
          Mul X6, X1, X3
         (* Destination_Add := X_Area * Image_Element_Size *)
          LdRH W1, [ X5, VESA_Screen_Type.X_Area ]
         (* If Amount > 0 then *)
          LdR W9, Amount
          Mul X7, X1, X3
          Cmp W9, WZR
          B.LE .LExit
          LdR W11, Number
          LdR X10, Hold
          Cmp W11, WZR
          B.LE .LExit
         (* Repeat *)
          .LRepeat1:
         (* Exchange_Line( Source_Pointer^, Hold^, Number ) *)
          Mov X5, X8
          Mov X2, X10
          Mov W3, W11
          .LRepeat2:
          LdRB W0, [ X5, Image_Element.Alpha ]
          LdRB W1, [ X2, Image_Element.Alpha ]
          CBZ W0, .LSkip
          CBZ W1, .LSkip
          LdR W1, [ X5 ]
          LdR W0, [ X2 ]
          StR W1, [ X2 ]
          StR W0, [ X5 ]
          .LSkip:
          Add X5, X5, Image_Element_Size
          Add X2, X2, Image_Element_Size
          SubS W3, W3, #1
          B.Gt .LRepeat2
          .LDone:
         (* Get_Next_Address( Hold ) *)
          Add X10, X10, X7
         (* Position := Position + NX_Area *)
          Add X8, X8, X6
         (* Dec( Amount ) *)
          SubS W9, W9, #1
         (* Until Amount <= 0 *)
          B.Gt .LRepeat1
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'W11' ];
       {$Else}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(***********************************************************

  Procedure:  VESA screen type - Internal exchange image.

    This method attempts to exchange the given image with
    the screen image at the given coordinates taking care to
    skip the transparent pixels.

***********************************************************)

    Procedure VESA_Screen_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                        Var My_Data: Quick_Object );
      Const
        Title = 'VESA_Screen_Type.Internal_Exchange_Image';
      Var
        Width,
        Right,
        Bottom: LongInt;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        My_Data.Area := Image.Image_Area;
        My_Data.X_Area := Image.X_Area;
        If Right >= X_Area
          then
            Right := Pred( X_Area );
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              My_Data.Position := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            My_Data.Position := 1;
        If Bottom >= Y_Area
          then
            Bottom := Pred( Y_Area );
        If Top < VESA_Min_Y
          then
            Begin
              My_Data.Height := Pred( Bottom );
              Width := My_Data.X_Area;
              Dec( My_Data.Position, ( Width * Pred( Top ) ) );
              Top := VESA_Min_Y;
            End
          else
            My_Data.Height := Bottom - Top;
        My_Data.Hold := Get_Address( Top, Left );
        My_Data.Visible := True;
        My_Data.Length := Succ( Right - Left );
        If Adjustment
          then
            Dec( My_Data.Length );
       { Perform the exchange }
        With My_Data do
          If ( Height > 0 ) and ( Length > 0 )
            then
              Internal_Exchange( Image.Image_Area^, Hold, Length, Position, My_Data.X_Area, Height );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  VESA screen type - Get address.

    This function not only calculates the byte
    location of the supplied screen coordinate,
    It returns a pointer to the new address.

*************************************************)

    Function VESA_Screen_Type.Get_Address( Row, Column: Word_Type ): Pointer;
     {$IfNDef Optimize}
      Var
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address starting' );
       {$EndIf}
        My_Index := Row;
        My_Index := Succ( ( My_Index * X_Area ) + Column );
        Get_Address := Addr( Image_Area^[ My_Index ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        Mov EAx, Row
        MovZX EDx, word ptr [ ESi ].VESA_Screen_Type.X_Area
        Mul EDx
        Mov EBx, Image_Element_Size
        Add EAx, Column
        Mul EBx
        Add EAx, [ ESi ].VESA_Screen_Type.Image_Area
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EDx
          Push ESi
          Mov ESi, Self
          Mov EAx, Row
          MovZX EDx, [ ESi ].VESA_Screen_Type.X_Area
          Mul EDx
          Add EAx, Column
          LEA EAx, [ EAx * Image_Element_Size ]
          Add EAx, [ ESi ].VESA_Screen_Type.Image_Area
         {$IfDef FreePascal}
          Mov @Result, EAx
         {$Else}
          Mov Result, EAx
         {$EndIf}
          Pop ESi
          Pop EDx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf}
     {$Else}
      Var
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          Mov EAx, Row
          MovZX EDx, [ RSi ].VESA_Screen_Type.X_Area
          Mul EDx
          Add EAx, Column
          LEA RAx, [ EAx * Image_Element_Size ]
          Add RAx, [ RSi ].VESA_Screen_Type.Image_Area
         {$IfDef Prefetch}
          Prefetch [ RAx ]
         {$EndIf}
          Mov @Result, RAx
        End [ 'RAx', 'RSi', 'RDx' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
          LdR R1, Row
          LdRH R2, [ R0, VESA_Screen_Type.X_Area ]
          LdR R3, Column
          MlA R1, R1, R2, R3
          LdR R3, [ R0, VESA_Screen_Type.Image_Area ]
          Add R1, R3, R1, LSL #2
          StR R1, __Result
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdR W1, Row
          LdRH W2, [ X0, VESA_Screen_Type.X_Area ]
          LdR W3, Column
          LdR X4, [ X0, VESA_Screen_Type.Image_Area ]! (* Bypass alignment problem *)
          UMAddL X1, W1, W2, X3
          Add X1, X4, X1, LSL #2
          StR X1, __Result
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        My_Index := Row;
        My_Index := Succ( ( My_Index * X_Area ) + Column );
        Get_Address := Addr( Image_Area^[ My_Index ] );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Get next address.

    This procedure calculates the video address
    directly below the supplied one.

*************************************************)

    Procedure VESA_Screen_Type.Get_Next_Address( Var Where: Pointer );
     {$IfNDef Optimize}
      Var
        Value: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
        Case SizeOf( Pointer ) of
          4:
            Begin
              Value := LongInt( Where ) - LongInt( Image_Area );
              Inc( Value, X_Area * Image_Element_Size );
              Where := Pointer( Value + LongInt( Image_Area ) );
            End;
          8:
            Begin
             {$IfDef AMD64}
              Inc( Where, X_Area * Image_Element_Size );
             {$Else}
              RunError( Invalid_Pointer );
             {$EndIf} {AMD64}
            End;
          else
            RunError( Invalid_Pointer );
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        Mov EDx, Image_Element_Size
        MovZX EAx, word ptr [ ESi ].VESA_Screen_Type.X_Area
        Mul EDx
        Mov EDi, Where
        Add [ EDi ], EAx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EDi
          Mov EDi, Self
          MovZX EAx, [ EDi ].VESA_Screen_Type.X_Area
          Mov EDi, Where
          LEA EAx, [ EAx * Image_Element_Size ]
          Add [ EDi ], EAx
          Pop EDi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Value: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RDi, Self
          MovZX RAx, [ RDi ].VESA_Screen_Type.X_Area
          Mov RDi, Where
          LEA RAx, [ RAx * Image_Element_Size ]
          Add [ RDi ], RAx
        End [ 'RAx', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
          LdRH R1, [ R0, VESA_Screen_Type.X_Area ]
          LdR R0, Where
          LdR R2, [ R0 ]
          Add R2, R2, R1, LSL #2
          StR R2, [ R0 ]
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdR X1, Where
          LdRH W2, [ X0, VESA_Screen_Type.X_Area ]
          LdR X3, [ X1 ]
          Add X3, X3, X2, LSL #2
          StR X3, [ X1 ]
        End [ 'X0', 'X1', 'X2', 'X3' ];
       {$Else}
        Case SizeOf( Pointer ) of
          4:
            Begin
              Value := LongInt( Where ) - LongInt( Image_Area );
              Inc( Value, X_Area * Image_Element_Size );
              Where := Pointer( Value + LongInt( Image_Area ) );
            End;
          8:
            Inc( Where, X_Area * Image_Element_Size );
          else
            RunError( Invalid_Pointer );
        End; {case}
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {Optimized}

(***********************************************************

  Function:  VESA screen type - Draw horizontal line.

    This function draws a horizontal line of the specified
    color pixels on the screen at the specified coordinates.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function VESA_Screen_Type.Draw_Horizontal_Line( Left, Top, Right: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'VESA_Screen_Type.Draw_Horizontal_Line';
      Var
        My_Result: LongInt;
       {$IfDef Optimize}
        Where: Pointer;
        Blend_Destination: LongInt;
       {$EndIf}
        Indexer: Word_Type;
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
              Error_Dialog( 'VESATrue.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Draw_Horizontal_Line := My_Result;
              Exit;
            End;
       {$IfNDef Optimize}
        If Right > Left
          then
            For Indexer := Left To Right do
              Internal_Put_Pixel( Indexer, Top, Color )
          else
            If Left > Right
              then
                For Indexer := Right to Left do
                  Internal_Put_Pixel( Indexer, Top, Color )
              else
                Internal_Put_Pixel( Left, Top, Color );
       {$Else}
       {$IfDef Intel32}
        If ( Top >= 0 ) and ( Top < Y_Area ) and ( Color.Alpha <> 0 )
          then
            If Right > Left
              then
               {$IfDef SpeedPascal}
                Asm
                  ClD
                 { For Indexer := Left To Right do }
                  Mov EAx, Left
                  Mov Indexer, EAx
                  !For_Loop:
                  Mov EAx, Indexer
                  Cmp EAx, Right
                  JG !Out_Loop
                 { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                  Cmp EAx, 0
                  JNGE !Over
                  Mov ESi, Self
                  MovZX EDx, word ptr [ ESi ].VESA_Screen_Type.X_Area
                  Cmp EAx, EDx
                  JNL !Over
                 { Where := Get_Address( Top, Indexer ) }
                  Mov EAx, Top
                  Mul EDx
                  Mov EBx, Image_Element_Size
                  Add EAx, Indexer
                  Mul EBx
                  Add EAx, [ ESi ].VESA_Screen_Type.Image_Area
                  Mov EDi, EAx
                 { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                  Cmp byte ptr Color.Image_Element.Alpha, $FF
                  JNE !Skip
                  Mov EAx, Color
                  StoSD
                  Jmp !Over
                  !Skip:
                 { Blend_Destination := $100 - Blend_Source }
                  MovZX EAx, byte ptr Color.Image_Element.Alpha
                  Mov Bx, $100
                 { Blend_Source := Source.Alpha }
                  Mov Cl, Al
                  Sub Bx, Ax
                 { Destination.Alpha := Source.Alpha }
                  Mov [ EDi ].Image_Element.Alpha, Al
                  Mov Ch, Bl
                 { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                  Mov Al, Color.Image_Element.Red
                  Mul Cl
                  Mov EBx, EAx
                  Mov Al, [ EDi ].Image_Element.Red
                  Mul Ch
                  Add Bx, Ax
                 { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                  Mov Al, Color.Image_Element.Blue
                 { Destination.Red := byte( Calculate_Red shr 8 ) }
                  Mov [ EDi ].Image_Element.Red, Bh
                  Mul Cl
                  Mov EBx, EAx
                  Mov Al, [ EDi ].Image_Element.Blue
                  Mul Ch
                  Add Bx, Ax
                 { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                  Mov Al, Color.Image_Element.Green
                 { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                  Mov [ EDi ].Image_Element.Blue, Bh
                  Mul Cl
                  Mov EBx, EAx
                  Mov Al, [ EDi ].Image_Element.Green
                  Mul Ch
                  Add Bx, Ax
                 { Destination.Green := byte( Calculate_Green shr 8 ) }
                  Mov [ EDi ].Image_Element.Green, Bh
                  !Over:
                  Inc dword ptr Indexer
                  Jmp !For_Loop
                  !Out_Loop:
                End
               {$Else}
                Asm
                  PushAD
                  ClD
                 { For Indexer := Left To Right do }
                  Mov EAx, Left
                  Mov Indexer, EAx
                  @For_Loop:
                  Mov EAx, Indexer
                  Cmp EAx, Right
                  JG @Out_Loop
                 { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                  Test EAx, EAx
                  JNGE @Over
                  Mov ESi, Self
                  MovZX EDx, [ ESi ].VESA_Screen_Type.X_Area
                  Cmp EAx, EDx
                  JNL @Over
                 { Where := Get_Address( Top, Indexer ) }
                  Mov EAx, Top
                  Mul EDx
                  Add EAx, Indexer
                  LEA EDi, [ EAx * Image_Element_Size ]
                  Add EDi, [ ESi ].VESA_Screen_Type.Image_Area
                 { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                  MovZX ECx, Color.Alpha
                  Cmp Cl, $FF
                  JNE @Skip
                  Mov EAx, Color
                  StoSD
                  Jmp @Over
                  @Skip:
                 { Blend_Destination := $100 - Blend_Source }
                  Mov EBx, $100
                 { Destination.Alpha := Source.Alpha }
                  Mov [ EDi ].Image_Element.Alpha, Cl
                  Sub EBx, ECx
                 { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                  MovZX EDx, [ EDi ].Image_Element.Red
                  MovZX EAx, Color.Red
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                  MovZX EDx, [ EDi ].Image_Element.Blue
                 { Destination.Red := byte( Calculate_Red shr 8 ) }
                  Mov [ EDi ].Image_Element.Red, Ah
                  MovZX EAx, Color.Blue
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                  MovZX EDx, [ EDi ].Image_Element.Green
                 { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                  Mov [ EDi ].Image_Element.Blue, Ah
                  MovZX EAx, Color.Green
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Destination.Green := byte( Calculate_Green shr 8 ) }
                  Mov [ EDi ].Image_Element.Green, Ah
                  @Over:
                  Inc Indexer
                  Jmp @For_Loop
                  @Out_Loop:
                  PopAD
                End
               {$EndIf} {SP}
              else
                If Left > Right
                  then
                   {$IfDef SpeedPascal}
                    Asm
                      ClD
                     { For Indexer := Right to Left do }
                      Mov EAx, Right
                      Mov Indexer, EAx
                      !For_Loop:
                      Mov EAx, Indexer
                      Cmp EAx, Left
                      JG !Out_Loop
                     { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                      Test EAx, EAx
                      JNGE !Over
                      Mov ESi, Self
                      MovZX EDx, word ptr [ ESi ].VESA_Screen_Type.X_Area
                      Cmp EAx, EDx
                      JNL !Over
                     { Where := Get_Address( Top, Indexer ) }
                      Mov EAx, Top
                      Mul EDx
                      Mov EBx, Image_Element_Size
                      Add EAx, Indexer
                      Mul EBx
                      Add EAx, [ ESi ].VESA_Screen_Type.Image_Area
                      Mov EDi, EAx
                     { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                      Cmp Color.Image_Element.Alpha, $FF
                      JNE !Skip
                      Mov EAx, Color
                      StoSD
                      Jmp !Over
                      !Skip:
                     { Blend_Destination := $100 - Blend_Source }
                      MovZX EAx, byte ptr Color.Image_Element.Alpha
                      Mov Bx, $100
                     { Blend_Source := Source.Alpha }
                      Mov Cl, Al
                      Sub Bx, Ax
                     { Destination.Alpha := Source.Alpha }
                      Mov [ EDi ].Image_Element.Alpha, Al
                      Mov Ch, Bl
                     { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                      Mov Al, Color.Image_Element.Red
                      Mul Cl
                      Mov EBx, EAx
                      Mov Al, [ EDi ].Image_Element.Red
                      Mul Ch
                      Add Bx, Ax
                     { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                      Mov Al, Color.Image_Element.Blue
                     { Destination.Red := byte( Calculate_Red shr 8 ) }
                      Mov [ EDi ].Image_Element.Red, Bh
                      Mul Cl
                      Mov EBx, EAx
                      Mov Al, [ EDi ].Image_Element.Blue
                      Mul Ch
                      Add Bx, Ax
                     { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                      Mov Al, Color.Image_Element.Green
                     { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                      Mov [ EDi ].Image_Element.Blue, Bh
                      Mul Cl
                      Mov EBx, EAx
                      Mov Al, [ EDi ].Image_Element.Green
                      Mul Ch
                      Add Bx, Ax
                     { Destination.Green := byte( Calculate_Green shr 8 ) }
                      Mov [ EDi ].Image_Element.Green, Bh
                      !Over:
                      Inc dword ptr Indexer
                      Jmp !For_Loop
                      !Out_Loop:
                    End
                   {$Else}
                    Asm
                      PushAD
                      ClD
                     { For Indexer := Right to Left do }
                      Mov EAx, Right
                      Mov Indexer, EAx
                      @For_Loop:
                      Mov EAx, Indexer
                      Cmp EAx, Left
                      JG @Out_Loop
                     { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                      Test EAx, EAx
                      JNGE @Over
                      Mov ESi, Self
                      MovZX EDx, [ ESi ].VESA_Screen_Type.X_Area
                      Cmp EAx, EDx
                      JNL @Over
                     { Where := Get_Address( Top, Indexer ) }
                      Mov EAx, Top
                      Mul EDx
                      Add EAx, Indexer
                      LEA EDi, [ EAx * Image_Element_Size ]
                      Add EDi, [ ESi ].VESA_Screen_Type.Image_Area
                     { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                      MovZX ECx, Color.Alpha
                      Cmp Cl, $FF
                      JNE @Skip
                      Mov EAx, Color
                      StoSD
                      Jmp @Over
                      @Skip:
                     { Blend_Destination := $100 - Blend_Source }
                      Mov EBx, $100
                     { Destination.Alpha := Source.Alpha }
                      Mov [ EDi ].Image_Element.Alpha, Cl
                      Sub EBx, ECx
                     { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                      MovZX EDx, [ EDi ].Image_Element.Red
                      MovZX EAx, Color.Red
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                      MovZX EDx, [ EDi ].Image_Element.Blue
                     { Destination.Red := byte( Calculate_Red shr 8 ) }
                      Mov [ EDi ].Image_Element.Red, Ah
                      MovZX EAx, Color.Blue
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                      MovZX EDx, [ EDi ].Image_Element.Green
                     { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                      Mov [ EDi ].Image_Element.Blue, Ah
                      MovZX EAx, Color.Green
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Destination.Green := byte( Calculate_Green shr 8 ) }
                      Mov [ EDi ].Image_Element.Green, Ah
                      @Over:
                      Inc Indexer
                      Jmp @For_Loop
                      @Out_Loop:
                      PopAD
                    End
                   {$EndIf} {SP}
                  else
                    If ( Left < X_Area ) and ( Left >= 0 )
                      then
                       {$IfDef SpeedPascal}
                        Asm
                          ClD
                         { Where := Get_Address( Top, Left ) }
                          Mov ESi, Self
                          Mov EAx, Top
                          MovZX EDx, word ptr [ ESi ].VESA_Screen_Type.X_Area
                          Mul EDx
                          Mov EBx, Image_Element_Size
                          Add EAx, Left
                          Mul EBx
                          Add EAx, [ ESi ].VESA_Screen_Type.Image_Area
                          Mov EDi, EAx
                         { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                          Cmp Color.Image_Element.Alpha, $FF
                          JNE !Skip
                          Mov EAx, Color
                          StoSD
                          Jmp !Over
                          !Skip:
                         { Blend_Destination := $100 - Blend_Source }
                          MovZX EAx, byte ptr Color.Image_Element.Alpha
                          Mov Bx, $100
                         { Blend_Source := Source.Alpha }
                          Mov Cl, Al
                          Sub Bx, Ax
                         { Destination.Alpha := Source.Alpha }
                          Mov [ EDi ].Image_Element.Alpha, Al
                          Mov Ch, Bl
                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                          Mov Al, Color.Image_Element.Red
                          Mul Cl
                          Mov EBx, EAx
                          Mov Al, [ EDi ].Image_Element.Red
                          Mul Ch
                          Add Bx, Ax
                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                          Mov Al, Color.Image_Element.Blue
                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                          Mov [ EDi ].Image_Element.Red, Bh
                          Mul Cl
                          Mov EBx, EAx
                          Mov Al, [ EDi ].Image_Element.Blue
                          Mul Ch
                          Add Bx, Ax
                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                          Mov Al, Color.Image_Element.Green
                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                          Mov [ EDi ].Image_Element.Blue, Bh
                          Mul Cl
                          Mov EBx, EAx
                          Mov Al, [ EDi ].Image_Element.Green
                          Mul Ch
                          Add Bx, Ax
                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                          Mov [ EDi ].Image_Element.Green, Bh
                          !Over:
                        End;
                       {$Else}
                        Asm
                          PushAD
                          ClD
                         { Where := Get_Address( Top, Left ) }
                          Mov ESi, Self
                          Mov EAx, Top
                          MovZX EDx, [ ESi ].VESA_Screen_Type.X_Area
                          Mul EDx
                          Add EAx, Left
                          LEA EDi, [ EAx * Image_Element_Size ]
                          Add EDi, [ ESi ].VESA_Screen_Type.Image_Area
                         { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                          MovZX ECx, Color.Alpha
                          Cmp Cl, $FF
                          JNE @Skip
                          Mov EAx, Color
                          StoSD
                          Jmp @Over
                          @Skip:
                         { Blend_Destination := $100 - Blend_Source }
                          Mov EBx, $100
                         { Destination.Alpha := Source.Alpha }
                          Mov [ EDi ].Image_Element.Alpha, Cl
                          Sub EBx, ECx
                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                          MovZX EDx, [ EDi ].Image_Element.Red
                          MovZX EAx, Color.Red
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                          MovZX EDx, [ EDi ].Image_Element.Blue
                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                          Mov [ EDi ].Image_Element.Red, Ah
                          MovZX EAx, Color.Blue
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                          MovZX EDx, [ EDi ].Image_Element.Green
                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                          Mov [ EDi ].Image_Element.Blue, Ah
                          MovZX EAx, Color.Green
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                          Mov [ EDi ].Image_Element.Green, Ah
                          @Over:
                          PopAD
                        End;
                       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        If ( Top >= 0 ) and ( Top < Y_Area ) and ( Color.Alpha <> 0 )
          then
            If Right > Left
              then
                Asm
                  ClD
                 { For Indexer := Left To Right do }
                  Mov R8d, Left
                  Mov R9d, Color
                  @For_Loop:
                  Cmp R8d, Right
                  JG @Out_Loop
                 { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                  Test R8d, R8d
                  JNGE @Over
                  Mov RSi, Self
                  MovZX RDx, [ RSi ].VESA_Screen_Type.X_Area
                  Cmp R8d, EDx
                  JNL @Over
                 { Where := Get_Address( Top, Indexer ) }
                  Mov EAx, Top
                  Mul EDx
                  Mov RBx, Image_Element_Size
                  Add EAx, R8d
                  Mul EBx
                  Add RAx, [ RSi ].VESA_Screen_Type.Image_Area
                  Mov RDi, RAx
                 { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                 { Blend_Source := Source.Alpha }
                  MovZX ECx, Color.Alpha
                  Cmp Cl, $FF
                  JNE @Skip
                  Mov RAx, R9
                  StoSD
                  Jmp @Over
                  @Skip:
                 {$IfDef Faster}
                  Mov EBx, $100
                  PMovZXBD Xmm0, Color
                  Sub EBx, ECx
                  PMovZXBD Xmm2, [ RDi ]
                  MovD Xmm1, ECx
                  MovD Xmm3, EBx
                  PShufD Xmm1, Xmm1, 0
                  PShufD Xmm3, Xmm3, 0
                  PMulLD Xmm0, Xmm1
                  PMulLD Xmm2, Xmm3
                  PAddD Xmm0, Xmm2
                  Mov [ RDi ].Image_Element.Alpha, Cl
                  PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
                  PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
                  PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
                 {$Else}
                 { Blend_Destination := $100 - Blend_Source }
                  Mov EBx, $100
                 { Destination.Alpha := Source.Alpha }
                  Mov [ RDi ].Image_Element.Alpha, Cl
                  Sub EBx, ECx
                 { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                  MovZX EDx, [ RDi ].Image_Element.Red
                  MovZX EAx, Color.Red
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                  MovZX EDx, [ RDi ].Image_Element.Blue
                 { Destination.Red := byte( Calculate_Red shr 8 ) }
                  Mov [ RDi ].Image_Element.Red, Ah
                  MovZX EAx, Color.Blue
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                  MovZX EDx, [ RDi ].Image_Element.Green
                 { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                  Mov [ RDi ].Image_Element.Blue, Ah
                  MovZX EAx, Color.Green
                  IMul EDx, EBx
                  IMul EAx, ECx
                  Add EAx, EDx
                 { Destination.Green := byte( Calculate_Green shr 8 ) }
                  Mov [ RDi ].Image_Element.Green, Ah
                 {$EndIf} {Faster}
                  @Over:
                  Inc R8d
                  Jmp @For_Loop
                  @Out_Loop:
                End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ]
              else
                If Left > Right
                  then
                    Asm
                      ClD
                     { For Indexer := Right to Left do }
                      Mov R8d, Right
                      Mov R9d, Color
                      @For_Loop:
                      Cmp R8d, Left
                      JG @Out_Loop
                     { If ( Indexer < X_Area ) and ( Indexer >= 0 ) then }
                      Test R8d, R8d
                      JNGE @Over
                      Mov RSi, Self
                      MovZX RDx, [ RSi ].VESA_Screen_Type.X_Area
                      Cmp R8d, EDx
                      JNL @Over
                     { Where := Get_Address( Top, Indexer ) }
                      Mov EAx, Top
                      Mul EDx
                      Mov RBx, Image_Element_Size
                      Add EAx, R8d
                      Mul EBx
                      Add RAx, [ RSi ].VESA_Screen_Type.Image_Area
                      Mov RDi, RAx
                     { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                     { Blend_Source := Source.Alpha }
                      MovZX ECx, Color.Alpha
                      Cmp Cl, $FF
                      JNE @Skip
                      Mov RAx, R9
                      StoSD
                      Jmp @Over
                      @Skip:
                     {$IfDef Faster}
                      Mov EBx, $100
                      PMovZXBD Xmm0, Color
                      Sub EBx, ECx
                      PMovZXBD Xmm2, [ RDi ]
                      MovD Xmm1, ECx
                      MovD Xmm3, EBx
                      PShufD Xmm1, Xmm1, 0
                      PShufD Xmm3, Xmm3, 0
                      PMulLD Xmm0, Xmm1
                      PMulLD Xmm2, Xmm3
                      PAddD Xmm0, Xmm2
                      Mov [ RDi ].Image_Element.Alpha, Cl
                      PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
                      PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
                      PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
                     {$Else}
                     { Blend_Destination := $100 - Blend_Source }
                      Mov EBx, $100
                     { Destination.Alpha := Source.Alpha }
                      Mov [ RDi ].Image_Element.Alpha, Cl
                      Sub EBx, ECx
                     { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                      MovZX EDx, [ RDi ].Image_Element.Red
                      MovZX EAx, Color.Red
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                      MovZX EDx, [ RDi ].Image_Element.Blue
                     { Destination.Red := byte( Calculate_Red shr 8 ) }
                      Mov [ RDi ].Image_Element.Red, Ah
                      MovZX EAx, Color.Blue
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                      MovZX EDx, [ RDi ].Image_Element.Green
                     { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                      Mov [ RDi ].Image_Element.Blue, Ah
                      MovZX EAx, Color.Green
                      IMul EDx, EBx
                      IMul EAx, ECx
                      Add EAx, EDx
                     { Destination.Green := byte( Calculate_Green shr 8 ) }
                      Mov [ RDi ].Image_Element.Green, Ah
                     {$EndIf} {Faster}
                      @Over:
                      Inc R8d
                      Jmp @For_Loop
                      @Out_Loop:
                    End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ]
                  else
                    If ( Left < X_Area ) and ( Left >= 0 )
                      then
                        Asm
                          ClD
                         { Where := Get_Address( Top, Left ) }
                          Mov RSi, Self
                          Mov EAx, Top
                          MovZX RDx, [ RSi ].VESA_Screen_Type.X_Area
                          Mul EDx
                          Mov RBx, Image_Element_Size
                          Add EAx, Left
                          Mul EBx
                          Add RAx, [ RSi ].VESA_Screen_Type.Image_Area
                          Mov RDi, RAx
                         { Internal_Blend_Color( Image_Element( Where^ ), Color ) }
                         { Blend_Source := Source.Alpha }
                          MovZX ECx, Color.Alpha
                          Cmp Cl, $FF
                          JNE @Skip
                          Mov EAx, Color
                          StoSD
                          Jmp @Over
                          @Skip:
                         {$IfDef Faster}
                          Mov EBx, $100
                          PMovZXBD Xmm0, Color
                          Sub EBx, ECx
                          PMovZXBD Xmm2, [ RDi ]
                          MovD Xmm1, ECx
                          MovD Xmm3, EBx
                          PShufD Xmm1, Xmm1, 0
                          PShufD Xmm3, Xmm3, 0
                          PMulLD Xmm0, Xmm1
                          PMulLD Xmm2, Xmm3
                          PAddD Xmm0, Xmm2
                          Mov [ RDi ].Image_Element.Alpha, Cl
                          PExtrB [ RDi ].Image_Element.Blue, Xmm0, Blue_Byte
                          PExtrB [ RDi ].Image_Element.Green, Xmm0, Green_Byte
                          PExtrB [ RDi ].Image_Element.Red, Xmm0, Red_Byte
                         {$Else}
                         { Blend_Destination := $100 - Blend_Source }
                          Mov EBx, $100
                         { Destination.Alpha := Source.Alpha }
                          Mov [ RDi ].Image_Element.Alpha, Cl
                          Sub EBx, ECx
                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                          MovZX EDx, [ RDi ].Image_Element.Red
                          MovZX EAx, Color.Red
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                          MovZX EDx, [ RDi ].Image_Element.Blue
                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                          Mov [ RDi ].Image_Element.Red, Ah
                          MovZX EAx, Color.Blue
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                          MovZX EDx, [ RDi ].Image_Element.Green
                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                          Mov [ RDi ].Image_Element.Blue, Ah
                          MovZX EAx, Color.Green
                          IMul EDx, EBx
                          IMul EAx, ECx
                          Add EAx, EDx
                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                          Mov [ RDi ].Image_Element.Green, Ah
                         {$EndIf} {Faster}
                          @Over:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
        If ( Top >= 0 ) and ( Top < Y_Area ) and ( Color.Alpha <> 0 )
          then
            If Right > Left
              then
                Begin
                  For Indexer := Left To Right do
                    If ( Indexer < X_Area ) and ( Indexer >= 0 )
                      then
                        Begin
                          Where := Get_Address( Top, Indexer );
                          Internal_Blend_Color( Image_Element( Where^ ), Color );
                        End;
                End
              else
                If Left > Right
                  then
                    Begin
                      For Indexer := Right to Left do
                        If ( Indexer < X_Area ) and ( Indexer >= 0 )
                          then
                            Begin
                              Where := Get_Address( Top, Indexer );
                              Internal_Blend_Color( Image_Element( Where^ ), Color );
                            End;
                    End
                  else
                    If ( Left < X_Area ) and ( Left >= 0 )
                      then
                        Begin
                          Where := Get_Address( Top, Left );
                          Internal_Blend_Color( Image_Element( Where^ ), Color );
                        End;
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {Optimize}
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Draw_Horizontal_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  VESA screen type - Internal quick replace image.

    This function attempts to quickly exchange the image
    that was previously exchanged with it using the already
    calculated information to reduce overhead.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function VESA_Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): LongInt;
      Const
        Title = 'VESA_Screen_Type.Internal_Quick_Replace_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform the exchange }
        With Last_Data do
          Internal_Exchange( DImage_Type( Area^ ), Hold, Length, Position, Last_Data.X_Area, Height );
       { Set the return code }
        Internal_Quick_Replace_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  VESA screen type - Internal fill horizontal line.

    This procedure attempts to write to the screen a row of
    pixels at the specifed coordinates.

***********************************************************)

    Procedure VESA_Screen_Type.Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
      Const
        Title = 'VESA_Screen_Type.Internal_Fill_Horizontal_Line';
      Var
        Where: Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Address( Row, Left );
        Put_Destination( Data, Where^, Succ( Right - Left ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  VESA screen type - Store.

    This procedure writes a length of
    the specifed color information to
    the screen.

***************************************)

    Procedure VESA_Screen_Type.Store( Var Destination; Length: Word_Type; Var Data: Image_Element );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { Copy first element }
        Mov ECx, Length
        Mov EDi, Destination
        Mov ESi, Data
        JECxZ !Exit
        ClD
        LodSD
        Rep
          StoSD
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Store starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
         { Copy first element }
          Mov ECx, Length
          Mov EDi, Destination
          Mov ESi, Data
          JECxZ @Exit
          ClD
          LodSD
          Rep
            StoSD
          @Exit:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Store finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Var
        Destination_Array: DImage_Type absolute Destination;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Store starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Copy first element }
          Mov ECx, Length
          Mov RDi, Destination
          LEA RCx, [ ECx ]
          Mov RSi, Data
          JRCxZ @Exit
          ClD
          LodSD
          Rep
            StoSD
          @Exit:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'VesaTrue-a ' );
        Asm
          LdR R2, Length
          LdR R1, Data
          Cmp R2, #0
          BLE .LExit
          LdR R0, Destination
          LdR R1, [ R1 ]
          .Loop:
          StR R1, [ R0 ], #4
          SubS R2, R2, #1
          BGt .Loop
          .LExit:
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
{Untested alpha code}
Write( 'VesaTrue-b ' );
        Asm
          LdR W2, Length
          LdR X1, Data
          CBZ W2, .LExit
          LdR X0, Destination
          LdR W1, [ X1 ]
          .Loop:
          StR W1, [ X0 ], #4
          SubS W2, W2, #1
          B.Gt .Loop
          .LExit:
        End [ 'X0', 'X1', 'W2' ];
       {$Else}
        For Indexer := 1 to Length do
          Destination_Array[ Indexer ] := Data;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Store finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

(*************************************************

  Procedure:  VESA screen type - Put destination.

    This procedure moves the data from the source
    to the destination using the VESA screen.

*************************************************)

    Procedure VESA_Screen_Type.Put_Destination( Var Source, Destination; Length: Word_Type );
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EAx, Length
        Mov EDx, Image_Element_Size
        Mov ESi, Source
        Mul EDx
        Mov EDi, Destination
        Mov ECx, EAx
        ClD
        JECxZ !Exit
        SAR ECx, 1
        JNC !Skip_Byte
        MovSB
        !Skip_Byte:
        SAR ECx, 1
        JNC !Skip_Word
        MovSW
        !Skip_Word:
        Rep
          MovSD
        !Exit:
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Put_Destination';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Asm
          PushAD
          Mov EAx, Length
          Mov ESi, Source
          LEA ECx, [ EAx * Image_Element_Size ]
          Mov EDi, Destination
          ClD
          JECxZ @Exit
          SAR ECx, 1
          JNC @Skip_Byte
          MovSB
          @Skip_Byte:
          SAR ECx, 1
          JNC @Skip_Word
          MovSW
          @Skip_Word:
          Rep
            MovSD
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Put_Destination';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov EAx, Length
          Mov RSi, Source
          LEA RCx, [ EAx * Image_Element_Size ]
          Mov RDi, Destination
          ClD
          JRCxZ @Exit
          SAR RCx, 1
          JNC @Skip_Byte
          MovSB
          @Skip_Byte:
          JRCxZ @Exit
          SAR RCx, 1
          JNC @Skip_Word
          MovSW
          @Skip_Word:
          JRCxZ @Exit
          SAR RCx, 1
          JNC @Skip_DWord
          MovSD
          @Skip_DWord:
          JRCxZ @Exit
          Rep
            MovSQ
          @Exit:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
{Untested beta code}
Write( 'VESATrue-c ' );
        Asm
          LdR R0, Length
          Mov R1, Image_Element_Size
          LdR R2, Source
          Mul R0, R0, R1
          LdR R3, Destination
          Cmp R0, #0
          BLE .LExit
          .Loop:
          LdRB R1, [ R2 ], #1
          SubS R0, R0, #1
          StRB R1, [ R3 ], #1
          BGt .Loop
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
{Untested alpha code}
Write( 'VESATrue-d ' );
        Asm
          LdR W0, Length
          Mov W1, Image_Element_Size
          LdR X2, Source
          Mul W0, W0, W1
          LdR X3, Destination
          Cmp W0, WZR
          B.LE .LExit
          TBZ W0, #0, .LOver1
          LdRB W1, [ X2 ], #1
          Sub W0, W0, #1
          StRB W1, [ X3 ], #1
          .LOver1:
          TBZ W0, #1, .LOver2
          LdRH W1, [ X2 ], #2
          Sub W0, W0, #2
          StRH W1, [ X3 ], #2
          .LOver2:
          TBZ W0, #2, .LOver3
          LdR W1, [ X2 ], #4
          Sub W0, W0, #4
          StR W1, [ X3 ], #4
          .LOver3:
          TBZ W0, #3, .LOver4
          LdR X1, [ X2 ], #8
          Sub W0, W0, #8
          StR X1, [ X3 ], #8
          .LOver4:
          CBZ W0, .LExit
          .Loop:
          LdP X1, X4, [ X2 ], #16
          SubS W0, W0, #16
          StP X1, X4, [ X3 ], #16
          B.Gt .Loop
          .LExit:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Move( Source, Destination, Length * Image_Element_Size );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure disposes of the
    variables for this unit.

***************************************)

    Procedure Uninitialize;
      Var
        My_Result: LongInt;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'VESATrue.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { Release the old screen resources }
       {$IfDef FreePascal}
        Old_Screen.Finish;
        My_Result := Old_Screen.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Old_Screen.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: Old_Screen.Uninitialize or Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESATrue.Uninitialize: Old_Screen.Uninitialize or Finish error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'VESATrue.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the
    variables for this unit.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Set up the old screen resources }
        Old_Screen.Initialize( My_Result );
        If My_Result = 0
          then
            Begin
              Old_Screen.Hold := Nil;
             { Put new exit procedure in exit chain }
              Old_Exit_Procedure := ExitProc;
              ExitProc := @Uninitialize;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Old_Screen.Start error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up Trace file if necessary.
    Verify structure size.
    Initialize the unit.

***************************************)

    Begin
     {$IfDef PTrace}
      WriteOut( 'VESATrue starting' );
     {$EndIf}
     {$IfDef Trace}
      TSetup( Trace_File, 'VESATrue.Txt', 'Unit starting' );
     {$EndIf}
      If Image_Element_Size <> 4
        then
          Begin
           {$IfDef PTrace}
            WriteOut( 'VESATrue: Image_Element_Size is invalid!' );
           {$EndIf}
           {$IfDef Trace}
            TDone( Trace_File, 'VESATrue: Invalid element size' );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'VESATrue: Image_Element_Size invalid', Range_Check_Error );
           {$EndIf}
            RunError( Range_Check_Error );
          End;
      Initialize;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Unit started' );
     {$EndIf}
     {$IfDef PTrace}
      WriteOut( 'VESATrue started' );
     {$EndIf}
    End.



