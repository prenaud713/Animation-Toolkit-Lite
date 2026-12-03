(*****************************************************************************

  VGA Low resolution 8
    Unit version 5.43

  This unit is designed to allow direct minupulation of regions of the
    graphic screen for use with Images, animation and such.

  How it works:
    This unit relies directly on Images as it's counterpart.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.
    The screen is defined as Left side, X is 0; Right side, X is 319;
      Top, Y is 0; Bottom, Y is 199.

  Features:
    Screen images are always stored as arrays of bytes, one byte devoted to
      one pixel.  Although this takes up more space and decreases memory
      efficiency, the advantage is Optimize data minipulation and extensive
      support for many different colors at the same time.
    Up to 255 colors are supported in the images, reserving one color,
      0, as the clear color.  (Clear doesn't show up on the screen like the
      other colors)
    Extensive use of assembly code for maximum speed.
    Works directly with graphic screen hardware for maximum speed.

  Limitations:
    As a great deal of this unit is written in assembly, normal pascal
      programming is very limited.

  Warning!
    Debugging and altering of this code should only be attempted by
      experienced assembly programmers.

  Versions
    1.00 - Original version.
    1.10 - Added support for Put_Insert in Images.
    1.20 - Added OS/2 code.
    1.30 - Added support for color fading in and out.
    1.40 - Updated the code to bypass some SpeedPascal/2 version 1.51
           compiler bugs.
    1.50 - Added additional code for multitasking.
    2.00 - Added additional code to support DIVE.
    2.10 - Added additional code to support Windos95.
    2.20 - Updated code for Virtual Pascal
    3.00 - Reworked code for new image system.
    3.10 - Consolidated exit code into ScrnBuff unit and eliminated extra
           initialization code.
    3.20 - Altered code to use event semaphores in ScrnBuff.
    3.30 - Altered code to eliminate memory errors.
    3.40 - Added wait state to make more reliable on faster machines.
    4.00 - Updated Windows portion to support DirectDraw.
    4.10 - Updated code to eliminate windows error
    4.20 - Updated code to support Free Pascal compiler.
    4.30 - Updated code to eliminate need of WinCRT.
    5.00 - Updated code to use Trace unit and other enhancements.
    5.10 - Updated code for new version of FreePascal.
    5.20 - Updated code for Delphi compiler and Windows64.
    5.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    5.30 - Updated code for Linux.
    5.31 - Updated code for tracing.
    5.32 - Minor updates for consolidation.
    5.33 - Minor code changes for speed.
    5.34 - Updated 64bit assembler.
    5.40 - Added Arm 32-bit assembler code.
    5.41 - Added Arm 64-bit assembler code.
    5.42 - Optimized Arm 64-bit assembler code.
    5.43 - More optimizations.

  Authors:
    Paul Renaud - 2015-2025, 2003-1999, 1997, 1996, 1992.

  Dedication:
    To my aunt Dora.

  Compiler:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 2+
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

Unit VGALow8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for Overlays }
   {$EndIf}

    Uses
      MiscBase;

    Const
     { These define the available colors to be used in the system. }
      VGA_Red = 4;
      VGA_Blue = 1;
      VGA_Cyan = 3;
      VGA_Grey = 8;
      VGA_Clear = 0;
      VGA_Black = 16;
      VGA_Green = 2;
      VGA_Brown = 6;
      VGA_White = 15;
      VGA_Yellow = 14;
      VGA_Orange = 6;
      VGA_Magenta = 5;
      VGA_Light_Red = 12;
      VGA_Dark_Grey = 8;
      VGA_Light_Cyan = 11;
      VGA_Light_Grey = 7;
      VGA_Light_Blue = 9;
      VGA_Light_Green = 10;
      VGA_Light_Magenta = 13;

     { These define the aspect ratio of the VGA low resolution screen. }
      VGA_Xasp = 8333;
      VGA_Yasp = 10000;

     { These define the limits of pixels in the VGA high resolution screen. }
      VGA_Max_Y = 199;
      VGA_Max_X = 319;

(***************************************

  Function:  VGA graphic mode.

    This function attempts to change the
    graphic mode to the VGA low
    resolution screen.  The low
    resolution screen allows 256 screen
    colors on a grid of 0 to 199 by 0 to
    319 pixels.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function VGA_Graphic_Mode( Adaptive: Boolean ): Integer_Type;

(***************************************

  Function:  VGA restore mode.

    This function returns the screen
    mode to whichever one was being used
    before it was altered by
    VGA_Graphic_Mode. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function VGA_Restore_Mode: Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Allows generation of alternate assembler code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Allows for generation of even faster code }
    {$UnDef Faster}
    {$Define Faster}

   { This switch generates tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef MSDOS}
      DOS,
     {$Else}
      ScrnBufC,
      ScrnBuf8,
     {$EndIf} {MSDOS}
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
     {$EndIf} {D}
      DDraw,
     {$EndIf} {Windows}
     {$IfDef Linux}
      X_Lib,
      LnXStart,
     {$EndIf} {Linux}
     {$IfDef VirtualPascal}
      Use16,  { Restore use of the 16 bit integer }
     {$EndIf} {VP}
      ImgBase,
      ImgBase8,
      ImgCore8,
      ImgSprt8,
      MemLock,
      Palette8,
      ScrnBse8,
      ScrnHld8,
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
      VGA_Min_Y = 0;
      VGA_Min_X = 0;

     { Defines extra error codes }
      Other_Error = 1000;

    Type
     { Used for remapping data - DO NOT CHANGE! }
      Array_Type = packed Array[ 1 .. Succ( VGA_Max_X ) ] of Byte;
      Data_Type = ^Array_Type;

     { Defines the new screen object type }
      VGA_Screen_Type = Object( Palette_Screen_Type )
                           Constructor Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
                          {$IfDef FreePascal}
                           Destructor Finish; virtual;
                          {$Else}
                           Destructor Finish( Var My_Result: Integer_Type ); virtual;
                          {$EndIf}
                           Function Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type; virtual;
                          Private
                           Extra_Data: Data_Type;
                          { For some crazy reason the windows version crashes if this object is too small,
                            so I added this padding to get it to work properly }
                          {$IfDef WindowsAll}
                           Extra_Junk: packed Array[ 0 .. 3 ] of Word_Type;
                          {$EndIf}
                          { This holds internal information for the VGA system }
                           Procedure Exchange_Line( Var Source, Destination; Length: Word_Type );
                           Function  Get_Address( Row, Column: Word_Type ): Pointer;
                           Procedure Get_Line( Var Source, Destination; Length: Word_Type );
                           Procedure Get_Next_Address( Var Where: Pointer );
                           Procedure Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                        NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
                           Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                               Var My_Data: Quick_Object ); virtual;
                           Procedure Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data ); virtual;
                           Procedure Internal_Get( Var Area: BImage_Type; Hold: Pointer;
                                                   Number, Position: Word_Type; NX_Area, Amount: Integer_Type );
                           Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                   NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
                           Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type; virtual;
                           Procedure Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                   NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
                           Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Put_Line( Var Source, Destination; Length: Word_Type );
                           Procedure Set_Line( Var Source, Destination; Length: Word_Type );
                         End;

     { This allows arithmetic use with pointers }
     {$IfDef CPU64}
      Pointer_Remap = Int64;
     {$Else}
      Pointer_Remap = LongInt;
     {$EndIf}

   {$IfDef Trace}
    Var
     { Holds the tracing file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VGA internal restore mode.

    This function restores the video
    mode internally for the system.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function VGA_Internal_Restore_Mode: Integer_Type;
      Const
        Title = 'VGA_Internal_Restore_Mode';
      Var
        My_Result: Integer_Type;
       {$IfDef Linux}
        New_Event: TXEvent;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
       { This code closes the X windows }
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
                          Error_Dialog( 'VGALow8.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VGA_Internal_Restore_Mode := My_Result;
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
                          Error_Dialog( 'VGALow8.' + Title + ': Screen.Finish error', My_Result );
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

       {$IfDef MSDOS}
       { This code shuts down the DOS graphic system }
        Dispose( Screen, Finish( My_Result ) );
        If My_Result = 0
          then
            Begin
              Asm
                XOr Ah, Ah
                Mov Al, Old_Screen.Last_Mode
                Int $10
              End;
              Screen := Old_Screen.Hold;
              Old_Screen.Hold := Nil;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VGALow8.' + Title + ': Screen.Finish error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       { This code shuts down the OS/2 graphic system }
        If Use_DIVE
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': DIVE disposal starting' );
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
                          Error_Dialog( 'VGALow8.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VGA_Internal_Restore_Mode := My_Result;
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
                          Error_Dialog( 'VGALow8.' + Title + ': Screen.Finish error', My_Result );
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
                                Error_Dialog( 'VGALow8.' + Title + ': DIVEClose error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DIVEFreeImageBuffer error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VGALow8.' + Title + ': DIVEFreeImageBuffer error', My_Result );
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
                    Error_Dialog( 'VGALow8.' + Title + ': Screen.Finish error', My_Result );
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
                    TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                   {$EndIf}
                   { This is a trival error, ignore }
                  End;
             { Tell the DIVE Image that it must close now. }
              If not PostMessage( DIVE_Window_Handle, WM_Close, 0, 0 )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': PostMessage error is', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': PostMessage error', My_Result );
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
                          Error_Dialog( 'VGALow8.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VGA_Internal_Restore_Mode := My_Result;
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
                          Error_Dialog( 'VGALow8.' + Title + ': Screen.Finish error', My_Result );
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
        VGA_Internal_Restore_Mode := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  VGA graphic mode.

    As previously defined.

***************************************)

    Function VGA_Graphic_Mode( Adaptive: Boolean ): Integer_Type;
      Var
        VGA_Screen: ^VGA_Screen_Type absolute Screen;
        My_Result: Integer_Type;
       {$IfDef OS2}
        Mode_Information: Video_Mode_Info_Type;
        Buffer_Information: Buffer_Information_Type;
       {$EndIf}

     {$IfDef WindowsAll}
     (* This function sets up the DirectDraw system *)
      Function Start_DirectDraw: LongInt;
        Const
          Title = 'VGA_Graphic_Mode.Start_DirectDraw';
        Var
          Cooperative_Level: LongInt;
{          DirectDrawSurfaceCaps: TDDSCaps2; }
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.SetCooperativeLevel error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_System^^.SetCooperativeLevel error', My_Result );
               {$EndIf}
                Start_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': SetCooperativeLevel finished' );
         {$EndIf}
         { Create the primary surface }
          FillChar( DirectDrawSurfaceDescription, SizeOf( DirectDrawSurfaceDescription ), #0 );
          DirectDrawSurfaceDescription.dwSize := SizeOf( DirectDrawSurfaceDescription );
          DirectDrawSurfaceDescription.DwFlags := DDSD_Caps;
          DirectDrawSurfaceDescription.DdsCaps.DwCaps := DDSCaps_PrimarySurface;
          My_Result := DirectDraw_System^^.CreateSurface( DirectDraw_System, DirectDrawSurfaceDescription,
                                                          DirectDraw_MainBuffer, Nil );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateSurface( primary ) error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_System^^.CreateSurface( primary ) error', My_Result );
               {$EndIf}
                Start_DirectDraw := My_Result;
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateSurface( secondary ) error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_System^^.CreateSurface( secondary ) error', My_Result );
               {$EndIf}
                Start_DirectDraw := My_Result;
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateClipper error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
                {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_System^^.CreateClipper error', My_Result );
               {$EndIf}
                Start_DirectDraw := My_Result;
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_Clipper^^.SetHWnd error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_Clipper^^.SetHWnd error', My_Result );
               {$EndIF}
                Start_DirectDraw := My_Result;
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_MainBuffer^^.SetClipper error', My_Result );
                TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VGALow8.' + Title + ': DirectDraw_MainBuffer^^.SetClipper error', My_Result );
               {$EndIf}
                Start_DirectDraw := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': MainBuffer linked with Clipper successfully' );
         {$EndIf}
         { Create and set the palette }
(*
          g_pDDPal := DDLoadPalette( DirectDraw_System, szBackground );
          If g_pDDPal = Nil
            then
              Begin
                InitApp := InitFail( h_Wnd, hRet, 'DDLoadPalette FAILED' );
                Exit;
              End;
          hRet := IDirectDrawSurface4_SetPalette( DirectDraw_MainBuffer, g_pDDPal );
          If hRet <> DD_Okay
            then
              Begin
                InitApp := InitFail( h_Wnd, hRet, 'SetPalette FAILED' );
                Exit;
              End;
*)
          Start_DirectDraw := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {Win}

      Const
        Title = 'VGA_Graphic_Mode';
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
              Error_Dialog( 'VGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              VGA_Graphic_Mode := My_Result;
              Exit;
            End;
       { If the system is already in graphic mode then restore it to test mode }
        If Old_Screen.Hold <> Nil
          then
            Begin
              My_Result := VGA_Internal_Restore_Mode;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': VGA_Internal_Restore_Mode error', My_Result );
                   {$EndIf}
                    VGA_Graphic_Mode := My_Result;
                    Exit;
                  End;
            End;

       {$IfDef Linux}
       { This code starts the X-windows graphic system }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + '--- Graphics initializing starting' );
       {$EndIf}
        Screen_Buffer_Size := Succ( VGA_Max_Y ) * Succ( VGA_Max_X );
        DIVE_Pixel_Depth := 8;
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
        DIVE_Width := Succ( VGA_Max_X );
        DIVE_Height := Succ( VGA_Max_Y );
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
              Old_Screen.Hold := VGA_Screen;
             { Attempt memory allocation }
              If SizeOf( VGA_Screen_Type ) > BlockAvail
                then
                  VGA_Screen := Nil
                else
                  Begin
                    Memory_Lock;
                    New( VGA_Screen );
                    Memory_Unlock;
                  End;
             { Check allocation }
              If VGA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- VGA_Screen memory allocation successful' );
                   {$EndIf}
                    VGA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VGA_Screen.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Start error', My_Result );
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
                                Error_Dialog( 'VGALow8.' + Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VGALow8.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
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
              Error_Dialog( 'VGALow8.' + Title + ': GetMem error', My_Result );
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
                    Error_Dialog( 'VGALow8.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                   {$EndIf}
                  End;
             { Set the background color and clear the screen }
              VGA_Screen^.Background_Color := VGA_Black;
              My_Result := VGA_Screen^.Clear_Screen;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VGA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
              My_Result := VGA_Screen^.Set_The_Palette( Adaptive );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
            End;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
       { This code starts the DOS graphic system }
        Asm
          Mov Ah, $F
          Int $10
          Mov Old_Screen.Last_Mode, Al
          Mov Ax, $13
          Int $10
          Mov Ah, $F
          Int $10
          Cmp Al, $13
          Mov word ptr My_Result, 1
          JNE @Exit
          Mov word ptr My_Result, 0
          @Exit:
        End;
        Old_Screen.Hold := Screen;
       { Attempt memory allocation }
        If SizeOf( VGA_Screen_Type ) > BlockAvail
          then
            VGA_Screen := Nil
          else
            New( VGA_Screen, Start( Succ( VGA_Max_X ), Succ( VGA_Max_Y ), Ptr( $A000,0000 ), My_Result ) );
       { Check allocation }
        If VGA_Screen = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result = 0
          then
            Begin
              My_Result := VGA_Screen^.Set_The_Palette( Adaptive );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_The_Palette error', My_Result );
                   {$EndIf}
                  End;
              VGA_Screen^.Background_Color := VGA_Black;
            End;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       { This code starts the OS/2 graphic system }
        Screen_Buffer_Size := Succ( VGA_Max_Y ) * Succ( VGA_Max_X );
        If My_Video_Get_Mode( Old_Screen.Last_Mode )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FullScreen mode change starting' );
             {$EndIf}
              FillChar( Mode_Information, SizeOf( Mode_Information ), #0 );
              With Mode_Information do
                Begin
                  Type_Mask := 3;
                  Bits_Per_Pixel := 8;
                  Text_Rows := 25;
                  Text_Columns := 40;
                  Attribute_Format := 0;
                  Attribute_Number := 0; { 0 or 1 }
                  Vertical_Resolution := Succ( VGA_Max_Y );
                  Horizontal_Resolution := Succ( VGA_Max_X );
                  Buffer_Address := Pointer( $A0000 );
                  Buffer_Length := Screen_Buffer_Size;
                  Full_Buffer_Size := Screen_Buffer_Size;
                  Partual_Buffer_Size := $FFFF;
                  Extended_Pointer := Nil;
                End;
              If My_Video_Set_Mode( Mode_Information )
                then
                  Begin
                    If not My_Video_Get_Mode( Mode_Information )
                      then
                        My_Result := Other_Error;
                  End
                else
                  Begin
                    My_Result := Other_Error;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': My_Video_Set_Mode error 6' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': My_Video_Set_Mode error', My_Result );
                   {$EndIf}
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FullScreen mode change finished' );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': DIVE initializing starting' );
             {$EndIf}
              My_Result := Reset_Signal_Semaphore( Screen_Started );
             {$IfDef Trace}
              If My_Result <> 0
                then
                  TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
              Mode_Information := Old_Screen.Last_Mode;
              FillChar( DIVE_Query, SizeOf( DIVE_Query ), 0 );
              DIVE_Query.pFormatData := @DIVEPalette;
              DIVE_Query.ulFormatLength := SizeOf( DIVEPalette );
              DIVE_Query.ulStructLen := SizeOf( DIVE_CAPS );
              My_Result := DIVEQueryCaps( @DIVE_Query, DIVE_BUFFER_SCREEN );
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
                          Error_Dialog( 'VGALow8.' + Title + ': DIVEOpen error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DIVEQueryCaps error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': DIVEQueryCaps error', My_Result );
                   {$EndIf}
                    My_Result := Other_Error;
                  End;
              Use_DIVE := My_Result = 0;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DIVE initializing finished, result is', My_Result );
             {$EndIf}
            End;
        If My_Result = 0
          then
            If not Use_DIVE
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': FullScreen buffer acquire starting' );
                 {$EndIf}
                  FillChar( Buffer_Information, SizeOf( Buffer_Information ), #0 );
                  Buffer_Information.Core.CB := Mode_Information.Buffer_Length;
                  Buffer_Information.Core.PBuf := Mode_Information.Buffer_Address;
                  My_Result := Get_Screen_Buffer( Buffer_Information );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Get_Screen_Buffer error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'VGALow8.' + Title + ': Get_Screen_Buffer error', My_Result );
                       {$EndIf}
                        VGA_Graphic_Mode:= My_Result;
                        Exit;
                      End;
                  Old_Screen.Hold := VGA_Screen;
                 { Attempt structure allocation }
                  If SizeOf( VGA_Screen_Type ) > BlockAvail
                    then
                      VGA_Screen := Nil
                    else
                      Begin
                        Memory_Lock;
                        New( VGA_Screen );
                        Memory_Unlock;
                      End;
                 { Check allocation }
                  If VGA_Screen = Nil
                    then
                      My_Result := Out_Of_Memory
                    else
                      Begin
                        VGA_Screen^.Start( Succ( VGA_Max_X ), Succ( VGA_Max_Y ), Screen_Buffer, My_Result );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': VGA_Screen.Start error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Start error', My_Result );
                             {$EndIf}
                            End;
                      End;
                  If My_Result = 0
                    then
                      Begin
                       { Set the background color and clear the screen }
                        VGA_Screen^.Background_Color := VGA_Black;
                        My_Result := VGA_Screen^.Clear_Screen;
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': VGA_Screen.Clear_Screen error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Clear_Screen error', My_Result );
                             {$EndIf}
                            End;
                      End;
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': FullScreen buffer acquire finished' );
                 {$EndIf}
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': DIVE allocation starting' );
                 {$EndIf}
                  DIVE_Source_Format := FOURCC_LUT8;
                  DIVE_Width := Succ( VGA_Max_X );
                  DIVE_Height := Succ( VGA_Max_Y );
                  DIVE_Buffer_Number := 0;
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
                        If Dive_Pixel_Depth > 8
                          then
                            My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format,
                                                               DIVE_Width, DIVE_Height, DIVE_Width, DIVE_Buffer )
                          else
                            My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format,
                                                               DIVE_Width, DIVE_Height, DIVE_Width, DIVE_Real_Buffer );
                        If My_Result = 0
                          then
                            Begin
                              Old_Screen.Hold := VGA_Screen;
                              If SizeOf( VGA_Screen_Type ) <= BlockAvail
                                then
                                  Begin
                                    VGA_Screen := Nil;
                                    Memory_Lock;
                                    New( VGA_Screen );
                                    Memory_Unlock;
                                    If VGA_Screen = Nil
                                      then
                                        My_Result := Out_Of_Memory
                                      else
                                        Begin
                                          VGA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
                                          If My_Result <> 0
                                            then
                                              Begin
                                               {$IfDef Trace}
                                                TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
                                               {$EndIf}
                                               {$IfDef ErrorDialog}
                                                Error_Dialog( 'VGALow8.' + Title + ': Start error', My_Result );
                                               {$EndIf}
                                              End;
                                        End;
                                  End
                                else
                                  My_Result := Out_Of_Memory;
                            End
                          else
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': DIVEAllocImageBuffer error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'VGALow8.' + Title + ': DIVEAllocImageBuffer error', My_Result );
                             {$EndIf}
                            End;
                        If My_Result = 0
                          then
                            Begin
                              DIVE_Buffer_Scan_Line_Bytes := DIVE_Width;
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
                                          TWriteLnInt( Trace_File, Title +
                                                       ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                                         {$EndIf}
                                         {$IfDef ErrorDialog}
                                          Error_Dialog( 'VGALow8.' + Title +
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
                                    Error_Dialog( 'VGALow8.' + Title +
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
                        Error_Dialog( 'VGALow8.' + Title + ': GetMem error', My_Result );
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
                              TWriteLnInt( Trace_File, Title +
                                           ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'VGALow8.' + Title +
                                            ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                             {$EndIf}
                            End;
                       { Set the background color and clear the screen }
                        VGA_Screen^.Background_Color := VGA_Black;
                        My_Result := VGA_Screen^.Clear_Screen;
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': VGA_Screen.Clear_Screen error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Clear_Screen error', My_Result );
                             {$EndIf}
                            End;
                      End;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': DIVE allocation finished, result is', My_Result );
                 {$EndIf}
                End;
        If My_Result = 0
          then
            Begin
              My_Result := VGA_Screen^.Set_The_Palette( Adaptive );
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
        Screen_Buffer_Size := Succ( VGA_Max_Y ) * Succ( VGA_Max_X );
        DIVE_Pixel_Depth := 8;
        Use_DIVE := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Graphics initializing finished' );
       {$EndIf}
       { Please note that this code is used for both normal and DirectDraw modes.  The code is designed to fall-
         back to normal mode if DirectDraw is unavailable }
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
        DIVE_Width := Succ( VGA_Max_X );
        DIVE_Height := Succ( VGA_Max_Y );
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
              Old_Screen.Hold := VGA_Screen;
             { Attempt allocation }
              If SizeOf( VGA_Screen_Type ) > BlockAvail
                then
                  VGA_Screen := Nil
                else
                  Begin
                    Memory_Lock;
                    New( VGA_Screen );
                    Memory_Unlock;
                  End;
             { Check allocation }
              If VGA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                    VGA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VGA_Screen.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Start error', My_Result );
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
                                  My_Result := Start_DirectDraw
                                else
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLn( Trace_File, Title + ': Using DIB code instead' );
                                   {$EndIf}
                                  End
                            else
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'VGALow8.' + Title +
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
                          Error_Dialog( 'VGALow8.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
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
              Error_Dialog( 'VGALow8.' + Title + ': GetMem error', My_Result );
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
                    Error_Dialog( 'VGALow8.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                   {$EndIf}
                  End;
             { Set the background color and clear the screen }
              VGA_Screen^.Background_Color := VGA_Black;
              My_Result := VGA_Screen^.Clear_Screen;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VGA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': VGA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
              My_Result := VGA_Screen^.Set_The_Palette( Adaptive );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
            End;
       {$EndIf} {Win}

       { Set the return code }
        VGA_Graphic_Mode := My_Result;
       { Release the screen }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              VGA_Graphic_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  VGA restore mode.

    As previously defined.

***************************************)

    Function VGA_Restore_Mode: Integer_Type;
      Const
        Title = 'VGA_Restore_Mode';
      Var
        My_Result: Integer_Type;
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
              Error_Dialog( 'VGALow8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              VGA_Restore_Mode := My_Result;
              Exit;
            End;
       { Restore the mode }
        VGA_Restore_Mode := VGA_Internal_Restore_Mode;
       { Release the screen }
        My_Result := Old_Screen.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VGALow8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              VGA_Restore_Mode := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize get.

    This procedure initializes the data
    structure into which the get command
    will read.

***************************************)

    Procedure Initialize_Get( Var Area: BImage_Type; X_Area, Amount: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get starting' );
       {$EndIf}
        FillChar( Area[ 1 ], X_Area * Succ( Amount ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_Get finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  VGA screen type - Start.

    This method initializes the screen
    structure and allocates the extra
    data structure for it.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Constructor VGA_Screen_Type.Start( Width, Height: Word; Data: Pointer; Var My_Result: Integer_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Start starting' );
       {$EndIf}
        Palette_Screen_Type.Start( Width, Height, Data, My_Result );
        If My_Result = 0
          then
            Begin
              If BlockAvail < SizeOf( Array_Type )
                then
                  Extra_Data := Nil
                else
                  Begin
                    Memory_Lock;
                    New( Extra_Data );
                    Memory_Unlock;
                  End;
              If Extra_Data = Nil
                then
                  My_Result := Out_Of_Memory;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VGA_Screen_Type.Start finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

   Destructor:  VGA screen type - Finish.

     This method deallocates the screen structure
     and frees up the memory.

*************************************************)

    Destructor VGA_Screen_Type.Finish;
      Const
        Title = 'VGA_Screen_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dump the palette }
       {$IfDef FreePascal}
        Palette_Screen_Type.Finish;
        My_Result := Palette_Screen_Type.Get_Error_Code;
       {$Else}
        Palette_Screen_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Screen_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VGALow8.' + Title + ': Palette_Screen_Type.Finish error', My_Result );
             {$EndIf}
            End;
       { Release the memory }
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

  Procedure:  VGA screen type - Set line.

    This procedure copies a single line of data
    from the source area to the destination
    (screen) area while checking for area breaks.

*************************************************)

    Procedure VGA_Screen_Type.Set_Line( Var Source, Destination; Length: Word_Type );
      Const
        Title = 'VGA_Screen_Type.Set_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Move( Source, Destination, Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VGA screen type - Internal set.

    This procedure copies the image onto the
    screen at the specified predetermined
    location.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                            NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
     {$IfNDef Optimize}
      Const
        Title = 'VGA_Screen_Type.Internal_Set';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Dec dword ptr Amount
        Mov EDx, Area
        JZ !Exit
        Add EDx, Position
        Mov EBx, Hold
        Dec EDx
        ClD
       { Repeat }
        !Bigloop:
       { Set_Line( Area[ Position ], Hold^, Number ) }
        Mov ECx, Number
        Mov EDi, EBx
        Mov ESi, EDx
       {$IfDef Faster}
        ShR ECx, 1
        JNC !Do_Words
        MovSB
        !Do_Words:
        ShR ECx, 1
        JNC !Start_Main
        MovSW
        !Start_Main:
        JECxZ !Finished
        Rep
          MovSD
       {$Else}
        JECxZ !Finished
        Rep
          MovSB
       {$EndIf} {Faster}
        !Finished:
       { Inc( Position, NX_Area ) }
       { Get_Next_Address( Hold ) }
        Add EDx, NX_Area
        Add EBx, Bytes_Per_Scan_Line
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount <= 0 }
        JG !Bigloop;
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
        Asm
          PushAD
          Dec Amount
          Mov EDx, Area
          JZ @Exit
          Add EDx, Position
          Mov EBx, Hold
          Dec EDx
          ClD
         { Repeat }
          @Bigloop:
         { Set_Line( Area[ Position ], Hold^, Number ) }
          Mov ECx, Number
          Mov EDi, EBx
          Mov ESi, EDx
         {$IfDef Faster}
          ShR ECx, 1
          JNC @Do_Words
          MovSB
          @Do_Words:
          ShR ECx, 1
          JNC @Do_DWords
          MovSW
          @Do_DWords:
          JECxZ @Finished
          Rep
            MovSD
         {$Else}
          JECxZ @Finished
          Rep
            MovSB
         {$EndIf} {Faster}
          @Finished:
         { Inc( Position, NX_Area ) }
         { Get_Next_Address( Hold ) }
          Add EDx, NX_Area
          Add EBx, Bytes_Per_Scan_Line
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop;
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Set finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        LDs Si, Area
        Add Si, Position
        Cmp Number, 0
        JE @Quit
        Dec Si
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Si
       { Set_Line( Area[ Position ], Hold^, Number ) }
        Mov Cx, Number
        LEs Di, Hold
       {$IfDef Faster}
        ShR Cx, 1
        JNC @Start_Main
        MovSB
        @Start_Main:
        JCxZ @Finished
        Rep
          MovSW
       {$Else}
        JCxZ @Finished
        Rep
          MovSB
       {$EndIf} {Faster}
        @Finished:
       { Get_Next_Address( Hold ) }
        Mov Ax, Bytes_Per_Scan_Line
       { Inc( Position, NX_Area ) }
        Pop Si
        Add word ptr Hold, Ax
        Add Si, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JNZ @Big_Loop
        @Quit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Set starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Dec Amount
          Mov RDx, Area
          JZ @Exit
          Mov EAx, Position
          Mov RBx, Hold
          LEA RAx, [ EAx - 1 ]
          Mov R8d, NX_Area
          Add RDx, RAx
          Mov R9d, Bytes_Per_Scan_Line
          Mov R10d, Number
          LEA R8, [ R8d ]
          LEA R9, [ R9d ]
         { Repeat }
          ClD
          @Bigloop:
         { Set_Line( Area[ Position ], Hold^, Number ) }
          LEA RCx, [ R10d ]
          Mov RDi, RBx
          Mov RSi, RDx
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Do_Words
          MovSB
          @Do_Words:
          ShR RCx, 1
          JNC @Do_DWords
          MovSW
          @Do_DWords:
          ShR RCx, 1
          JNC @Do_QWords
          MovSD
          @Do_QWords:
          JRCxZ @Finished
          Rep
            MovSQ
         {$Else}
          JRCxZ @Finished
          Rep
            MovSB
         {$EndIf} {Faster}
          @Finished:
         { Inc( Position, NX_Area ) }
         { Get_Next_Address( Hold ) }
          Add RDx, R8
          Add RBx, R9
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop;
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          SubS R0, R0, #1
          BLE .LExit
          LdR R1, NX_Area
          LdR R4, Area
          LdR R5, Position
          Add R4, R4, R5
          LdR R2, Hold
          LdR R5, Bytes_Per_Scan_Line
          Sub R4, R4, #1
         (* Repeat *)
          .LBigloop:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          LdR R3, Number
          Mov R6, R2
          Mov R7, R4
          .Loop:
          LdRB R8, [ R7 ], #1
          SubS R3, R3, #1
          StRB R8, [ R6 ], #1
          BGt .Loop
         (* Position := Position + NX_Area *)
          Add R4, R4, R1
         (* Get_Next_Address( Hold ) *)
          Add R2, R2, R5
         (* Dec( Amount ) *)
          SubS R0, R0, #1
         (* Until Amount <= 0 *)
          BGt .LBigloop
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}
        Asm
          LdR W0, Amount
          LdRSW X1, NX_Area
          LdR W2, Position
          SubS W0, W0, #1
          B.LE .LExit
          LdR X4, Area
          Add X4, X4, X2
          LdR X2, Hold
          LdR W5, Bytes_Per_Scan_Line
          Sub X4, X4, #1
         (* Repeat *)
          .LBigloop:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          LdR W3, Number
          Mov X6, X2
          Mov X7, X4
          .Loop:
          LdRB W8, [ X7 ], #1
          StRB W8, [ X6 ], #1
          SubS W3, W3, #1
          B.Gt .Loop
         (* Position := Position + NX_Area *)
          Add X4, X4, X1
         (* Get_Next_Address( Hold ) *)
          Add X2, X2, X5
         (* Dec( Amount ) *)
          SubS W0, W0, #1
         (* Until Amount <= 0 *)
          B.Gt .LBigloop
          .LExit:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'W8' ];
{$Else}
        Asm
          LdR W0, Amount
          LdRSW X1, NX_Area
          SubS W0, W0, #1
          B.LE .LExit
          LdR X2, Hold
          LdR X4, Area
          LdR W5, Position
          Add X4, X4, X5
          LdR W5, Bytes_Per_Scan_Line
          Sub X4, X4, #1
         (* Repeat *)
          .LBigloop:
         (* Set_Line( Area[ Position ], Hold^, Number ) *)
          LdR W3, Number
          Mov X6, X2
          Mov X7, X4
          TBZ W3, #0, .LOver1
          LdRB W8, [ X7 ], #1
          Sub W3, W3, #1
          StRB W8, [ X6 ], #1
          .LOver1:
          TBZ W3, #1, .LOver2
          LdRH W8, [ X7 ], #2
          Sub W3, W3, #2
          StRH W8, [ X6 ], #2
          .LOver2:
          TBZ W3, #2, .LOver3
          LdR W8, [ X7 ], #4
          Sub W3, W3, #4
          StR W8, [ X6 ], #4
          .LOver3:
          CBZ W3, .LSkip
          .Loop:
          LdR X8, [ X7 ], #8
          SubS W3, W3, #8
          StR X8, [ X6 ], #8
          B.Gt .Loop
          .LSkip:
         (* Position := Position + NX_Area *)
          Add X4, X4, X1
         (* Get_Next_Address( Hold ) *)
          Add X2, X2, X5
         (* Dec( Amount ) *)
          SubS W0, W0, #1
         (* Until Amount <= 0 *)
          B.Gt .LBigloop
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
{$EndIf}
       {$Else}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Set finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Internal set image.

    This procedure copies the image to the screen
    at the specified coordinates taking care to
    clip the image area off the screen if any.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VGA_Screen_Type.Internal_Set_Image';
      Var
        Hold: Pointer;
        First,
        Width,
        Right,
        Length,
        Bottom,
        Height: LongInt;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform Calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > VGA_Max_X
          then
            Right := VGA_Max_X;
        Adjustment := Left < VGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VGA_Min_X;
            End
          else
            First := 1;
        If Bottom > VGA_Max_Y
          then
            Bottom := VGA_Max_Y;
        If Top < VGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              Width := Image.X_Area;
              Dec( First, ( Width * Pred( Top ) ) );
              Top := VGA_Min_Y;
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
              Internal_Set( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height, X_Area );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VGA screen type - Get line.

    This procedure reads a row of data off the
    screen and returns it in the given array.

*************************************************)

    Procedure VGA_Screen_Type.Get_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line starting' );
       {$EndIf}
        Move( Destination, Source, Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ECx, Length
        Mov ESi, Destination
        JECxZ !Exit
        Mov EDi, Source
       {$IfDef Faster}
        ShR ECx, 1
        JNC !DoWords
        MovSB
        !DoWords:
        ShR ECx, 1
        JNC !DoDoubleWords
        MovSW
        !DoDoubleWords:
        JECxZ !Exit
        Rep
          MovSD
       {$Else}
        JECxZ !Exit
        Rep
          MovSB
       {$EndIf} {Faster}
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line starting' );
       {$EndIf}
        Asm
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov ECx, Length
          Mov ESi, Destination
          JECxZ @Exit
          Mov EDi, Source
         {$IfDef Faster}
          ShR ECx, 1
          JNC @DoWords
          MovSB
          @DoWords:
          ShR ECx, 1
          JNC @DoDoubleWords
          MovSW
          @DoDoubleWords:
          JECxZ @Exit
          Rep
            MovSD
         {$Else}
          JECxZ @Exit
          Rep
            MovSB
         {$EndIf} {Faster}
          @Exit:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Cx, Length
        ClD
        JCxZ @Exit
        Push Ds
        LEs Di, Source
        LDs Si, Destination
       {$IfDef Faster}
        ShR Cx, 1
        JNC @DoWords
        MovSB
        @DoWords:
        JCxZ @Skip
        Rep
          MovSW
        @Skip:
       {$Else}
        Rep
          MovSB
       {$EndIf} {Faster}
        Pop Ds
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov ECx, Length
          Mov RSi, Destination
          LEA RCx, [ ECx ]
          Mov RDi, Source
          JRCxZ @Exit
          ClD
         {$IfDef Faster}
          ShR RCx, 1
          JNC @DoWords
          MovSB
          @DoWords:
          ShR RCx, 1
          JNC @DoDWords
          MovSW
          @DoDWords:
          ShR RCx, 1
          JNC @DoQWords
          MovSD
          @DoQWords:
          JRCxZ @Exit;
          Rep
            MovSQ
         {$Else}
          JRCxZ @Exit
          Rep
            MovSB
         {$EndIf}
          @Exit:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdR R1, Destination
          LdR R2, Source
          Cmp R0, #0
          BLE .LDone
          .Loop:
          LdRB R3, [ R1 ], #1
          SubS R0, R0, #1
          StRB R3, [ R2 ], #1
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
{Untested alpha code}
        Asm
          LdR W0, Length
          LdR X1, Destination
          LdR X2, Source
          Cmp W0, WZR
          B.LE .LDone
          TBZ W0, #0, .LOver1
          LdRB W3, [ X1 ], #1
          Sub W0, W0, #1
          StRB W3, [ X2 ], #1
          .LOver1:
          TBZ W0, #1, .LOver2
          LdRH W3, [ X1 ], #2
          Sub W0, W0, #2
          StRH W3, [ X2 ], #2
          .LOver2:
          TBZ W0, #2, .LOver3
          LdR W3, [ X1 ], #4
          Sub W0, W0, #4
          StR W3, [ X2 ], #4
          .LOver3:
          CBZ W0, .LDone
          .Loop:
          LdR X3, [ X1 ], #8
          SubS W0, W0, #8
          StR X3, [ X2 ], #8
          B.Gt .Loop
          .LDone:
        End [ 'X0', 'X1', 'X2', 'X3' ];
       {$Else}
        Move( Destination, Source, Length );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Internal get.

    This procedure read the pixel black off the
    screen and returns it in the image structure
    from the predetermined location.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number,
                                            Position: Word_Type; NX_Area, Amount: Integer_Type );
      Const
        Title = 'VGA_Screen_Type.Internal_Get';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VGA screen type - Internal get image.

    This method attempts to read the image area
    off of the screen at the specified coordinates
    and return it.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VGA_Screen_Type.Internal_Get_Image';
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
        If Right > VGA_Max_X
          then
            Right := VGA_Max_X;
        If Bottom > VGA_Max_Y
          then
            Bottom := VGA_Max_Y;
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
       { Get the image }
        Initialize_Get( Image.Image_Area^, Image.X_Area, Bottom - Top );
        Hold := Get_Address( Top, Left );
        Internal_Get( Image.Image_Area^, Hold, Succ( Right - Left ), 1, Image.X_Area, Bottom - Top );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VGA screen type - Put line.

    This procedure attemtps to copy the row of
    image information onto the screen at the
    specifed location, taking care to skip all of
    the transparent pixel values.

*************************************************)

    Procedure VGA_Screen_Type.Put_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line starting' );
       {$EndIf}
        For Count := 1 to Length do
          If Source_Stuff[ Count ] <> 0
            then
              Destination_Stuff[ Count ] := Source_Stuff[ Count ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ECx, Length
        Mov ESi, Source
        JECxZ !Finished
        Mov EDi, Destination
        !Repeat1:
        LodSB
        Test Al, Al
        JZ !Over
        StoSB
        Loop !Repeat1
        Jmp !Finished
        !Over:
        Inc EDi
        Loop !Repeat1
        !Finished:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov ECx, Length
          Mov ESi, Source
          JECxZ @Finished
          Mov EDi, Destination
          @Repeat1:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @Repeat1
          Jmp @Finished
          @Over:
          Inc EDi
          Loop @Repeat1
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Cx, Length
        ClD
        JCxZ @Exit
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        @My_Loop:
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        Loop @My_Loop
        Jmp @Finished
        @Over:
        Inc Di
        Loop @My_Loop
        @Finished:
        Pop Ds
        @Exit:
      End;
     {$Else}
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov ECx, Length
          Mov RSi, Source
          LEA RCx, [ ECx ]
          Mov RDi, Destination
          JRCxZ @Finished
          ClD
          @Repeat1:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @Repeat1
          Jmp @Finished
          @Over:
          Inc RDi
          Loop @Repeat1
          @Finished:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          Cmp R0, #0
          BLE .LOut
          LdR R1, Source
          LdR R2, Destination
          .Loop:
          LdRB R3, [ R1 ], #1
          Cmp R3, #0
          StRBNE R3, [ R2 ]
          Add R2, R2, #1
          SubS R0, R0, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          Cmp W0, WZR
          B.LE .LOut
          LdR X1, Source
          LdR X2, Destination
          .Loop:
          LdRB W3, [ X1 ], #1
          CBZ W3, .LOver
          StRB W3, [ X2 ]
          .LOver:
          Add X2, X2, #1
          SubS W0, W0, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3' ];
       {$Else}
        For Count := 1 to Length do
          If Source_Stuff[ Count ] <> 0
            then
              Destination_Stuff[ Count ] := Source_Stuff[ Count ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Internal put.

    This procedure attempts to copy the given
    image to the screen (skipping the transparent
    pixels) at the specified location.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                            NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { If Amount > 0 then }
        Cmp Amount, 0
        Mov ESi, Area
        JE !Exit
        Add ESi, Position
        ClD
        Dec ESi
       { Repeat }
        !Bigloop:
        Push ESi
       { Put_Line( Area[ Position ], Hold^, Number ) }
        Mov ECx, Number
        Mov EDi, Hold
       {$IfDef Faster}
        ShR ECx, 1
        JNC !Start_Main
        LodSB
        Test Al, Al
        JZ !Over
        StoSB
        Jmp !Start_Main
        !Over:
        Inc EDi
        !Start_Main:
        JECxZ !Finished
        !My_Repeat:
        LodSW
        Test Al, Al
        JZ !Al_Is_Zero
        Test Ah, Ah
        JZ !Ah_Is_Zero
        StoSW
        Loop !My_Repeat
        Jmp !Finished
        !Al_Is_Zero:
        Inc EDi
        Test Ah, Ah
        JZ !Ah_Is_Also_Zero
        Mov Al, Ah
        StoSB
        Loop !My_Repeat
        Jmp !Finished
        !Ah_Is_Zero:
        StoSB
        !Ah_Is_Also_Zero:
        Inc EDi
        Loop !My_Repeat
       {$Else}
        !My_Repeat:
        LodSB
        Test Al, Al
        JZ !Over
        StoSB
        Loop !My_Repeat
        Jmp !Finished
        Over:
        Inc EDi
        Loop !My_Repeat
       {$EndIf} {Faster}
        !Finished:
       { Inc( Position, NX_Area ) }
        Pop ESi
       { Get_Next_Address( Hold ) }
        Mov EAx, Bytes_Per_Scan_Line
        Add ESi, NX_Area
        Add Hold, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount <= 0 }
        JG !Bigloop;
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
        Asm
          PushAD
         { If Amount > 0 then }
          Cmp Amount, 0
          Mov ESi, Area
          JE @Exit
          Add ESi, Position
          ClD
          Dec ESi
         { Repeat }
          @Bigloop:
          Mov EDx, ESi
         { Put_Line( Area[ Position ], Hold^, Number ) }
          Mov ECx, Number
          Mov EDi, Hold
         {$IfDef Faster}
          ShR ECx, 1
          JNC @Start_Main
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Jmp @Start_Main
          @Over:
          Inc EDi
          @Start_Main:
          JECxZ @Finished
          @My_Repeat:
          LodSW
          Test Al, Al
          JZ @Al_Is_Zero
          Test Ah, Ah
          JZ @Ah_Is_Zero
          StoSW
          Loop @My_Repeat
          Jmp @Finished
          @Al_Is_Zero:
          Inc EDi
          Test Ah, Ah
          JZ @Ah_Is_Also_Zero
          Mov Al, Ah
          StoSB
          Loop @My_Repeat
          Jmp @Finished
          @Ah_Is_Zero:
          StoSB
          @Ah_Is_Also_Zero:
          Inc EDi
          Loop @My_Repeat
         {$Else}
          @My_Repeat:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @My_Repeat
          Jmp @Finished
          @Over:
          Inc EDi
          Loop @My_Repeat
         {$EndIf} {Faster}
          @Finished:
         { Inc( Position, NX_Area ) }
          Mov ESi, EDx
         { Get_Next_Address( Hold ) }
          Mov EAx, Bytes_Per_Scan_Line
          Add ESi, NX_Area
          Add Hold, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Cmp Number, 0
        JE @Quit
        LDs Si, Area
        Add Si, Position
        Dec Si
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Si
       { Put_Line( Area[ Position ], Hold^, Number ) }
        Mov Cx, Number
        LEs Di, Hold
       {$IfDef Faster}
        ShR Cx, 1
        JNC @Start_Main
        LodSB
        Test Al, Al
        JZ @Over3
        StoSB
        Jmp @Start_Main
        @Over3:
        Inc Di
        @Start_Main:
        JCxZ @Finished
        @Loop2:
        LodSW
        Test Al, Al
        JZ @Al_Is_Zero
        Test Ah, Ah
        JZ @Ah_Is_Zero
        StoSW
        Loop @Loop2
        Jmp @Finished
        @Al_Is_Zero:
        Inc Di
        Test Ah, Ah
        JZ @Ah_Is_Also_Zero
        Mov [ Es:Di ], Ah
        Inc Di
        Loop @Loop2
        Jmp @Finished
        @Ah_Is_Zero:
        StoSB
        @Ah_Is_Also_Zero:
        Inc Di
        Loop @Loop2
       {$Else}
        @Around:
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        Loop @Around
        Jmp @Finished
        @Over:
        Inc Di
        Loop @Around
       {$EndIf} {Faster}
        @Finished:
       { Get_Next_Address( Hold ) }
        Mov Ax, Bytes_Per_Scan_Line
       { Inc( Position, X_Area ) }
        Pop Si
        Add word ptr Hold, Ax
        Add Si, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JNZ @Big_Loop
        @Quit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { If Amount > 0 then }
          Mov R8d, Amount
          Mov EAx, Position
          Test R8d, R8d
          JZ @Exit
          Mov RSi, Area
          LEA RAx, [ EAx - 1 ]
          Mov R9d, Number
          Add RSi, RAx
         { Repeat }
          ClD
          @Bigloop:
          Mov RBx, RSi
         { Put_Line( Area[ Position ], Hold^, Number ) }
          LEA RCx, [ R9d ]
          Mov RDi, Hold
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Start_Main
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Jmp @Start_Main
          @Over:
          Inc RDi
          @Start_Main:
          JRCxZ @Finished
          @My_Repeat:
          LodSW
          Test Al, Al
          JZ @Al_Is_Zero
          Test Ah, Ah
          JZ @Ah_Is_Zero
          StoSW
          Loop @My_Repeat
          Jmp @Finished
          @Al_Is_Zero:
          Inc RDi
          Test Ah, Ah
          JZ @Ah_Is_Also_Zero
          Mov Al, Ah
          StoSB
          Loop @My_Repeat
          Jmp @Finished
          @Ah_Is_Zero:
          StoSB
          @Ah_Is_Also_Zero:
          Inc RDi
          Loop @My_Repeat
         {$Else}
          @My_Repeat:
          LodSB
          Test Al, Al
          JZ @Over
          StoSB
          Loop @My_Repeat
          Jmp @Finished
          @Over:
          Inc RDi
          Loop @My_Repeat
         {$EndIf} {Faster}
          @Finished:
         { Inc( Position, NX_Area ) }
          Mov RSi, RBx
         { Get_Next_Address( Hold ) }
          Mov EAx, Bytes_Per_Scan_Line
          Mov ECx, NX_Area
          LEA RAx, [ EAx ]
          LEA RCx, [ ECx ]
          Add Hold, RAx
          Add RSi, RCx
         { Dec( Amount ) }
          Dec R8d
         { Until Amount <= 0 }
          JG @Bigloop
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Amount
          SubS R0, R0, #1
          BLE .LExit
          LdR R1, NX_Area
          LdR R4, Area
          LdR R5, Position
          Add R4, R4, R5
          LdR R2, Hold
          LdR R5, Bytes_Per_Scan_Line
          Sub R4, R4, #1
         (* Repeat *)
          .LBigloop:
         (* Put_Line( Area[ Position ], Hold^, Number ) *)
          LdR R3, Number
          Mov R6, R2
          Mov R7, R4
          .Loop:
          LdRB R8, [ R7 ], #1
          Cmp R8, #0
          StRBNE R8, [ R6 ]
          Add R6, R6, #1
          SubS R3, R3, #1
          BGt .Loop
         (* Position := Position + NX_Area *)
          Add R4, R4, R1
         (* Get_Next_Address( Hold ) *)
          Add R2, R2, R5
         (* Dec( Amount ) *)
          SubS R0, R0, #1
         (* Until Amount <= 0 *)
          BGt .LBigloop
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Amount
          LdRSW X1, NX_Area
          SubS W0, W0, #1
          B.LE .LExit
          LdR X4, Area
          LdR W5, Position
          Add X4, X4, X5
          LdR X2, Hold
          LdR W5, Bytes_Per_Scan_Line
          Sub X4, X4, #1
         (* Repeat *)
          .LBigloop:
         (* Put_Line( Area[ Position ], Hold^, Number ) *)
          LdR W3, Number
          Mov X6, X2
          Mov X7, X4
          .Loop:
          LdRB W8, [ X7 ], #1
          CBZ W8, .LOver
          StRB W8, [ X6 ]
          .LOver:
          Add X6, X6, #1
          SubS W3, W3, #1
          B.Gt .Loop
         (* Position := Position + NX_Area *)
          Add X4, X4, X1
         (* Get_Next_Address( Hold ) *)
          Add X2, X2, X5
         (* Dec( Amount ) *)
          SubS W0, W0, #1
         (* Until Amount <= 0 *)
          B.Gt .LBigloop
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Put finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Internal put image.

    This procedure attempts to copy the given image
    at the specified coordinates while taking care
    to skip the transparent pixels.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type );
      Const
        Title = 'VGA_Screen_Type.Internal_Put_Image';
      Var
        Hold: Pointer;
        First,
        Right,
        Bottom,
        Length,
        Height,
        My_X_Size: LongInt;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform the calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > VGA_Max_X
          then
            Right := VGA_Max_X;
        Adjustment := Left < VGA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VGA_Min_X;
            End
          else
            First := 1;
        If Bottom > VGA_Max_Y
          then
            Bottom := VGA_Max_Y;
        If Top < VGA_Min_Y
          then
            Begin
              Height := Pred( Bottom );
              My_X_Size := Image.X_Area;
              Dec( First, My_X_Size * Pred( Top ) );
              Top := VGA_Min_Y;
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
              Internal_Put( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height, X_Area );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VGA screen type - Exchange line.

    This procedure attempts to exchange a row of
    pixels with those of the supplied row taking
    care to skip the transparent pixels in both
    area.

*************************************************)

    Procedure VGA_Screen_Type.Exchange_Line( Var Source, Destination; Length: Word_Type );
     {$IfNDef Optimize}
      Var
        My_Source: BImage_Type absolute Source;
        My_Destination: BImage_Type absolute Destination;
        Count: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
        For Count := 1 to Length do
          If ( My_Source[ Count ] <> 0 ) and ( My_Destination[ Count ] <> 0 )
            then
              Begin
                Temporary := My_Source[ Count ];
                My_Source[ Count ] := My_Destination[ Count ];
                My_Destination[ Count ] := Temporary;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ECx, Length
        Mov ESi, Source
        JECxZ !Exit
        Mov EDi, Destination
        !Around:
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Over
        Mov Bl, [ EDi ]
        Test Bl, Bl
        JZ !Over
        Mov [ EDi ], Al
        Mov [ ESi ], Bl
        !Over:
        Inc EDi
        Inc ESi
        Loop !Around
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
        Asm
          PushAD
          ClD
          Mov ECx, Length
          Mov ESi, Source
          JECxZ @Exit
          Mov EDi, Destination
          @Around:
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ EDi ]
          Test Bl, Bl
          JZ @Over
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          @Over:
          Inc EDi
          Inc ESi
          Loop @Around
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Cx, Length
        ClD
        JCxZ @Exit
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        @Around:
        Mov Al, [ Ds:Si ]
        Test Al, Al
        JZ @Over
        Mov Bl, [ Es:Di ]
        Test Bl, Bl
        JZ @Over
        Mov [ Es:Di ], Al
        Mov [ Ds:Si ], Bl
        @Over:
        Inc Si
        Inc Di
        Loop @Around
        Pop Ds
        @Exit:
      End;
     {$Else}
      Var
        My_Source: BImage_Type absolute Source;
        My_Destination: BImage_Type absolute Destination;
        Count: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov ECx, Length
          Mov RSi, Source
          LEA RCx, [ ECx ]
          Mov RDi, Destination
          JRCxZ @Exit
          ClD
          @Around:
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ RDi ]
          Test Bl, Bl
          JZ @Over
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          @Over:
          Inc RDi
          Inc RSi
          Loop @Around
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          Cmp R0, #0
          BLE .LOut
          LdR R1, Source
          LdR R2, Destination
          .Loop:
          LdRB R3, [ R1 ]
          Cmp R3, #0
          BEq .LOver
          LdRB R4, [ R2 ]
          Cmp R4, #0
          BEq .LOver
          StRB R3, [ R2 ]
          StRB R4, [ R1 ]
          .LOver:
          Add R1, R1, #1
          Add R2, R2, #1
          SubS R0, R0, #1
          BGt .Loop
          .LOut:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          Cmp W0, WZR
          B.LE .LOut
          LdR X1, Source
          LdR X2, Destination
          .Loop:
          LdRB W3, [ X1 ]
          LdRB W4, [ X2 ]
          CBZ W3, .LOver
          CBZ W4, .LOver
          StRB W3, [ X2 ]
          StRB W4, [ X1 ]
          .LOver:
          Add X1, X1, #1
          Add X2, X2, #1
          SubS W0, W0, #1
          B.Gt .Loop
          .LOut:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        For Count := 1 to Length do
          If ( My_Source[ Count ] <> 0 ) and ( My_Destination[ Count ] <> 0 )
            then
              Begin
                Temporary := My_Source[ Count ];
                My_Source[ Count ] := My_Destination[ Count ];
                My_Destination[ Count ] := Temporary;
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Exchange_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Internal exchange.

    This procedure attempts to exchange the image
    pixels with those on the screen taking care to
    skip transparent ones at the pre-determined
    location.

*************************************************)

    Procedure VGA_Screen_Type.Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                 NX_Area, Amount: Integer_Type; Bytes_Per_Scan_Line: Word_Type );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
       { If Amount > 0 then }
        Cmp Amount, 0
        JLE !Exit
        Cmp Number, 0
       { Repeat }
        Mov ESi, Area
        JLE !Exit
        Add ESi, Position
        ClD
        Dec ESi
        !BigLoop:
        Push ESi
       { Exchange_Line( Area[ Position ], Hold^, Number ) }
        Mov ECx, Number
        Mov EDi, Hold
       {$IfDef Faster}
        ShR ECx, 1
        JNC !Start_Main
        Mov Al, [ EDi ]
        Test Al, Al
        JZ !Over
        Mov Bl, [ ESi ]
        Test Bl, Bl
        JZ !Over
        Mov [ EDi ], Bl
        Mov [ ESi ], Al
        !Over:
        Inc ESi
        Inc EDi
        !Start_Main:
        JECxZ !Finished
        !Around:
        Mov Ax, [ EDi ]
        Mov Bx, [ ESi ]
        Test Al, Al
        JZ !Over1
        Test Bl, Bl
        JZ !Over1
        Test Ah, Ah
        JZ !Over2
        Test Bh, Bh
        JZ !Over2
        Mov [ ESi ], Ax
        Mov [ EDi ], Bx
        Add ESi, 2
        Add EDi, 2
        Loop !Around
        Jmp !Finished
        !Over2:
        Mov [ ESi ], Al
        Mov [ EDi ], Bl
        Add ESi, 2
        Add EDi, 2
        Loop !Around
        Jmp !Finished
        !Over1:
        Inc ESi
        Inc EDi
        Test Ah, Ah
        JZ !Over3
        Test Bh, Bh
        JZ !Over3
        Mov [ ESi ], Ah
        Mov [ EDi ], Bh
        !Over3:
        Inc ESi
        Inc EDi
        Loop !Around
       {$Else}
        !Around:
        Mov Al, [ ESi ]
        Test Al, Al
        JZ !Over
        Mov Bl, [ EDi ]
        Test Bl, Bl
        JZ !Over
        Mov [ EDi ], Al
        Mov [ ESi ], Bl
        !Over:
        Inc ESi
        Inc EDi
        Loop !Around
       {$EndIf} {Faster}
        !Finished:
       { Inc( Position, NX_Area ) }
        Pop ESi
       { Get_Next_Address( Hold ) }
        Mov EAx, Bytes_Per_Scan_Line
        Add ESi, NX_Area
        Add Hold, EAx
       { Dec( Amount ) }
        Dec dword ptr Amount
       { Until Amount < 0 }
        JG !BigLoop
        !Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
        Asm
          PushAD
         { If Amount > 0 then }
          Cmp Amount, 0
          JLE @Exit
          Cmp Number, 0
         { Repeat }
          Mov ESi, Area
          JLE @Exit
          Add ESi, Position
          ClD
          Dec ESi
          @BigLoop:
          Push ESi
         { Exchange_Line( Area[ Position ], Hold^, Number ) }
          Mov ECx, Number
          Mov EDi, Hold
         {$IfDef Faster}
          ShR ECx, 1
          JNC @Start_Main
          Mov Al, [ EDi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ ESi ]
          Test Bl, Bl
          JZ @Over
          Mov [ EDi ], Bl
          Mov [ ESi ], Al
          @Over:
          Inc ESi
          Inc EDi
          @Start_Main:
          JECxZ @Finished
          @Around:
          Mov Ax, [ EDi ]
          Mov Bx, [ ESi ]
          Test Al, Al
          JZ @Over1
          Test Bl, Bl
          JZ @Over1
          Test Ah, Ah
          JZ @Over2
          Test Bh, Bh
          JZ @Over2
          Mov [ ESi ], Ax
          Mov [ EDi ], Bx
          Add ESi, 2
          Add EDi, 2
          Loop @Around
          Jmp @Finished
          @Over2:
          Mov [ ESi ], Al
          Mov [ EDi ], Bl
          Add ESi, 2
          Add EDi, 2
          Loop @Around
          Jmp @Finished
          @Over1:
          Inc ESi
          Inc EDi
          Test Ah, Ah
          JZ @Over3
          Test Bh, Bh
          JZ @Over3
          Mov [ ESi ], Ah
          Mov [ EDi ], Bh
          @Over3:
         {$Else}
          @Around:
          Mov Al, [ ESi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ EDi ]
          Test Bl, Bl
          JZ @Over
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          @Over:
         {$EndIf} {Faster}
          Inc ESi
          Inc EDi
          Loop @Around
          @Finished:
         { Inc( Position, NX_Area ) }
          Pop ESi
         { Get_Next_Address( Hold ) }
          Mov EAx, Bytes_Per_Scan_Line
          Add ESi, NX_Area
          Add Hold, EAx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JG @BigLoop
          @Exit:
          PopAD
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Cmp Number, 0
        JE @Quit
        LEs Di, Area
        Add Di, Position
        Dec Di
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Di
       { Exchange_Line( Area[ Position ], Hold^, Number ) }
        Mov Cx, Number
        LDs Si, Hold
       {$IfDef Faster}
        ShR Cx, 1
        JNC @Start_Main
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over
        Mov Bl, [ Ds:Si ]
        Test Bl, Bl
        JZ @Over
        Mov [ Es:Di ], Bl
        Mov [ Ds:Si ], Al
        @Over:
        Inc Di
        Inc Si
        @Start_Main:
        JCxZ @Finished
        @Around:
        Mov Ax, [ Es:Di ]
        Mov Bx, [ Ds:Si ]
        Test Al, Al
        JZ @Over1
        Test Bl, Bl
        JZ @Over1
        Test Ah, Ah
        JZ @Over2
        Test Bh, Bh
        JZ @Over2
        Mov [ Ds:Si ], Ax
        Mov [ Es:Di ], Bx
        Add Si, 2
        Add Di, 2
        Loop @Around
        Jmp @Finished
        @Over2:
        Mov [ Ds:Si ], Al
        Mov [ Es:Di ], Bl
        Add Si, 2
        Add Di, 2
        Loop @Around
        Jmp @Finished
        @Over1:
        Inc Si
        Inc Di
        Test Ah, Ah
        JZ @Over3
        Test Bh, Bh
        JZ @Over3
        Mov [ Ds:Si ], Ah
        Mov [ Es:Di ], Bh
        @Over3:
       {$Else}
        @Around:
        Mov Al, [ Es:Di ]
        Test Al, Al
        JZ @Over
        Mov Bl, [ Ds:Si ]
        Test Bl, Bl
        JZ @Over
        Mov [ Ds:Si ], Al
        Mov [ Es:Di ], Bl
        @Over:
       {$EndIf} {Faster}
        Inc Si
        Inc Di
        Loop @Around
        @Finished:
       { Get_Next_Address( Hold ) }
        Mov Ax, Bytes_Per_Scan_Line
       { Inc( Position, NX_Area ) }
        Pop Di
        Add word ptr Hold, Ax
        Add Di, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JNZ @Big_Loop
        @Quit:
        Pop Ds
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8d, Amount
         { If Amount > 0 then }
          Test R8d, R8d { Cmp R8d,0 }
          JLE @Exit
          LEA R8, [ R8d ]
          Cmp Number, 0
          JLE @Exit
         { Repeat }
          Mov EAx, Position
          Mov RSi, Area
          LEA RAx, [ EAx - 1 ]
          Mov R9d, Bytes_Per_Scan_Line
          Mov R10d, NX_Area
          Add RSi, RAx
          LEA R9, [ R9d ]
          LEA R10, [ R10d ]
          ClD
          @BigLoop:
         { Exchange_Line( Area[ Position ], Hold^, Number ) }
          Mov ECx, Number
          Mov RDi, Hold
          LEA RCx, [ ECx ]
          Mov RDx, RSi
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Start_Main
          Mov Al, [ RDi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ RSi ]
          Test Bl, Bl
          JZ @Over
          Mov [ RDi ], Bl
          Mov [ RSi ], Al
          @Over:
          Inc RSi
          Inc RDi
          @Start_Main:
          JRCxZ @Finished
          @Around:
          Mov Ax, [ RDi ]
          Mov Bx, [ RSi ]
          Test Al, Al
          JZ @Over1
          Test Bl, Bl
          JZ @Over1
          Test Ah, Ah
          JZ @Over2
          Test Bh, Bh
          JZ @Over2
          Mov [ RSi ], Ax
          Mov [ RDi ], Bx
          LEA RSi, [ RSi + 2 ]
          LEA RDi, [ RDi + 2 ]
          Loop @Around
          Jmp @Finished
          @Over2:
          Mov [ RSi ], Al
          Mov [ RDi ], Bl
          LEA RSi, [ RSi + 2 ]
          LEA RDi, [ RDi + 2 ]
          Loop @Around
          Jmp @Finished
          @Over1:
          Inc RSi
          Inc RDi
          Test Ah, Ah
          JZ @Over3
          Test Bh, Bh
          JZ @Over3
          Mov [ RSi ], Ah
          Mov [ RDi ], Bh
          @Over3:
         {$Else}
          @Around:
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Over
          Mov Bl, [ RDi ]
          Test Bl, Bl
          JZ @Over
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          @Over:
         {$EndIf} {Faster}
          Inc RSi
          Inc RDi
          Loop @Around
          @Finished:
         { Inc( Position, NX_Area ) }
          Mov RSi, RDx
         { Get_Next_Address( Hold ) }
          Add Hold, R9
          Add RSi, R10
         { Dec( Amount ) }
          Dec R8
         { Until Amount < 0 }
          JG @BigLoop
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* If Amount > 0 then *)
          LdR R0, Amount
          Cmp R0, #0
          BLE .LExit
          LdR R4, Number
          Cmp R4, #0
          BLE .LExit
         (* Repeat *)
          LdR R1, Position
          LdR R8, Area
          Add R8, R8, R1
          Sub R8, R8, #1
          LdR R5, Hold
          .LBigLoop:
          Mov R7, R8
         (* Exchange_Line( Area[ Position ], Hold^, Number ) *)
          Mov R3, R4
          Mov R6, R5
          .LAround:
          LdRB R1, [ R7 ]
          Cmp R1, #0
          BEq .LOver
          LdRB R2, [ R6 ]
          Cmp R2, #0
          BEq .LOver
          StRB R1, [ R6 ]
          StRB R2, [ R7 ]
          .LOver:
          Add R7, R7, #1
          Add R6, R6, #1
          SubS R3, R3, #1
          BGt .LAround
         (* Inc( Position, NX_Area ) *)
          LdR R1, NX_Area
         (* Get_Next_Address( Hold ) *)
          LdR R2, Bytes_Per_Scan_Line
          Add R8, R8, R1
          Add R5, R5, R2
         (* Dec( Amount ) *)
          SubS R0, R0, #1
         (* Until Amount < 0 *)
          BGt .LBigLoop
          .LExit:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
       {$Else}
       {$IfDef Arm64}
        Asm
         (* If Amount > 0 then *)
          LdR W0, Amount
          LdR W4, Number
          Cmp W0, WZR
          B.LE .LExit
          Cmp W4, WZR
          B.LE .LExit
         (* Repeat *)
          LdR W1, Position
          LdR X8, Area
          LdR X5, Hold
          Add X8, X8, X1
          Sub X8, X8, #1
          .LBigLoop:
          Mov X7, X8
         (* Exchange_Line( Area[ Position ], Hold^, Number ) *)
          Mov X3, X4
          Mov X6, X5
          .LAround:
          LdRB W1, [ X7 ]
          CBZ W1, .LOver
          LdRB W2, [ X6 ]
          CBZ W2, .LOver
          StRB W1, [ X6 ]
          StRB W2, [ X7 ]
          .LOver:
          Add X6, X6, #1
          Add X7, X7, #1
          SubS W3, W3, #1
          B.Gt .LAround
         (* Inc( Position, NX_Area ) *)
          LdRSW X1, NX_Area
         (* Get_Next_Address( Hold ) *)
          LdR W2, Bytes_Per_Scan_Line
          Add X8, X8, X1
          Add X5, X5, X2
         (* Dec( Amount ) *)
          SubS W0, W0, #1
         (* Until Amount < 0 *)
          B.Gt .LBigLoop
          .LExit:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number );
            Get_Next_Address( Hold );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Internal_Exchange finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(***********************************************************

  Procedure:  VGA screen type - Internal exchange image.

    This method attempts to exchange the given image with
    the screen image at the given coordinates taking care to
    skip the transparent pixels.

***********************************************************)

    Procedure VGA_Screen_Type.Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type; Var My_Data: Quick_Object );
      Const
        Title = 'VGA_Screen_Type.Internal_Exchange_Image';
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
        If Right > VGA_Max_X
          then
            Right := VGA_Max_X;
        Adjustment := Left < VGA_Min_X;
        If Adjustment
          then
            Begin
              My_Data.Position := 1 - Pred( Left );
              Left := VGA_Min_X;
            End
          else
            My_Data.Position := 1;
        If Bottom > VGA_Max_Y
          then
            Bottom := VGA_Max_Y;
        If Top < VGA_Min_Y
          then
            Begin
              My_Data.Height := Pred( Bottom );
              Width := My_Data.X_Area;
              Dec( My_Data.Position, ( Width * Pred( Top ) ) );
              Top := VGA_Min_Y;
            End
          else
            My_Data.Height := Bottom - Top;
        My_Data.Hold := Get_Address( Top, Left );
        My_Data.Bank := 0;
        My_Data.Visible := True;
        My_Data.Length := Succ( Right - Left );
        If Adjustment
          then
            Dec( My_Data.Length );
       { Perform exchange }
        With My_Data do
          If ( Height > 0 ) and ( Length > 0 )
            then
              Internal_Exchange( Image.Image_Area^, Hold, Length, Position, My_Data.X_Area, Height, Self.X_Area );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  VGA screen type - Get address.

    This function returns the screen byte location
    cooresponding to the given screen coordinates.

*************************************************)

    Function VGA_Screen_Type.Get_Address( Row, Column: Word_Type ): Pointer;
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address starting' );
       {$EndIf}
        Get_Address := Addr( Image_Area^[ Succ( ( Row * X_Area ) + Column ) ] );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EDi, Self
        MovZX EDx, word ptr [ EDi ].VGA_Screen_Type.X_Area
        Mov EAx, Row
        Mul EDx
        Add EAx, Column
        Add EAx, [ EDi ].VGA_Screen_Type.Image_Area
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EDx
          Push EDi
          Mov EDi, Self
          MovZX EDx, [ EDi ].VGA_Screen_Type.X_Area
          Mov EAx, Row
          Mul EDx
          Add EAx, Column
          Add EAx, [ EDi ].VGA_Screen_Type.Image_Area
         {$IfDef FreePascal}
          Mov @Result, EAx
         {$Else}
          Mov Result, EAx
         {$EndIf}
          Pop EDi
          Pop EDx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Self
        Mov Ax, Row
        Mul [ Es:Di ].VGA_Screen_Type.X_Area
        Add Ax, Column
        Mov Dx, word ptr [ Es:Di ].VGA_Screen_Type.Image_Area + 2
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          Mov EAx, Row
          MovZX EDx, [ RSi ].VGA_Screen_Type.X_Area
          Mul EDx
          Add EAx, Column
          LEA RAx, [ EAx ]
          Add RAx, [ RSi ].VGA_Screen_Type.Image_Area
         {$IfDef Prefetch}
          Prefetch [ RAx ]
         {$EndIf}
          Mov @Result, RAx
        End [ 'RAx', 'RSi', 'RDx' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
          LdRH R1, [ R0, VGA_Screen_Type.X_Area ]
          LdR R2, Row
          LdR R3, Column
          LdR R4, [ R0, VGA_Screen_Type.Image_Area ]
          MlA R1, R1, R2, R3
          Add R1, R1, R4
          StR R1, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdR W2, Row
          LdR W3, Column
          LdRH W1, [ X0, VGA_Screen_Type.X_Area ]
          LdR X4, [ X0, VGA_Screen_Type.Image_Area ]! (* Bypass alignment problem *)
          UMAddL X1, W1, W2, X3
          Add X1, X1, X4
          StR X1, __Result
        End [ 'X0', 'W1', 'W2', 'X3', 'X4' ];
       {$Else}
        Get_Address := Addr( Image_Area^[ Succ( ( Row * X_Area ) + Column ) ] );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VGA screen type - Get next address.

    This procedure returns the address of the
    pixel location directly below the supplied
    one.

*************************************************)

    Procedure VGA_Screen_Type.Get_Next_Address( Var Where: Pointer );
     {$IfNDef Optimize}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
        Inc( Pointer_Remap( Where ), X_Area );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Self
        Mov EDi, Where
        MovZX EAx, word ptr [ ESi ].VGA_Screen_Type.X_Area
        Add [ EDi ], EAx
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
        Asm
          Push ESi
          Push EAx
          Mov ESi, Self
          MovZX EAx, [ ESi ].VGA_Screen_Type.X_Area
          Mov ESi, Where
          Add [ ESi ], EAx
          Pop EAx
          Pop ESi
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Self
        Mov Ax, [ Es:Di ].VGA_Screen_Type.X_Area
        LEs Di, Where
        Add [ Es:Di ], Ax
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Self
          MovZX RAx, [ RSi ].VGA_Screen_Type.X_Area
          Mov RSi, Where
          Add [ RSi ], RAx
        End [ 'RAx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
          LdRH R1, [ R0, VGA_Screen_Type.X_Area ]
          LdR R0, Where
          LdR R2, [ R0 ]
          Add R2, R2, R1
          StR R2, [ R0 ]
        End [ 'R0', 'R1', 'R2' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, __Self
          LdR X1, Where
          LdRH W2, [ X0, VGA_Screen_Type.X_Area ]
          LdR X3, [ X1 ]
          Add X3, X3, X2
          StR X3, [ X1 ]
        End [ 'X0', 'X1', 'X2', 'X3' ];
       {$Else}
        Inc( Where, X_Area );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VGA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Function:  VGA screen type - Draw horizontal line.

    This function draws a horizontal line of the
    specified color pixels on the screen at the
    specified coordinates.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function VGA_Screen_Type.Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type;
      Const
        Title = 'VGA_Screen_Type.Draw_Horizontal_Line';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Right = Left
          then
            Begin
             { Draw pixel for single point }
              My_Result := Plot_Pixel( Left, Top, Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VGALow8.' + Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            If Extra_Data <> Nil
              then
                Begin
                 { Draw horizontal line }
                  FillChar( Extra_Data^, SizeOf( Array_Type ), Color );
                  If Right > Left
                    then
                      Fill_Horizontal_Line( Left, Top, Right, Extra_Data^ )
                    else
                      Fill_Horizontal_Line( Right, Top, Left, Extra_Data^ );
                End;
       { Set the return code }
        Draw_Horizontal_Line := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  VGA screen type - Internal quick replace image.

    This function attempts to quickly exchange the image
    that was previously exchanged with it using the already
    calculated information to reduce overhead.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function VGA_Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type;
      Const
        Title = 'VGA_Screen_Type.Internal_Quick_Replace_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform the exchange }
        With Last_Data do
          Internal_Exchange( BImage_Type( Area^ ), Hold, Length, Position, Last_Data.X_Area, Height, Self.X_Area );
       { Set the return code }
        Internal_Quick_Replace_Image := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  VGA screen type - Internal fill horizontal line.

    This procedure attempts to write to the screen a row of
    pixels at the specifed coordinates.

***********************************************************)

    Procedure VGA_Screen_Type.Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data );
      Const
        Title = 'VGA_Screen_Type.Internal_Fill_Horizontal_Line';
      Var
        Where: Pointer;
       {$IfDef Arm}
        MaxX_Local,
        MaxY_Local: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Optimize}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Row
          ClD
          Cmp EAx, VGA_Max_Y
          Mov EBx, Left
          JG !No_Good
          Cmp EBx, VGA_Max_X
          Mov ECx, Right
          JG !No_Good
          Cmp EBx, ECx
          Mov EDi, Self
          JG !No_Good
          Cmp ECx, VGA_Max_X
          JLE !Skip
          Mov ECx, VGA_Max_X
          !Skip:
          MovZX EDx, word ptr [ EDi ].VGA_Screen_Type.X_Area
          Sub ECx, EBx
          Mul EDx
          Mov EDi, [ EDi ].VGA_Screen_Type.Image_Area
          Inc ECx
          Add EAx, EBx
          Mov ESi, Data
          Add EDi, EAx
          Rep
            MovSB
          !No_Good:
        End;
       {$Else}
        Asm
          PushAD
          Mov EAx, Row
          ClD
          Cmp EAx, VGA_Max_Y
          Mov EBx, Left
          JG @No_Good
          Cmp EBx, VGA_Max_X
          Mov ECx, Right
          JG @No_Good
          Cmp EBx, ECx
          Mov EDi, Self
          JG @No_Good
          Cmp ECx, VGA_Max_X
          JLE @Skip
          Mov ECx, VGA_Max_X
          @Skip:
          MovZX EDx, [ EDi ].VGA_Screen_Type.X_Area
          Sub ECx, EBx
          Mul EDx
          Mov EDi, [ EDi ].VGA_Screen_Type.Image_Area
          Inc ECx
          Add EAx, EBx
          Mov ESi, Data
          Add EDi, EAx
          Rep
            MovSB
          @No_Good:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          ClD
          Cmp word ptr Row + 2, 0
          Mov Ax, word ptr Row
          JNE @No_Good
          Cmp Ax, VGA_Max_Y
          JA @No_Good
          Cmp word ptr Left + 2, 0
          JNE @No_Good
          Mov Bx, word ptr Left
          Cmp Bx, VGA_Max_X
          JA @No_Good
          Cmp word ptr Right + 2, 0
          JNE @No_Good
          Cmp Bx, word ptr Right
          JA @No_Good
          Mov Cx, word ptr Right
          Cmp Cx, VGA_Max_X
          JBE @Skip
          Mov Cx, VGA_Max_X
          @Skip:
          Sub Cx, Bx
          LEs Di, Self
          Inc Cx
          Mul [ Es:Di ].VGA_Screen_Type.X_Area
          Mov Es, word ptr [ Es:Di ].VGA_Screen_Type.Image_Area + 2
          Add Ax, Bx
          Push Ds
          Mov Di, Ax
          LDs Si, Data
          Rep
            MovSB
          Pop Ds
          @No_Good:
        End;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov EAx, Row
          Mov EBx, Left
          Mov ECx, Right
          Cmp EAx, VGA_Max_Y
          JG @No_Good
          Cmp EBx, VGA_Max_X
          JG @No_Good
          Cmp EBx, ECx
          JG @No_Good
          Cmp ECx, VGA_Max_X
          JLE @Skip
          Mov ECx, VGA_Max_X
          @Skip:
          Mov RDi, Self
          LEA RAx, [ EAx ]
          MovZX RDx, [ RDi ].VGA_Screen_Type.X_Area
          Sub ECx, EBx
          LEA RBx, [ EBx ]
          Mul RDx
          Mov RDi, [ RDi ].VGA_Screen_Type.Image_Area
          LEA RCx, [ ECx + 1 ]
          Add RAx, RBx
          Mov RSi, Data
          Add RDi, RAx
          ClD
          Rep
            MovSB
          @No_Good:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm}
        MaxX_Local := VGA_Max_X;
        MaxY_Local := VGA_Max_Y;
       {$IfDef Arm32}
        Asm
          LdR R1, Row
          LdR R6, MaxY_Local
          Cmp R1, R6
          BGt .LNoGood
          LdR R2, Left
          LdR R7, MaxX_Local
          Cmp R2, R7
          BGt .LNoGood
          LdR R3, Right
          Cmp R2, R3
          BGt .LNoGood
          Cmp R3, R7
          MovGt R3, R7
          LdR R5, __Self
          LdRH R4, [ R5, VGA_Screen_Type.X_Area ]
          Sub R3, R3, R2
          Mul R1, R1, R4
          LdR R5, [ R5, VGA_Screen_Type.Image_Area ]
          Add R3, R3, #1
          Add R1, R1, R2
          LdR R6, Data
          Add R5, R5, R1
          .Loop:
          LdRB R0, [ R6 ], #1
          StRB R0, [ R5 ], #1
          SubS R3, R3, #1
          BGt .Loop
          .LNoGood:
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRSW X1, Row
          LdRSW X2, Left
          LdRSW X3, Right
          LdRSW X6, MaxY_Local
          LdRSW X7, MaxX_Local
          Cmp X1, X6
          B.Gt .LNoGood
          Cmp X2, X3
          B.Gt .LNoGood
          Cmp X2, X7
          B.Gt .LNoGood
          Cmp X3, X7
          B.LE .LOver1
          Mov X3, X7
          .LOver1:
          LdR X5, __Self
          LdRH W4, [ X5, VGA_Screen_Type.X_Area ]
          LdR X8, [ X5, VGA_Screen_Type.Image_Area ]! (* Bypass alignment problem *)
          Sub X3, X3, X2
          Add X3, X3, #1
          MAdd X1, X1, X4, X2
          LdR X6, Data
          Add X8, X8, X1
          .Loop:
          LdRB W0, [ X6 ], #1
          SubS X3, X3, #1
          StRB W0, [ X8 ], #1
          B.Gt .Loop
          .LNoGood:
        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
       {$Else}
        If ( Row <= MyY_Local ) and ( Left <= MyX_Local ) and ( Left <= Right )
          then
            Begin
              If Right > MyX_Local
                then
                  Right := MyX_Local;
              Where := Get_Address( Row, Left );
              Move( Data, Where^, Succ( Right - Left ) );
            End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$Else}
        If ( Row <= VGA_Max_Y ) and ( Left <= VGA_Max_X ) and ( Left <= Right )
          then
            Begin
              If Right > VGA_Max_X
                then
                  Right := VGA_Max_X;
              Where := Get_Address( Row, Left );
              Move( Data, Where^, Succ( Right - Left ) );
            End;
       {$EndIf} {Arm}
       {$EndIf} {AMD64}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$Else}
        If ( Row <= VGA_Max_Y ) and ( Left <= VGA_Max_X ) and ( Left <= Right )
          then
            Begin
              If Right > VGA_Max_X
                then
                  Right := VGA_Max_X;
              Where := Get_Address( Row, Left );
              Move( Data, Where^, Succ( Right - Left ) );
            End;
       {$EndIf} {Optimize}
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
   {$IfDef PTrace}
    WriteOut( 'VGALow8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'VGALow8.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Pointer_Remap ) <> SizeOf( Pointer )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'VGALow8: Pointer_Remap size mis-match!' );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, 'VGALow8: Pointer_Remap size matchup error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'VGALow8: Pointer_Remap size mis-match!', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'VGALow8 started' );
   {$EndIf}
  End.


