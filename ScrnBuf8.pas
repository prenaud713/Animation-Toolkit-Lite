(*****************************************************************************

  Screen Buffer 8
    Unit version 5.65

    Takes care of updating the real screen under the various operating
    systems, so that my device independent code can go  about it's business
    as if nothing is different.   This code is designed solely for the
    PPToolKit animation library and may produce unpredictable results if used
    seperately.

  Features:
    -  Useable in both OS/2 full screen mode and Presentation manager or
       only graphic mode with Windows and Linux.
    -  Creates a screen buffer for use in graphics mode to make programming
       and debugging easy.
    -  Uses a screen buffer to keep updates while the program is in the
       background.
    -  Uses additional threads for added stability and security, especially
       in OS/2.
    -  Extensive error correction code built in to handle improper conditions.
    -  The DIVE system runs with it's very own independent window but passes
       some of it's input back to the original program window.  This increases
       the program's stability greatly.

  Limitations:
    -  The code has major system dependent routines which means the whole
       system must be used entirely for the screen system or unfortuanate
       circumstances can result.
    -  Due to the nature of operating systems some input will never reach
       the code.  Of course what does and doesn't depends on the operating
       system.

  Notes:
    I can't believe how stupidly the Window message queue works compared to
      OS/2!  Honestly, it has to send an error code to quit the loop?
    OS/2 automatically converts the scroll wheel values to arrow key-presses,
      so this code doesn't really need to deal with it specifically.

  Versions:
    0.10 - Original code minus the palette changing code.
    0.20 - Added trace code to find out why changing the palette generated an
           error.
    0.30 - Major overhall to create a virtual palette and screen buffer.
    0.40 - Fixed the palette error, but palette seems to end up entirely
           black.
    0.50 - Added code to restore the screen after returning to the foreground.
    0.60 - Added extra semaphore code to allow multitasking access to screen
           buffer.
    0.70 - Added additional code to support program starting in background,
           also works better when using the debugger.
    0.80 - Updated code to work with multiple bank screen buffers.
    0.90 - Finally finished code to set up right palette
    1.00 - Added code to support multiple operating system tries.
    2.00 - Major update to offer DIVE support.
    2.10 - Update code to support DIVE in 256 color mode with own palette.
    3.00 - Added support for Windos95
    3.10 - Restructured code for better windos95 support.
    3.20 - Updated code for direct pointer support.
    3.30 - Updated code for Virtual Pascal
    3.40 - Altered code to use system event semaphores.
    3.50 - Readjusted code to work properly for Windows.
    3.60 - Altered code to allow indirect screen update option.
    3.70 - Added procedure to dispose of screen buffer.
    3.80 - Updated unit to include initialization procedure.
    4.00 - Updated code to use directDraw under Windows.
    4.10 - Updated code to support Free Pascal compiler.
    5.00 - Reworked code to eliminate the need for WinCRT.
    5.10 - Updated code to use threads unit and Trace unit.
    5.20 - Updated code for new version of Free Pascal.
    5.30 - Updated code for Delphi and Windows64.
    5.31 - Added code to process control arrows in Windows.
    5.40 - Added code for initializing Sound system in Windows.
    5.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    5.50 - Updated the code for Linux support.
    5.60 - Updated code to handle exceptions better.
    5.61 - Minor code improvments.
    5.62 - Updated code for tracing.
    5.63 - Various updates.
    5.64 - revision to deal with window resizing issues in Linux.
    5.65 - Upated to handle mouse scroll events.

  Authors:
    Paul Renaud - 2024, 2016-2022, 2001-2003, 1997-1999.

  Dedication:
    To Mary: The Immaculate Conception.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 2+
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

******************************************************************************)

Unit ScrnBuf8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
     {$IfDef OS2}
      DIVE,
     {$EndIf}
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { If true, The main window is instructed to quit when the DIVE window is prematurely closed }
      Stop_On_Close: Boolean = True;

     {$IfDef FreePascal}
      NullHandle = 0;
      wm_VrnEnabled = $7F;
      wm_VrnDisabled = $7E;
     {$EndIf}

    Var
     { Holds the DIVE buffer }
      DIVE_Buffer: Pointer;

     { Holds the width of the DIVE window }
      DIVE_Width,

     { Holds the height of the DIVE window }
      DIVE_Height,

     { Holds the bits per pixel for the system }
      DIVE_Pixel_Depth: LongInt;

     {$IfDef OS2}
      DIVE_Real_Buffer: Pointer;

     { Holds the buffer number for the DIVE window }
      DIVE_Buffer_Number,

     { Holds the color depth for the DIVE window routines }
      DIVE_Source_Format,

     { Holds information for the DIVE system }
      DIVE_Buffer_Scan_Lines,
      DIVE_Buffer_Scan_Line_Bytes: LongInt;

     { Used to query the system of the DIVE capabilities }
      DIVE_Query: DIVE_Caps;
     {$EndIf} {OS/2}

     { This signals to the calling program that the DIVE system has started }
      DIVE_Ready,

     { This tells the DIVE thread that it's a go. }
      Go_DIVE_Thread,

     { This signals to the DIVE routines that the DIVE blit thread is finished }
      DIVE_Thread_Finished: Event_Semaphore_Type;

     {$IfDef Linux}
     { This signals to the X-Window that it's time to exit }
      Time_To_Leave: Signal_Semaphore_Type;
     {$EndIf}

(***************************************

  Function:  Update screen.

    This function attempts to update the
    video screen.  Transmit direct
    effects the way the screen is
    updated in presentation manager mode
    If it's true, the screen is directly
    updated which will force a complete
    redraw.  If it's false, the screen
    is updated by the window's own
    thread which can result in dropped
    frames on slower machines.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Update_Screen( Transmit_Direct: Boolean ): Integer_Type;

{----------------------------------------------------------------------------}

  Implementation

   { Used to generate faster alternative code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Creates extra code to activate the WinCRT keypress repeat }
    {$UnDef Repeat_Reactivate}
    {$Define Repeat_Reactivate}

   { Used to generate additional code that writes a trace file }
    {$UnDef Trace}
    {$Define noTrace}

   { Used to generate additional tracing code }
    {$UnDef Trace2}
    {$Define noTrace2}

   { Used to generate thread tracing code }
    {$UnDef ThreadTrace}
    {$Define noThreadTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Linux}
      KeySym,
      LnxBltz,
      LnXStart,
      LinuxAPI,
      X_Lib,
      X_Util,
     {$IfDef VirtualPascal}
      Strings,
     {$EndIf} {VP}
     {$EndIf} {Lnx}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      BseDOS,
      BseSub,
      PmGpi,
      PmWin,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
      OS2Def,
      OS2PMAPI,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      DosCalls,
      OS2Def,
      PMGPI,
      PMWin,
      VioCalls,
     {$EndIf} {FP}
      OS2Supp,
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
      DDraw,
     {$IfDef Delphi}
      Messages,
     {$EndIf} {D}
     {$IfDef SpeedPascal}
      WinBase,
      WinGDI,
      WinUser,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      Use16,  { Restore use of the 16 bit integer }
     {$EndIf} {VP}
      WinSound,
     {$EndIf} {Win}
     {$IfNDef SpeedPascal}  { Some other compilers have problems with indirect references }
      ImgCore8,
     {$EndIf} {SP}
     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace,
      StrngUtl,
     {$Else}
     {$IfDef ThreadTrace}
      Trace,
      StrngUtl,
     {$EndIf} {ThreadTrace}
     {$EndIf} {Trace}
      MemLock,
      MiscBase,
      PPTCrt,
      ScrnBufC,
      ScrnBse8,
      Threads;

    Const
     { Defines how the video mode restore thread will work,  if this is set
       to 0, then the thread is notified both when the session goes into the
       background and comes into the foreground.  If it is set to 1, then the
       thread is notified only when the session comes into the foreground. }
      Restore_Method = 0;

     { Defines the size of the stack for the threads. }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 65000;
     {$EndIf}

     { Defines the maximum amount of tries for certain operating system functions }
      Maximum_Tries = 1000;

     {$IfDef OS2}
     { Defines the initial color that the DIVE system paints on the screen }
     {$IfDef VirtualPascal}
      WM_User = $2000;
      DIVE_Initial_Color = 0;
     {$Else}
      DIVE_Initial_Color = CLR_Black;
     {$EndIf} {VP}
     {$EndIf} {OS/2}

     {$IfDef WindowsAll}
      DIVE_Initial_Color = 0;
      ApplicationType = 1;
     {$EndIf}

     { Defines DIVE constants }
      ID_MainWND = 256;
      WS_DesktopDIVE = 0;
      WS_MaxDesktopDIVE = 1;
      WS_FullScreenDIVE = 2;
      WM_GetVideoModeTable = $04A2;
      WM_SetVideoMode = $04A0;
      WM_NotifyVideoModeChange = $04A1;

     { Extra error codes }
      Invalid_Result = 9000;
      Not_Ready = 9001;
      Signaled_To_Exit = 9002;

   {$IfDef FreePascal}
   {$R-}  { Disable range checking for Free Pascal compiler }
    Type
      HPal = LongInt;
     {$IfDef Intel32}
      HDC = LongInt;
     {$Else}
     {$IfDef AMD64}
      HDC = Int64;
     {$Else}
      HDC = Integer;
     {$EndIf} {AMD64}
     {$EndIf} {Int32}
      OverRide_WinFunction = Function( A, B: LongWord; C, D: Pointer ): Pointer; Cdecl;
   {$EndIf} {FP}

    Var
     { Holds the old exit procedure as a new one is put in the chain }
      Old_Exit_Procedure: Pointer;

     { Holds the dimensions of the DIVE window }
      Window_Width,
      Window_Height,

     { Holds the handle of the DIVE window }
      Window_Base_Handle,
      Client_Window_Handle: LongInt;

     { Holds the handle for the restore threads }
      Video_Buffer_Thread_ID,
      Pop_Up_Buffer_Thread_ID: Thread_Handle_Type;

     { Holds the initial video mode - for error reporting }
      Last_Mode: Video_Mode_Info_Type;

     {$IfDef OS2}
     { Device context handle }
      DIVE_Handle_Device_Context: HDC;

     { Presentation Space handle }
      DIVE_Handle_Presentation_Space: HPS;

     { Holds the old palette handle as given by the system }
      Old_Palette_Handle,

     { Holds my new palette handle }
      DIVE_Palette_Handle: HPal;
     {$EndIf} {OS/2}

     {$IfDef WindowsAll}
      Bitmap_Handle: HBitmap;
      Bitmap_Information: Bitmap_Information_Type;
     {$EndIf}

     {$IfDef Linux}
     { Points to the image buffer }
      My_Image: PXImage;

     { Holds the image buffer size }
      My_Image_Buffer_Size: LongInt;
      WM_Delete_Window: TAtom;

     { This is used to control access when window resizing }
      Unit_Semaphore: Semaphore_Type;
     {$EndIf}

     { Holds the DIVE semaphore }
      DIVE_Semaphore: Semaphore_Object_Type;

     { This signals that the program is ending }
      Program_Ending: Event_Semaphore_Type;

     {$IfDef Trace}
     { Defined for tracing if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

   { These external functions don't appear to be defined so we'll define them }
   {$IfDef OS2}
   {$IfDef SpeedPascal}
    Imports
      Function WinQueryVisibleRegion( _hwnd: HWND; _hrgn: HRGN ): ULong;
        APIEntry; 'PMWin' Index 1000;

      Function WinSetVisibleRegionNotify( _hwnd: HWND; fEnable: Bool ): Bool;
        APIEntry; 'PMWin' Index 1001;
    End;
   {$EndIf} {SP}
   {$IfDef FreePascal}
    Function WinQueryVisibleRegion( _hwnd: HWND; _hrgn: HRGN ): ULong;
      CDecl; external 'PMWin' index 1000;

    Function WinSetVisibleRegionNotify( _hwnd: HWND; fEnable: Bool ): Bool;
      CDecl; external 'PMWin' index 1001;

    Function GPICreatePalette( ahab: HAB; flOptions, lFormat, lCount: LongInt; Var alTable: LongWord ): HPal;
      CDecl; external 'PMGpi' index 594;

    Function GPISelectPalette( ahps: HPS; ahpal: HPal ): HPal;
      CDecl; external 'PMGpi' index 578;

    Function GPIDeletePalette( ahpal: HPal ): Bool;
      CDecl; external 'PMGpi' index 577;

    Function GPIAnimatePalette( ahpal: HPal; ulFormat, ulStart, ulCount: LongInt; Var aulTable: LongInt ): Long;
      CDecl; external 'PMGpi' index 595;

    Function GPICreateRegion( ahps: HPS; lCount: Long; Var arclRectangles: RectL ): HRGN;
      CDecl; external 'PMGpi' index 370;

    Function GPIDestroyRegion( ahps: HPS; ahrgn: HRGN ): Bool;
      CDecl; external 'PMGpi' index 611;

    Function GPICreatePS( ahab: HAB; ahdc: HDC; Var psizlSize: SizeL; flOptions: ULong ): HPS;
      CDecl; external 'PMGpi' index 369;

    Function GPIDestroyPS( ahps: HPS ): Bool;
      CDecl; external 'PMGpi' index 379;

    Function GPIQueryRegionRects( ahps: HPS; ahrgn: HRGN; Var prclBound: RectL; Var prgnrcControl: RGNRect;
                                  Var arclRects: RectL ): Bool;
      CDecl; external 'PMGpi' index 587;
   {$EndIf} {FP}
   {$EndIf} {OS/2}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  DIVE update screen.

    This procedure attempts to update
    the DIVE screen buffer when the
    system is using one that's allocated
    instead of it's own.  In 8-bit color
    mode, the DIVE system must use it's
    own internal buffer or certain video
    cards will not work.  (Accelerated?)

***************************************)

    Procedure DIVE_Update_Screen;
      Const
        Title = 'DIVE_Update_Screen';
      Var
       {$IfDef Linux}
        My_Result: LongInt;
       {$EndIf}
       {$IfDef OS2}
        My_Buffer,
        New_Image_Buffer: Pointer;
        Limit,
        My_Width,
        My_Height,
        My_Result: LongInt;
       {$EndIf}
        Indexer: LongInt;
       {$IfDef WindowsAll}
        Tries: LongInt;
        Context,
        ScreenDC: HDC;
        Old_Bitmap_Handle: HBitmap;
        My_Result: HResult;
       {$IfDef SpeedPascal}
        My_Rectangle: Rect;
       {$Else}
        My_Rectangle: TRect;
       {$EndIf} {SP}
        Abort: Boolean;
       {$EndIf} {Win}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef Linux}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + '--- DIVE_Pixel_Depth is:', DIVE_Pixel_Depth );
        TWriteLnInt( Trace_File, Title + '--- DIVE_Width is:', DIVE_Width );
        TWriteLnInt( Trace_File, Title + '--- DIVE_Height is:', DIVE_Height );
        TWriteLnInt( Trace_File, Title + '--- Window_Width is:', Window_Width );
        TWriteLnInt( Trace_File, Title + '--- Window_Height is:', Window_Height );
       {$EndIf}
       { Lock the unit to prevent crashing when resizing window }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Lock the screen }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Reserve_Fast error', My_Result );
             {$EndIf}
              My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
              Exit;
            End;
        Try
         { The buffer is locked, so update it }
          If ( DIVE_Buffer <> Nil ) and ( Screen_Buffer <> Nil )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- Starting buffer update' );
               {$EndIf}
                Self_Stretch_Blitz8( DIVE_Buffer, DIVE_Width, DIVE_Height, Screen_Buffer,
                                     Window_Width, Window_Height, @DIVEPalette );
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- Finished buffer update' );
               {$EndIf}
              End;
          My_Result := XPutImage( The_X_Display, DIVE_Window_Handle, XDefaultGC( The_X_Display, The_X_Screen ),
                                  My_Image, 0, 0, 0, 0, Window_Width, Window_Height );
         { The result makes no sense, so ignore }
         { Flush the system to get most immediate results }
          XFlush( The_X_Display );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + 'Exception occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( Title + ': Exception occured!', Exception_Occured );
         {$EndIf}
          WriteLn( 'Warning! Exception occured in ' + Title );
        End;
       { Unlock the screen }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Unlock the unit }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Lnx}

       {$IfDef OS2}
        If ( DIVE_Real_Buffer <> Nil ) or ( DIVE_Pixel_Depth = 8 )
          then
            Begin
              My_Width := 0;
              My_Height := 0;
             { Open screen access }
              My_Result := DIVEBeginImageBufferAccess( DIVE_Instance, DIVE_Buffer_Number,
                                                       New_Image_Buffer, @My_Width, @My_Height );
              If My_Result = 0
                then
                  Begin
                    If DIVE_Height <= My_Height
                      then
                        Limit := DIVE_Height
                      else
                        Limit := My_Height;
                   { Move data to the screen }
                   {$IfNDef Optimize}
                    My_Buffer := DIVE_Buffer;
                    For Indexer := 1 to Limit do
                      Begin
                        Move( My_Buffer^, New_Image_Buffer^, My_Width );
                        Inc( New_Image_Buffer, My_Width );
                        Inc( My_Buffer, DIVE_Width );
                      End;
                   {$Else}
                   {$IfDef SpeedPascal}
                    Asm
                     { For Indexer := 1 to Limit do }
                      Mov ECx, My_Width
                      ClD
                      JECxZ !Quit
                      Mov EBx, DIVE_Buffer
                      Dec dword ptr Limit
                     { If My_Width = DIVE_Width then use fastest method }
                      Cmp ECx, DIVE_Width
                      Mov EDx, New_Image_Buffer
                      JNE !Big_Repeat
                      Mov EAx, Limit
                      IMul ECx
                      Mov Limit, 1
                      Mov EDx, New_Image_Buffer
                      Mov ECx, EAx
                     { otherwise }
                      !Big_Repeat:
                     { Move( My_Buffer^, New_Image_Buffer^, My_Width ) }
                      Mov ESi, EBx
                      ShR ECx, 1
                      Mov EDi, EDx
                      JNC !Words
                      MovSB
                      !Words:
                      JECxZ !Done
                      ShR ECx, 1
                      JNC !DoubleWords
                      MovSW
                      !DoubleWords:
                      JECxZ !Done
                      Rep
                        MovSD
                      !Done:
                     { Inc( New_Image_Buffer, My_Width ) }
                      Mov ECx, My_Width
                     { Inc( My_Buffer, DIVE_Width ) }
                      Add EBx, Dive_Width
                      Add EDx, ECx
                      Dec dword ptr Limit
                      JNZ !Big_Repeat
                      !Quit:
                    End;
                   {$Else}
                    Asm
                      PushAD
                     { For Indexer := 1 to Limit do }
                      Mov ECx, My_Width
                      Mov EBx, DIVE_Buffer
                      JECxZ @Quit
                      Dec Limit
                      ClD
                     { If My_Width = DIVE_Width then use fastest method }
                      Cmp ECx, DIVE_Width
                      Mov EDx, New_Image_Buffer
                      JNE @Big_Repeat
                      Mov EAx, Limit
                      IMul ECx
                      Mov Limit, 1
                      Mov EDx, New_Image_Buffer
                      Mov ECx, EAx
                     { otherwise }
                      @Big_Repeat:
                     { Move( My_Buffer^, New_Image_Buffer^, My_Width ) }
                      Mov ESi, EBx
                      ShR ECx, 1
                      Mov EDi, EDx
                      JNC @Words
                      MovSB
                      @Words:
                      JECxZ @Done
                      ShR ECx, 1
                      JNC @DoubleWords
                      MovSW
                      @DoubleWords:
                      JECxZ @Done
                      Rep
                        MovSD
                      @Done:
                     { Inc( New_Image_Buffer, My_Width ) }
                      Mov ECx, My_Width
                     { Inc( My_Buffer, DIVE_Width ) }
                      Add EBx, Dive_Width
                      Add EDx, ECx
                      Dec Limit
                      JNZ @Big_Repeat
                      @Quit:
                      PopAD
                    End;
                   {$EndIf} {SP}
                   {$EndIf} {Optimize}
                   { Close screen access }
                    My_Result := DIVEEndImageBufferAccess( DIVE_Instance, DIVE_Buffer_Number );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DIVEEndImageBufferAccess error', My_Result );
                         {$EndIf}
                          DosBeep( 2000, 500 );
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DIVEBeginImageBufferAccess error', My_Result );
                   {$EndIf}
                    DosBeep( 2000, 500 );
                  End;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        If Use_DirectDraw
          then
            Begin
              If Window_Active and ( DirectDraw_BackBuffer <> Nil )
                then
                  Begin
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': DirectDraw section starting' );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                    Abort := False;
                    Tries := Maximum_Tries;
                    Repeat
                      My_Result := DirectDraw_BackBuffer^^.GetDC( DirectDraw_BackBuffer, ScreenDC );
                      Case My_Result of
                        DD_Okay:
                          Begin
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLn( Trace_File, Title + ': DirectDraw_BackBuffer^^.GetDC okay' );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            Context := CreateCompatibleDC( ScreenDC );
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLnInt( Trace_File, Title + ': CreateCompatibleDC result is', Context );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            Old_Bitmap_Handle := SelectObject( Context, Bitmap_Handle );
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLnInt( Trace_File, Title + ': SelectObject result is', Old_Bitmap_Handle );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            If Hardware_Stretch_Blits
                              then
                                Begin
                                  If not BitBlt( ScreenDC, 0, 0, DIVE_Width, DIVE_Height, Context, 0, 0, SRCCopy )
                                    then
                                      Begin
                                        My_Result := GetLastError;
                                       {$IfDef Trace}
                                       {$IfDef Trace2}
                                        TWriteLnInt( Trace_File, Title + ': BitBlt error', My_Result );
                                       {$EndIf} {Trace2}
                                       {$EndIf} {Trace}
                                      End;
                                End
                              else
                                If not StretchBlt( ScreenDc, 0, 0, DirectDraw_BackBuffer_Width, DirectDraw_BackBuffer_Height,
                                                   Context, 0, 0, Dive_Width, Dive_Height, SRCCopy )
                                  then
                                    Begin
                                      My_Result := GetLastError;
                                     {$IfDef Trace}
                                     {$IfDef Trace2}
                                      TWriteLnInt( Trace_File, Title + ': StretchBlt error', My_Result );
                                     {$EndIf} {Trace2}
                                     {$EndIf} {Trace}
                                    End;
                            Old_Bitmap_Handle := SelectObject( Context, Old_Bitmap_Handle );
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLnInt( Trace_File, Title + ': SelectObject result is', Old_Bitmap_Handle );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            If not DeleteDC( Context )
                              then
                                Begin
                                  My_Result := GetLastError;
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': DeleteDC( Context ) error', My_Result );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DeleteDC( Context ) error', My_Result );
                                 {$EndIf}
                                  RunError( My_Result );
                                End;
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLn( Trace_File, Title + ': DeleteDC Successful' );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            My_Result := DirectDraw_BackBuffer^^.ReleaseDC( DirectDraw_BackBuffer, ScreenDC );
                            If My_Result <> DD_Okay
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': DirectDraw_BackBuffer^^.ReleaseDS error', My_Result );
                                  TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Severe_Error_Dialog( 'ScrnBuf8.' + Title +
                                                       ': DirectDraw_BackBuffer^^.ReleaseDC error', My_Result );
                                 {$EndIf}
                                  RunError( My_Result );
                                End;
                          End;
                        DDErr_SurfaceLost:
                          Begin
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLn( Trace_File, Title + ': DirectDraw_BackBuffer^^.GetDC surface was lost, restoring' );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            My_Result := DirectDraw_BackBuffer^^._Restore( DirectDraw_BackBuffer );
                            If My_Result <> DD_Okay
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': DirectDraw_BackBuffer^^._Restore error', My_Result );
                                  TWriteLn( Trace_File, Title + ': DirectDraw error ' +
                                            DDErrorString( My_Result ) );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DirectDraw_BackBuffer^^_Restore error ' +
                                                       DDErrorString( My_Result ), My_Result );
                                 {$EndIf}
                                  RunError( My_Result );
                                End;
                           { Set up to go around this loop again }
                            My_Result := DDErr_SurfaceLost;
                          End;
                        DDErr_CantCreateDC:
                          Begin
                           { A fullscreen program must have control we must abort }
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': DirectDraw_BackBuffer^^.GetDC ', My_Result );
                            TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                           {$EndIf}
                            Abort := True;
                          End;
                        DDErr_SurfaceBusy:
                          Begin
                           {$IfDef Trace}
                           {$IfDef Trace2}
                            TWriteLn( Trace_File, Title + ': DirectDraw_BackBuffer^^.GetDC is waiting for surface' );
                           {$EndIf} {Trace2}
                           {$EndIf} {Trace}
                            Tries := Maximum_Tries;
                          End;
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': DirectDraw_BackBuffer^^.GetDS error', My_Result );
                            TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DirectDraw_BackBuffer^^.GetDC error: ' +
                                                 DDErrorString( My_Result ), My_Result );
                           {$EndIf}
                            RunError( My_Result );
                          End;
                      End; {case}
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = DD_Okay ) or Abort;
                    If Tries < 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': First Tries limit reached error ', 201 );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': First Tries error', Out_Of_Range );
                         {$EndIf}
                          RunError( Out_Of_Range );
                        End;
                    If not Abort
                      then
                        Begin
                          Tries := Maximum_Tries;
                          Repeat
                           { Notes:
                              -FastBlt can not be used on Clipped surfaces.
                              - Blt works on clipped surfaces and can also
                                resize the image.  However using this
                                function on non-accelerated hardware to
                                stretch a surface will work much slower
                                (8x) than using the Windows StretchBLT
                              - I use asynchronous blits here to take
                                advantage of any hardware acceleration
                                possible }
                            If Hardware_Stretch_Blits
                              then
                                Begin
                                  My_Rectangle.Top := 0;
                                  My_Rectangle.Bottom := DIVE_Height;
                                  My_Rectangle.Left := 0;
                                  My_Rectangle.Right := DIVE_Width;
                                  My_Result := DirectDraw_MainBuffer^^.Blt( DirectDraw_MainBuffer, Nil,
                                                                            DirectDraw_BackBuffer,
                                                                            @My_Rectangle, DDBlt_Async, Nil );
                                End
                              else
                                My_Result := DirectDraw_MainBuffer^^.Blt( DirectDraw_MainBuffer, Nil,
                                                                          DirectDraw_BackBuffer, Nil, DDBlt_Async, Nil );
                            Case My_Result of
                              DD_Okay:
                                Begin
                                 {$IfDef Trace}
                                 {$IfDef Trace2}
                                  TWriteLn( Trace_File, Title + ': DirectDraw_MainBuffer^^.Blt has access to surface' );
                                 {$EndIf} {Trace2}
                                 {$EndIf} {Trace}
                                End;
                              DDErr_SurfaceBusy:
                                Begin
                                 {$IfDef Trace}
                                 {$IfDef Trace2}
                                  TWriteLn( Trace_File, Title + ': DirectDraw_MainBuffer^^.Blt is waiting for surface' );
                                 {$EndIf} {Trace2}
                                 {$EndIf} {Trace}
                                  Delay( 1000 );
                                  Tries := Maximum_Tries;
                                End;
                              DDErr_SurfaceLost:
                                Begin
                                 {$IfDef Trace}
                                 {$IfDef Trace2}
                                  TWriteLn( Trace_File, Title + ': DirectDraw_MainBuffer^^.Blt surface was lost, restoring' );
                                 {$EndIf} {Trace2}
                                 {$EndIf} {Trace}
                                  Delay( 1000 );
                                  My_Result := DirectDraw_MainBuffer^^._Restore( DirectDraw_MainBuffer );
                                  If My_Result <> DD_Okay
                                    then
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLnInt( Trace_File, Title +
                                                     ': DirectDraw_MainBuffer^^._Restore result ', My_Result );
                                        TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Severe_Error_Dialog( 'ScrnBuf8.' + Title +
                                                             ': DirectDraw_MainBuffer^^_Restore error ' +
                                                             DDErrorString( My_Result ), My_Result );
                                       {$EndIf}
                                        RunError( My_Result );
                                      End;
                                 { Set up to go around this loop again }
                                  Tries := Maximum_Tries;
                                End;
                              else
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': DirectDraw_MainBuffer^^.Blt result ', My_Result );
                                  TWriteLn( Trace_File, Title + ': DirectDraw error ' + DDErrorString( My_Result ) );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DirectDraw_MainBuffer^^Blit error ' +
                                                       DDErrorString( My_Result ), My_Result );
                                 {$EndIf}
                                  RunError( My_Result );
                                End;
                            End; {case}
                            Dec( Tries );
                          Until ( Tries < 0 ) or ( My_Result = DD_Okay );
                          If Tries < 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Second Tries limit reached', 201 );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'ScrnBufT' + Title + ': Second Tries limit reached', 201 );
                               {$EndIf}
                              End;
                        End;
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': DirectDraw section finished' );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Window currently inactive' );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLn( Trace_File, Title + ': GUI section starting' );
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
              ScreenDC := GetDC( DIVE_Window_Handle );
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ': GetDC result is', ScreenDC );
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
              If GetClientRect( DIVE_Window_Handle, My_Rectangle )
                then
                  Begin
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': GetClientRect successful' );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                    Context := CreateCompatibleDC( ScreenDC );
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLnInt( Trace_File, Title + ': CreateCompatibleDC result is', Context );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                    Old_Bitmap_Handle := SelectObject( Context, Bitmap_Handle );
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLnInt( Trace_File, Title + ': SelectObject result is', Old_Bitmap_Handle );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                    If not StretchBlt( ScreenDc, 0, 0, My_Rectangle.Right, My_Rectangle.Bottom,
                                       Context, 0, 0, Dive_Width, Dive_Height, SRCCopy )
                      then
                        Begin
                          My_Result := GetLastError;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': StretchBlt error', My_Result );
                         {$EndIf}
                        End;
                    Old_Bitmap_Handle := SelectObject( Context, Old_Bitmap_Handle );
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLnInt( Trace_File, Title + ': SelectObject result is', Old_Bitmap_Handle );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                    If not DeleteDC( Context )
                      then
                        Begin
                          My_Result := GetLastError;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DeleteDC( Context ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DeleteDC( Context ) error', My_Result );
                         {$EndIf}
                          RunError( My_Result );
                        End;
                   {$IfDef Trace}
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': DeleteDC Successful' );
                   {$EndIf} {Trace2}
                   {$EndIf} {Trace}
                  End;
              My_Result := ReleaseDC( DIVE_Window_Handle, ScreenDC );
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ': ReleaseDC result is', My_Result );
              TWriteLn( Trace_File, Title + ': GUI section finished' );
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
           End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Update screen.

    As previously defined.

***************************************)

    Function Update_Screen( Transmit_Direct: Boolean ): Integer_Type;
      Const
        Title = 'Update_Screen';
      Var
       {$IfDef OS2}
        Tries: LongInt;
       {$IfDef FreePascal}
        Status: Word;
       {$Else}
        Status: Byte;
       {$EndIf} {FP}
       {$EndIf} {OS/2}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Update_Screen := 0;
        My_Result := Check_Signal_Semaphore( Buffer_Suspend );
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting from Check_Signal_Semaphore( Buffer_Suspend )' );
             {$EndIf}
              Exit;
            End;

       {$IfDef Linux}
        If Use_DIVE
          then
            Begin
             { Make sure that the system is ready }
              My_Result := Check_Signal_Semaphore( DIVE_Running );
              If My_Result = 0
                then
                  Begin
                   { Update the screen }
                    DIVE_Update_Screen;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Check_Signal_Semaphore( DIVE_Running ) is', My_Result );
                   {$EndIf}
                  End;
              Update_Screen := My_Result;
            end
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Use_Dive is false' );
             {$EndIf}
              Update_Screen := Not_Ready;
            End;
       {$EndIf} {Lnx}

       {$IfDef OS2}
        If Screen_Buffer <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': fullscreen section starting' );
             {$EndIf}
              If ( Real_Screen[ 0 ] = Nil ) and ForeGround
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': attempting to get the buffer location' );
                   {$EndIf}
                    Tries := Maximum_Tries;
                    Repeat
                     {$IfDef FreePascal}
                      My_Result := VioGetPhysBuf( TVioPhysBuf( Last_Buffer_Try.Core ), 0 );
                     {$Else}
                      My_Result := VioGetPhysBuf( Last_Buffer_Try.Core, 0 );
                     {$EndIf}
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                    If My_Result = 0
                      then
                        Do_Selector_Conversions( Last_Buffer_Try )
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VioGetPhysBuf error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Buffer valid, no need to get again' );
                   {$EndIf}
                  End;
              If Real_Screen[ 0 ] <> Nil
                then
                  Begin
                    Status := 0;
                   { Lock the screen }
                    My_Result := VioScrLock( 0, Status, 0 );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VioScrLock result is', My_Result );
                    TWriteLnInt( Trace_File, Title + ': Status = ', Status );
                   {$EndIf}
                    If ( My_Result = 0 ) and ( Status = 0 )
                      then
                        Begin
                         { Lock the screen buffer }
                          My_Result := Screen^.Reserve_Fast;
                          If My_Result = 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Screen_Window_Size is', Screen_Window_Size );
                               {$EndIf}
                               { Copy data to the screen }
                                Do_Screen( Screen_Buffer^, Screen_Buffer_Size, Screen_Window_Size );
                               { Release the screen buffer }
                                My_Result := Screen^.Release_Fast;
                                If My_Result <> 0
                                  then
                                    Begin
                                     {$IfDef Trace}
                                      TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                                     {$EndIf}
                                     {$IfDef ErrorDialog}
                                      Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Release_Fast error', My_Result );
                                     {$EndIf}
                                    End;
                              End
                            else
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Reserve_Fast error', My_Result );
                               {$EndIf}
                              End;
                         { Release the screen }
                          My_Result := VioScrUnlock( 0 );
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VioScrUnlock result is', My_Result );
                         {$EndIf}
                        End;
                    Update_Screen := My_Result;
                  End
                else
                  Update_Screen := Invalid_Pointer;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': fullscreen section finished' );
             {$EndIf}
            End
          else
            If Use_DIVE
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Dive section starting' );
                 {$EndIf}
                  My_Result := Check_Signal_Semaphore( DIVE_Running );
                  If My_Result = 0
                    then
                      Begin
                        If Transmit_Direct
                          then
                            Begin
                             { Lock the screen }
                              My_Result := Screen^.Reserve_Fast;
                              If My_Result = 0
                                then
                                  Begin
                                    DIVE_Update_Screen;
                                   { Update the screen }
                                    My_Result := DIVEBlitImage( DIVE_Instance, DIVE_Buffer_Number, DIVE_Buffer_Screen );
                                    If My_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ': DIVEBlitImage error', My_Result );
                                         {$EndIf}
                                          DosBeep( 500, 1000 );
                                        End;
                                   { Release access to the screen }
                                    My_Result := Screen^.Release_Fast;
                                    If My_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                                         {$EndIf}
                                         {$IfDef ErrorDialog}
                                          Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Result );
                                         {$EndIf}
                                        End;
                                  End
                                else
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                                   {$EndIf}
                                   {$IfDef ErrorDialog}
                                    Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Reserve_Fast error', My_Result )
                                   {$EndIf}
                                  End;
                            End
                          else
                            If not WinInvalidateRect( Client_Window_Handle, Nil, False )
                              then
                                Begin
                                  My_Result := WinGetLastError( HWND_Desktop );
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': WinInvalidateRect error', My_Result );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Error_Dialog( 'ScrnBuf8.' + Title + ': WinInvalidateRect error', My_Result );
                                 {$EndIf}
                                End;
                      End;
                 { Set the return code }
                  Update_Screen := My_Result;
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Dive section finished' );
                 {$EndIf}
                End
              else
                Update_Screen := Not_Ready;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        If not Use_DIVE
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Use_Dive is false' );
             {$EndIf}
              Update_Screen := Not_Ready;
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( DIVE_Running );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Check_Signal_Semaphore( DIVE_Running ) is', My_Result );
             {$EndIf}
              Update_Screen := My_Result;
              Exit;
            End;
       { See if any other thread's using the screen }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Screen^.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Reserve_Fast error', My_Result );
             {$EndIf}
              Update_Screen := My_Result;
              Exit;
            End;
       { The buffer is unused, so update it }
        If ( DIVE_Buffer <> Nil ) and ( Screen_Buffer <> Nil )
          then
            Try
              Move( DIVE_Buffer^, Screen_Buffer^, DIVE_Width * DIVE_Height );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception occured!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Exception occured!', Exception_Occured );
             {$EndIf}
              Raise;
            End;
       { Release access to the screen }
        My_Result := Screen^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Screen^.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Tell the system that it's time to update the window }
        InvalidateRect( DIVE_Window_Handle, Nil, False );
        UpdateWindow( DIVE_Window_Handle );
       { Set the return code }
        Update_Screen := My_Result;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Linux}
{----------------------------------------------------------------------------}

(***************************************

  Function:  My Event Handler.

    This function handles the events
    from the X-window.  To maximize the
    program response, the messages are
    arranged in order of likelyhood of
    frequency.

***************************************)

    Function My_Event_Handler( Const New_Event: TXEvent ): LongInt;
      Const
        New_String: PChar = 'Please wait' + #0;
      Var
        My_Result: LongInt;

     (* This sub-procedure does the screen redraw *)
      Procedure Screen_Redraw;
        Const
          Title = 'My_Event_Handler.Screen_Redraw';
        Var
          My_String_Length: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := Check_Signal_Semaphore( DIVE_Running );
           If My_Result <> 0
             then
               Begin
                { We'll draw text on the window for now }
                 My_String_Length := StrLen( New_String );
                 My_Result := XClearWindow( The_X_Display, DIVE_Window_Handle );
                 My_Result := XDrawString( The_X_Display, DIVE_Window_Handle, DefaultGC( The_X_Display, The_X_Screen ),
                                           30, 50, New_String, My_String_Length );
               End
             else
               DIVE_Update_Screen;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the mouse movements *)
      Procedure Mouse_Movement;
        Const
          Title = 'My_Event_Handler.Mouse_Movement';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
          TWriteLnInt( Trace_File, Title + '--- True Mouse coordinates: X = ', New_Event.XMotion.X );
          TWriteLnInt( Trace_File, Title + '--- True Mouse coordinates: Y = ', New_Event.XMotion.Y );
         {$EndIf}
         { Calculate the relative coordinates for the mouse }
          DIVE_Pointer_X := ( New_Event.XMotion.X * DIVE_Width ) div Window_Width;
          DIVE_Pointer_Y := ( New_Event.XMotion.Y * DIVE_Height ) div Window_Height;
          Mouse_Change := True;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + '--- Remapped Mouse coordinates: X = ', DIVE_Pointer_X );
          TWriteLnInt( Trace_File, Title + '--- Remapped Mouse coordinates: Y = ', DIVE_Pointer_Y );
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the mouse button click *)
      Procedure Mouse_Button_Press;
        Const
          Title = 'My_Event_Handler.Mouse_Button_Press';
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' starting for', New_Event.XButton.Button );
         {$EndIf}
          Case New_Event.XButton.Button of
            1:
              DIVE_Button1 := True;
            2:
              DIVE_Button2 := True;
            3:
              DIVE_Button3 := True;
            4:
              DIVE_VWheel := 1;
            5:
              DIVE_VWheel := -1;
          End; {case}
          Mouse_Change := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the mouse button release *)
      Procedure Mouse_Button_Release;
        Const
          Title = 'My_Event_Handler.Mouse_Button_Release';
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' starting for', New_Event.XButton.Button );
         {$EndIf}
          Case New_Event.XButton.Button of
            1:
              DIVE_Button1 := False;
            2:
              DIVE_Button2 := False;
            3:
              DIVE_Button3 := False;
            4, 5:
              DIVE_VWheel := 0;
          End; {case}
          Mouse_Change := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the key press *)
      Procedure KeyStroke_Press;
        Const
          Title = 'My_Event_Handler.KeyStroke_Press';
        Var
          New_KeySym: TKeySym;
          New_Character: Char;
          Temp: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := XLookupString( @New_Event.XKey, @New_Character, 1, @New_KeySym, Nil );
          Case New_KeySym of
            XK_Space,
            XK_KP_Space:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Space / XK_KP_Space' );
               {$EndIf}
                Add_KeyCode( ' ' );
              End;
            XK_A .. XK_Z,
            XKc_A, XKc_Z:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_A .. XK_Z / XKc_A .. XKc_Z' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Case New_KeySym of
                      XK_A,
                      XKc_A:
                        Add_KeyCodes( #0, #30 );
                      XK_B,
                      XKc_B:
                        Add_KeyCodes( #0, #48 );
                      XK_C,
                      XKc_C:
                        Add_KeyCodes( #0, #46 );
                      XK_D,
                      XKc_D:
                        Add_KeyCodes( #0, #32 );
                      XK_E,
                      XKc_E:
                        Add_KeyCodes( #0, #18 );
                      XK_F,
                      XKc_F:
                        Add_KeyCodes( #0, #33 );
                      XK_G,
                      XKc_G:
                        Add_KeyCodes( #0, #34 );
                      XK_H,
                      XKc_H:
                        Add_KeyCodes( #0, #35 );
                      XK_I,
                      XKc_I:
                        Add_KeyCodes( #0, #23 );
                      XK_J,
                      XKc_J:
                        Add_KeyCodes( #0, #36 );
                      XK_K,
                      XKc_K:
                        Add_KeyCodes( #0, #37 );
                      XK_L,
                      XKc_L:
                        Add_KeyCodes( #0, #38 );
                      XK_M,
                      XKc_M:
                        Add_KeyCodes( #0, #50 );
                      XK_N,
                      XKc_N:
                        AdD_KeyCodes( #0, #49 );
                      Xk_O,
                      XKc_O:
                        Add_KeyCodes( #0, #24 );
                      XK_P,
                      XKc_P:
                        Add_KeyCodes( #0, #25 );
                      XK_Q,
                      XKc_Q:
                        Add_KeyCodes( #0, #16 );
                      XK_R,
                      XKc_R:
                        AdD_KeyCodes( #0, #19 );
                      XK_S,
                      XKc_S:
                        Add_KeyCodes( #0, #31 );
                      XK_T,
                      XKc_T:
                        Add_KeyCodes( #0, #20 );
                      XK_U,
                      XKc_U:
                        Add_KeyCodes( #0, #22 );
                      XK_V,
                      XKc_V:
                        Add_KeyCodes( #0, #47 );
                      XK_W,
                      XKc_W:
                        Add_KeyCodes( #0, #17 );
                      XK_X,
                      XKc_X:
                        Add_KeyCodes( #0, #45 );
                      XK_Y,
                      XKc_Y:
                        Add_KeyCodes( #0, #21 );
                      XK_Z,
                      XKc_Z:
                        Add_KeyCodes( #0, #44 );
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Error!' );
                         {$EndIf}
                        End;
                    End {Case}
                  else
                    Add_KeyCode( New_Character );
              End;
            XK_Tab,
            XK_KP_Tab:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Tab / XK_KP_Tab' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #15 )
                  else
                    Add_KeyCode( #9 );
              End;
            XK_Page_Up, {XK_Prior,}
            XK_KP_Prior:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Page_Up / XK_Prior / XK_KP_Prior' );
               {$EndIF}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #132 )
                  else
                    Add_KeyCodes( #0, #73 );
              End;
            XK_Page_Down, {XK_Next,}
            XK_KP_Next:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Page_Down / XK_Next / XK_KP_Next' );
               {$EndIF}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #118 )
                  else
                    Add_KeyCodes( #0, #81 );
              End;
            XK_Shift_L,
            XK_Shift_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Shift_L / XK_Shift_R' );
               {$EndIf}
                Set_KeyBoard_Shift( True );
              End;
            XK_Control_L,
            XK_Control_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Control_L / XK_Control_R' );
               {$EndIf}
                Set_KeyBoard_Control( True );
              End;
            XK_Alt_L,
            XK_Alt_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Alt_L / XK_Alt_R' );
               {$EndIf}
                Set_KeyBoard_Alternate( True );
              End;
            XK_Left,
            XK_KP_Left:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Left / XK_KP_Left' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #115 )
                  else
                    Add_KeyCodes( #0, 'K' );
              End;
            XK_Up,
            XK_KP_Up:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Up / XK_KP_Up' );
               {$EndIf}
                Add_KeyCodes( #0, 'H' );
              End;
            XK_Right,
            XK_KP_Right:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Right / XK_KP_Right' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #116 )
                  else
                    Add_KeyCodes( #0, 'M' );
              End;
            XK_Down,
            XK_KP_Down:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Down / XK_KP_Down' );
               {$EndIf}
                Add_KeyCodes( #0, 'P' );
              End;
            XK_Home,
            XK_KP_Home:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Home / XK_KP_Home' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #119 )
                  else
                    Add_KeyCodes( #0, #71 );
              End;
            XK_End,
            XK_KP_End:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_End / XK_KP_End' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #117 )
                  else
                    Add_KeyCodes( #0, #79 );
              End;
            XK_Delete,
            XK_KP_Delete:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Delete / XK_KP_Delete' );
               {$EndIf}
                Add_KeyCodes( #0, #83 );
              End;
            XK_1,
            XK_KP_1:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_1 / XK_KP_1' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #120 )
                  else
                    Add_KeyCode( '1' );
              End;
            XK_2,
            XK_KP_2:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_2 / XK_KP_2' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #121 )
                  else
                    Add_KeyCode( '2' );
              End;
            XK_3,
            XK_KP_3:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_3 / XK_KP_3' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #122 )
                  else
                    Add_KeyCode( '3' );
              End;
            XK_4,
            XK_KP_4:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_4 / XK_KP_4' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #123 )
                  else
                    Add_KeyCode( '4' );
              End;
            XK_5,
            XK_KP_5:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_5 / XK_KP_5' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #124 )
                  else
                    Add_KeyCode( '5' );
              End;
            XK_6,
            XK_KP_6:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_6 / XK_KP_6' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #125 )
                  else
                    Add_KeyCode( '6' );
              End;
            XK_7,
            XK_KP_7:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_7 / XK_KP_7' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #126 )
                  else
                    Add_KeyCode( '7' );
              End;
            XK_8,
            XK_KP_8:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_8 / XK_KP_8' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #127 )
                  else
                    Add_KeyCode( '8' );
              End;
            XK_9,
            XK_KP_9:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_9 / XK_KP_9' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #128 )
                  else
                    Add_KeyCode( '9' );
              End;
            XK_0,
            XK_KP_0:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_0 / XK_KP_0' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #129 )
                  else
                    Add_KeyCode( '0' );
              End;
            XK_Escape:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Escape' );
               {$EndIf}
                Add_KeyCode( #27 );
              End;
            XK_Return,
            XK_KP_Enter:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Return / XK_KP_Enter' );
               {$EndIf}
                Add_KeyCode( #13 );
              End;
            XK_BackSpace:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_BackSpace' );
               {$EndIf}
                Add_KeyCode( #8 );
              End;
            XK_Caps_Lock:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Caps_Lock' );
               {$EndIf}
                Temp := Get_KeyBoard_CapLock;
                Set_KeyBoard_CapLock( not Temp );
              End;
            XK_Insert,
            XK_KP_Insert:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Insert / XK_KP_Insert' );
               {$EndIf}
                Temp := Get_KeyBoard_Insert;
                Set_KeyBoard_Insert( not Temp );
                Add_KeyCodes( #0, #82 );
              End;
            XK_Num_Lock:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Num_Lock' );
               {$EndIf}
                Temp := Get_KeyBoard_NumLock;
                Set_KeyBoard_NumLock( not Temp );
              End;
            XK_Scroll_Lock:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Scroll_Lock' );
               {$EndIf}
                Temp := Get_KeyBoard_ScroLock;
                Set_KeyBoard_ScroLock( not Temp );
              End;
            XK_F1,
            XK_KP_F1:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F1 / XK_KP_F1' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #84 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #94 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #104 )
                          else
                            Add_KeyCodes( #0, #59 );
              End;
            XK_F2,
            XK_KP_F2:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F2 / XK_KP_F2' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #85 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #95 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #105 )
                          else
                            Add_KeyCodes( #0, #60 );
              End;
            XK_F3,
            XK_KP_F3:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F3 / XK_KP_F3' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #86 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #96 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #106 )
                          else
                            Add_KeyCodes( #0, #61 );
              End;
            XK_F4,
            XK_KP_F4:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F4 / XK_KP_F4' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #87 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #97 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #107 )
                          else
                            Add_KeyCodes( #0, #62 );
              End;
            XK_F5:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F5' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #88 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #98 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #108 )
                          else
                            Add_KeyCodes( #0, #63 );
              End;
            XK_F6:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F6' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #89 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #99 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #109 )
                          else
                            Add_KeyCodes( #0, #64 );
              End;
            XK_F7:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F7' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #90 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #100 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #110 )
                          else
                            Add_KeyCodes( #0, #65 );
              End;
            XK_F8:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F8' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #91 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #101 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #111 )
                          else
                            Add_KeyCodes( #0, #66 );
              End;
            XK_F9:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F9' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #92 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #102 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #112 )
                          else
                            Add_KeyCodes( #0, #67 );
              End;
            XK_F10:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F10' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #93 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #103 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #113)
                          else
                            Add_KeyCodes( #0, #68 );
              End;
            XK_F11:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F11' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #135 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #137 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #139 )
                          else
                            Add_KeyCodes( #0, #133 );
              End;
            XK_F12:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_F12' );
               {$EndIf}
                If Get_KeyBoard_Shift
                  then
                    Add_KeyCodes( #0, #136 )
                  else
                    If Get_KeyBoard_Control
                      then
                        Add_KeyCodes( #0, #138 )
                      else
                        If Get_KeyBoard_Alternate
                          then
                            Add_KeyCodes( #0, #140 )
                          else
                            Add_KeyCodes( #0, #134 );

              End;
            XK_Minus,
            XK_KP_Subtract:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Minus / XK_KP_Subtract' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #130 )
                  else
                    Add_KeyCode( '-' );
              End;
            XK_Equal,
            XK_KP_Equal:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Equal / XK_KP_Equal' );
               {$EndIf}
                If Get_KeyBoard_Alternate
                  then
                    Add_KeyCodes( #0, #131 )
                  else
                    Add_KeyCode( '=' );
              End;
            XK_Multiply,
            XK_KP_Multiply:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Multiply / XK_KP_Multiply' );
               {$EndIf}
                Add_KeyCode( #42 );
              End;
            XK_Plus,
            XK_KP_Add:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Plus / XK_KP_Add' );
               {$EndIf}
                Add_KeyCode( #43 );
              End;
            XK_Slash,
            XK_KP_Divide:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Slash / XK_KP_Divide' );
               {$EndIF}
                Add_KeyCode( #47 );
              End;
            XK_Period,
            XK_KP_Decimal:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Period / XK_KP_Decimal' );
               {$EndIF}
                Add_KeyCode( #46 );
              End;
            XK_Print:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Print' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #114 )
                  else
                    Begin
{Unknown}
                    End;
              End;
            XK_LineFeed:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_LineFeed' );
               {$EndIf}
                Add_KeyCode( #10 );
              End;
            XK_Script_Switch: { XK_Mode_Switch }
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Script_Switch/XK_Mode_Switch' );
               {$EndIf}
              End;
            XK_Clear,
            XK_Pause,
            XK_Sys_Req:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Clear / XK_Pause / XK_Sys_Req' );
               {$EndIf}
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, '--- XK_' + New_Character + ' ' );
               {$EndIf}
                Add_KeyCode( New_Character );
              End;
          End; {case}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the key release *)
      Procedure KeyStroke_Release;
        Const
          Title = 'My_Event_Handler.KeyStroke_Release';
        Var
          New_KeySym: TKeySym;
          New_Character: Char;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := XLookupString( @New_Event.XKey, @New_Character, 1, @New_KeySym, Nil );
          Case New_KeySym of
            XK_Shift_L,
            XK_Shift_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Shift_L / XK_Shift_R' );
               {$EndIf}
                Set_KeyBoard_Shift( False );
              End;
            XK_Control_L,
            XK_Control_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Control_L / XK_Control_R' );
               {$EndIf}
                Set_KeyBoard_Control( False );
              End;
            XK_Alt_L,
            XK_Alt_R:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- XK_Alt_L / XK_Alt_R' );
               {$EndIf}
                Set_KeyBoard_Alternate( False );
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + '--- XK_', New_KeySym );
               {$EndIf}
              End;
          End; {case}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the configure notify event *)
      Procedure Configure_Notify;
        Const
          Title = 'My_Event_Handler.Configure_Notify';
        Var
          Pixel_Bits,
          Pixel_Bytes: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { See if we're changing the dimensions }
          If ( Window_Width <> New_Event.XConfigure.Width ) or ( Window_Height <> New_Event.XConfigure.Height )
            then
              Begin
               { Yes, then we're going to be doing some work }
               { Lock the unit to prevent crashing as we resize }
                My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Request_Mutex_Semaphore error', My_Result );
                     {$EndIf}
                    End;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + '--- Old Window_Width is', Window_Width );
                TWriteLnInt( Trace_File, Title + '--- Old Window_Height is', Window_Height );
               {$EndIf}
                Window_Width := New_Event.XConfigure.Width;
                Window_Height := New_Event.XConfigure.Height;
               { Now we're going to restructure the screen buffer }
                My_Result := Screen^.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Reserve_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
                If ( Screen_Buffer = Nil ) or ( My_Image_Buffer_Size <= 0 )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Screen_Buffer or size is invalid' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen_Buffer/Size is invalid', Invalid_Pointer );
                     {$EndIf}
                      RunError( Invalid_Pointer );
                    End;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- Starting My_Image restructuring' );
               {$EndIf}
               { This locks the X system so other threads don't crash the system }
                XLockDisplay( The_X_Display );
               { Dispose of the image memory OURSELVES! }
                FreeMem_Lock( Screen_Buffer, My_Image_Buffer_Size );
                Screen_Buffer := Nil;
                My_Image_Buffer_Size := 0;
               { Let the X server dispose of the image structure }
                My_Image^.Data := Nil;
                My_Result := XDestroyImage( My_Image );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': XDestroyImage error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XDestroyImage error', 1 );
                     {$EndIf}
                    End;
                My_Image := Nil;
               { Set up the new Image }
                Pixel_Bits := 32;
                Pixel_Bytes := Pixel_Bits div 8;
                My_Image_Buffer_Size := Window_Width * Window_Height * Pixel_Bytes;
               { Allocate memory for the image }
                GetMem_Lock( Screen_Buffer, My_Image_Buffer_Size );
                If Screen_Buffer = Nil
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Screen_Buffer allocation error!' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GetMem( Screen_Buffer ) error', Out_Of_Memory );
                     {$EndIf}
                      RunError( Out_Of_Memory );
                    End;
                FillChar( Screen_Buffer^, My_Image_Buffer_Size, #0 );
               { Create the new image }
                My_Image := XCreateImage( The_X_Display, XDefaultVisual( The_X_Display, The_X_Screen ),
                                          XDefaultDepth( The_X_Display, The_X_Screen ), ZPixmap, 0,
                                          Screen_Buffer, Window_Width, Window_Height, Pixel_Bits, 0 );
                If My_Image = Nil
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': XCreateImage error!' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XCreateImage error', Invalid_Pointer );
                     {$EndIF}
                    End;
               { Unlock the X window system }
                XUnlockDisplay( The_X_Display );
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + '--- Finished My_Image restructuring' );
               {$EndIF}
               { Unlock the screen }
                My_Result := Screen^.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Release_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
               { Unlock the unit }
                My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Release_Mutex_Semaphore error', My_Result );
                     {$EndIf}
                    End;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + '--- New Window_Width is', Window_Width );
                TWriteLnInt( Trace_File, Title + '--- New Window_Height is', Window_Height );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'My_Event_Handler';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Resetting this semaphore signals the the thread is still operational }
        My_Result := Reset_Signal_Semaphore( DIVE_Thread_Status );
       { We don't need to worry about the results }
       { Process the event }
        Case New_Event._Type of
          Expose:
            Screen_Redraw;
          MotionNotify:
            Mouse_Movement;
          ButtonPress:
            Mouse_Button_Press;
          ButtonRelease:
            Mouse_Button_Release;
          KeyPress:
            KeyStroke_Press;
          KeyRelease:
            KeyStroke_Release;
          ColormapNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ColormapNotify event occured' );
             {$EndIf}
            End;
          EnterNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': EnterNotify event occured' );
             {$EndIf}
            End;
          LeaveNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': LeaveNotify event occured' );
             {$EndIf}
            End;
          FocusIn:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FocusIn event occured' );
             {$EndIf}
            End;
          FocusOut:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': FocusOut event occured' );
             {$EndIf}
            End;
          NoExpose:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': NoExpose event occured' );
             {$EndIf}
            End;
          PropertyNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': PropertyNotify event occured' );
             {$EndIf}
            End;
          ResizeRequest:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ResizeRequest event occured' );
             {$EndIf}
            End;
          CirculateNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': CirculateNotify event occured' );
             {$EndIf}
            End;
          ConfigureNotify:
            Configure_Notify;
          GravityNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': GravityNotify event occured' );
             {$EndIf}
            End;
          MapNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': MapNotify event starting' );
             {$EndIf}
              My_Result := Post_Signal_Semaphore( DIVE_Running );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Running ) error', My_Result );
                   {$EndIf}
                  End;
            End;
          ReparentNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ReparentNotify event occured' );
             {$EndIf}
            End;
          UnmapNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': UnmapNotify event occured' );
             {$EndIf}
            End;
          CirculateRequest:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': CirculateRequest event occured' );
             {$EndIf}
            End;
          ConfigureRequest:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ConfigureRequest event occured' );
             {$EndIf}
            End;
          MapRequest:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': MapRequest event occured' );
             {$EndIf}
            End;
          ClientMessage:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ClientMessage event starting' );
             {$EndIf}
              If New_Event.XClient.Data.L[ 0 ] = WM_Delete_Window
                then
                  Begin
                   { Signal to close }
                    My_Result := Post_Signal_Semaphore( Time_To_Leave );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title +
                                       ': ClientMessage: Post_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ScrnBuf8.' + Title +
                                        ': ClientMessage: Post_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                         {$EndIf}
                        End;
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ClientMessage event finished' );
             {$EndIf}
            End;
          MappingNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': MappingNotify event occured' );
             {$EndIf}
            End;
          VisibilityNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': VisibilityNotify event occured' );
             {$EndIf}
            End;
          SelectionClear:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': SelectionClear event occured' );
             {$EndIf}
            End;
          SelectionNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': SelectionNotify event occured' );
             {$EndIf}
            End;
          SelectionRequest:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': SelectionRequest event occured' );
             {$EndIf}
            End;
          KeyMapNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': KeyMapNotify event starting' );
             {$EndIf}
              XRefreshKeyboardMapping( @New_Event.XMapping );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': KeyMapNotify event finished' );
             {$EndIf}
            End;
          CreateNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': CreateNotify event occured' );
             {$EndIf}
            End;
          DestroyNotify:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': DestroyNotify event starting' );
             {$EndIf}
              If New_Event.XDestroyWindow.Window = DIVE_Window_Handle
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- Main window was signaled to close' );
                   {$EndIf}
                   { Signal to close }
                    My_Result := Post_Signal_Semaphore( Time_To_Leave );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title +
                                       ': ClientMessage: Post_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ScrnBuf8.' + Title +
                                        ': ClientMessage: Post_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                         {$EndIf}
                        End;
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': DestroyNotify event finished' );
             {$EndIf}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': other event occured' );
             {$EndIf}
            End;
        End; {case}
       { Set the return code }
        My_Event_Handler := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Lnx}
{----------------------------------------------------------------------------}
{$IfDef OS2}
{----------------------------------------------------------------------------}

(***************************************

  Function:  My window function.

    This function handles the commands
    dispatched to the DIVE window.  To
    maximize the system's response, the
    messages are arranged in order of
    likelyhood of frequency.

***************************************)

    Function My_Window_Function( Window_Handle: HWND; The_Message: ULong; MessagePart1, MessagePart2: MParam ): MResult;
      CDECL; Far;
      Const
        Maximum_Rectangles = 50;
        PageSize: SizeL = ( CX: 0; CY: 0 );
      Var
        My_Result,
        My_Error_Code: LongInt;
       {$IfDef Trace}
        My_String: String;
       {$EndIf}

     (* This sub-procedure handles the window paint event *)
      Procedure Window_Paint;
        Const
          Title = 'My_Window_Function.Window_Paint';
        Var
         { Rectangle coordinates holder }
          Rectangles: packed Array[ 0 .. Pred( Maximum_Rectangles ) ] of RectL;
         { Holds the new presentation space }
          New_Presentation_Space: HPS;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Obtain handle request permission to paint the window }
          New_Presentation_Space := WinBeginPaint( Window_Handle, DIVE_Handle_Presentation_Space,
                                                  {$IfDef VirtualPascal}
                                                   @Rectangles[ 0 ] );
                                                  {$Else}
                                                   Rectangles[ 0 ] );
                                                  {$EndIf}
          If New_Presentation_Space <> 0
            then
              Begin
               { Paint the window }
                My_Error_Code := Check_Signal_Semaphore( DIVE_Running );
                If My_Error_Code = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': DIVE is running, starting DIVE_Update_Screen' );
                     {$EndIf}
                     { Request access to the screen }
                      My_Error_Code := Screen^.Reserve_Fast;
                      If My_Error_Code = 0
                        then
                          Begin
                            DIVE_Update_Screen;
                           { Move data to the screen }
                            My_Error_Code := DIVEBlitImage( DIVE_Instance, DIVE_Buffer_Number, DIVE_Buffer_Screen );
                            If My_Error_Code <> 0
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': DIVEBlitImage error', My_Error_Code );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Error_Dialog( 'ScrnBuf8.' + Title + ': DIVEBlitImage error', My_Error_Code );
                                 {$EndIf}
                                End;
                           { Release access to the screen }
                            My_Error_Code := Screen^.Release_Fast;
                            If My_Error_Code <> 0
                              then
                                Begin
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': Screen^.Release_Fast error', My_Error_Code );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Error_Code );
                                 {$EndIf}
                                  RunError( My_Error_Code );
                                End;
                          End
                        else
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Error_Code );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Reserve_Fast error', My_Error_Code );
                           {$EndIf}
                          End;
                    End
                  else
                    If WinFillRect( New_Presentation_Space, Rectangles[ 0 ], DIVE_Initial_Color )
                      then
                        My_Error_Code := 0
                      else
                        Begin
                          My_Error_Code := WinGetLastError( HWND_Desktop );
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': WinFillRect error', My_Error_Code );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ScrnBuf8.' + Title + ': WinFillRect error', My_Error_Code );
                         {$EndIf}
                        End;
               { Release the handle request to paint the window }
                If not WinEndPaint( New_Presentation_Space )
                  then
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': WinEndPaint error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': WinEndPaint error', My_Error_Code );
                     {$EndIf}
                    End;
              End
            else
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': WinBeginPaint error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': WinBeginPaint error', My_Error_Code );
               {$EndIf}
              End;
          If My_Error_Code = 0
            then
              Begin
               {$IfDef FreePascal}
                My_Window_Function := LongWord( WinDefWindowProc( Window_Handle, The_Message,
                                                                  @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Window_Function := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
              End
            else
              My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code  );
         {$EndIf}
        End;

     (* This sub-procedure processes the mouse buttons event *)
      Procedure Mouse_Buttons;
        Const
          Title = 'My_Window_Function.Mouse_Buttons';
        Var
         { Rectangle coordinates holder }
          Rectangles: packed Array[ 0 .. Pred( Maximum_Rectangles ) ] of RectL;
          My_Mouse_X,
          My_Mouse_Y: LongInt;
        Begin
         {$IfDef FreePascal}
          My_Mouse_X := MessagePart1;
          Asm
           { My_Mouse_Y := Short1FromMP( MessagePart1 ) }
            Mov EBx, My_Mouse_X
           { My_Mouse_X := Short1FromMP( MessagePart1 ) }
            MovSX EAx, Bx
            SAR EBx, 16
            Mov My_Mouse_X, EAx
            Mov My_Mouse_Y, EBx
          End [ 'EAx', 'EBx' ];
         {$Else}
          My_Mouse_X := Short1FromMP( MessagePart1 );
          My_Mouse_Y := Short2FromMP( MessagePart1 );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': starting at ' + ToStr( My_Mouse_X ) + ', ' + ToStr( My_Mouse_Y ) );
         {$EndIf}
          Case The_Message of
            WM_Button1Up:
              DIVE_Button1 := False;
            WM_Button2Up:
              DIVE_Button2 := False;
            WM_Button3Up:
              DIVE_Button3 := False;
            WM_Button1Down:
              DIVE_Button1 := True;
            WM_Button2Down:
              DIVE_Button2 := True;
            WM_Button3Down:
              DIVE_Button3 := True;
          End;  {case}
          If WinQueryWindowRect( Window_Handle, Rectangles[ 0 ] )
            then
              Begin
                DIVE_Pointer_X := ( My_Mouse_X * DIVE_Width ) div Rectangles[ 0 ].XRight;
                DIVE_Pointer_Y := DIVE_Height - ( ( My_Mouse_Y * DIVE_Height ) div Rectangles[ 0 ].YTop );
                Mouse_Set_All( DIVE_Pointer_Y, DIVE_Pointer_X, DIVE_Button1, DIVE_Button2, DIVE_Button3 );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': X=', DIVE_Pointer_X );
                TWriteLnInt( Trace_File, Title + ': Y=', DIVE_Pointer_Y );
                TWriteLnBoolean( Trace_File, Title + ': B1=', DIVE_Button1 );
                TWriteLnBoolean( Trace_File, Title + ': B2=', DIVE_Button2 );
                TWriteLnBoolean( Trace_File, Title + ': B3=', DIVE_Button3 );
               {$EndIf}
              End
            else
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': WinQueryWinRect error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': WinQueryWindowRect error', My_Error_Code );
               {$EndIf}
              End;
          Mouse_Change := True;
         {$IfDef FreePascal}
          My_Error_Code := LongWord( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
          My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles a character event *)
      Procedure Character;
        Const
          Title = 'My_Window_Function.Character';
        Var
          Hold_Char: Char;
          Shift,
          Control,
          Alternate: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Shift := ( MessagePart1 and KC_Shift ) <> 0;
          Control := ( MessagePart1 and KC_Ctrl ) <> 0;
          Alternate := ( MessagePart1 and KC_Alt ) <> 0;
          Set_KeyBoard_Shift( Shift );
          Set_KeyBoard_Control( Control );
          Set_KeyBoard_Alternate( Alternate );
          If ( MessagePart1 and KC_KeyUp ) = 0
            then
              Begin { Key is being Released }
               {$IfDef FreePascal}
                If byte( Ex_Char1FromMP( MessagePart2 ) ) = 224
                  then
                    Begin
                      Hold_Char := Ex_Char2FromMP( MessagePart2 );
                      Add_KeyCodes( #0, Hold_Char );
                    End
                  else
                    Begin
                      Hold_Char := Ex_Char1FromMP( MessagePart2 );
                     { Don't know why, but this will correct the message stream }
                      If Hold_Char <> #0
                        then
                          Add_KeyCode( Hold_Char );
                    End;
               {$Else}
                If byte( Char1FromMP( MessagePart2 ) ) = 224
                  then
                    Begin
                      Hold_Char := Char( Char2FromMP( MessagePart2 ) );
                      Add_KeyCodes( #0, Hold_Char );
                    End
                  else
                    Begin
                      Hold_Char := Char( Char1FromMP( MessagePart2 ) );
                     { Don't know why, but this will correct the message stream }
                      If Hold_Char <> #0
                        then
                           Add_KeyCode( Hold_Char );
                    End;
               {$EndIf}
                My_Window_Function := 0;
              End
            else
              Begin { Key is being pressed }
               {$IfDef FreePascal}
                My_Window_Function := LongWord( WinDefWindowProc( Window_Handle, The_Message,
                                                                  @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Window_Function := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the Set palette event *)
      Procedure Set_Palette;
        Const
          Title = 'My_Window_Function.Set_Palette';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set the physical palette }
          My_Error_Code := GPIAnimatePalette( DIVE_Palette_Handle, LcolF_ConsecRGB,
                                              0, 240, LongInt( DIVEPalette[ 10 ] ) );
          If My_Error_Code = Pal_Error
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPIAnimatePalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GPIAnimatePalette error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End
            else
              Begin
               {$IfDef Trace}
               {$IfDef Trace2}
                TWriteLnInt( Trace_File, Title + ': GPIAnimatePalette result is', My_Error_Code );
               {$EndIf} {Trace2}
               {$EndIf} {Trace}
              End;
         { Set the DIVE palette mapper }
          My_Error_Code := DIVESetDestinationPalette( DIVE_Instance, 0, 256, Nil );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVESetDestinationPalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetDestinationPalette error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef FreePascal}
          My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf} {FP}
          My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the disable blitter event *)
      Procedure Disable_Blitter;
        Const
          Title = 'My_Window_Function.Disable_Blitter';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Disable the dive system }
          My_Error_Code := Reset_Signal_Semaphore( DIVE_Running );
         { Disable the blitter }
          My_Error_Code := DIVESetupBlitter( DIVE_Instance, nil );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVESetupBlitter error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetupBlitter - nil error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End
            else
              Begin
               {$IfDef FreePascal}
                My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
              End;
          My_Window_Function := MResult( My_Error_Code );
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the enable blitter event *)
      Procedure Enable_Blitter;
        Const
          Title = 'My_Window_Function.Enable_Blitter';
        Var
         {$IfDef FreePascal}
          Update_Rectangle: ^RectL;
         {$EndIf}
         { Point to offset from Desktop }
          Screen_Point: PointL;
         { Window position }
          Window_Position: SWP;
         { Region handle }
          Handle_Region: HRGN;
         { Rectangle coordinates holder }
          Rectangles: packed Array[ 0 .. Pred( Maximum_Rectangles ) ] of RectL;
         { Processing control structure }
          Region_Control: RGNRect;
         { structure for DIVE setup blitter }
          Blitter_Stuff: Setup_Blitter;
          Okay: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Okay := True;
         { Disable the dive system }
          My_Error_Code := Reset_Signal_Semaphore( DIVE_Running );
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          If DIVE_Handle_Presentation_Space <> 0
            then
              Begin
                Handle_Region := GpiCreateRegion( DIVE_Handle_Presentation_Space, 0,
                                                 {$IfDef VirtualPascal}
                                                  @Rectangles[ 0 ] );
                                                 {$Else}
                                                  Rectangles[ 0 ] );
                                                 {$EndIf}
                If Handle_Region <> RGN_Error
                  then
                    Begin
                     { NOTE: If mp1 is zero, then this was just a move message.
                       Illustrate the visible region on a WM_VRNENABLE. }
                      WinQueryVisibleRegion( Window_Handle, Handle_Region );
                      Region_Control.ircStart := 0;
                      Region_Control.crc := Maximum_Rectangles;
                      Region_Control.ulDirection := RectDir_LfRt_TopBot;
                     { Get the union of the rectangles }
                     {$IfDef FreePascal}
                      Update_Rectangle := Nil;
                      If GpiQueryRegionRects( DIVE_Handle_Presentation_Space, Handle_Region,
                                              Update_Rectangle^, Region_Control, Rectangles[ 0 ] )
                     {$Else}
                      If GpiQueryRegionRects( DIVE_Handle_Presentation_Space, Handle_Region,
                                              nil, Region_Control, Rectangles[ 0 ] )
                     {$EndIf}
                        then
                          Begin
                           { Now find the window position and size, relative to parent. }
                            WinQueryWindowPos( Client_Window_Handle, Window_Position );
                           { Convert the point to offset from desktop lower left. }
                            Screen_Point.X := Window_Position.X;
                            Screen_Point.Y := Window_Position.Y;
                            If WinMapWindowPoints( DIVE_Window_Handle, HWND_Desktop, Screen_Point, 1 )
                              then
                                Begin
                                 { Set up the DIVE parameters }
                                  Blitter_Stuff.ulStructLen := SizeOf( Setup_Blitter );
                                  Blitter_Stuff.fccSrcColorFormat := DIVE_Source_Format;
                                  Blitter_Stuff.ulSrcWidth := DIVE_Width;
                                  Blitter_Stuff.ulSrcHeight := DIVE_Height;
                                  Blitter_Stuff.ulSrcPosX := 0;
                                  Blitter_Stuff.ulSrcPosY := 0;
                                  Blitter_Stuff.fInvert := ULONG( False );
                                  Blitter_Stuff.ulDitherType := 0;
                                  Blitter_Stuff.fccDstColorFormat := FOURCC_SCRN;
                                  Blitter_Stuff.ulDstWidth := Window_Position.cX;
                                  Blitter_Stuff.ulDstHeight := Window_Position.cY;
                                  Blitter_Stuff.lDstPosX := 0;
                                  Blitter_Stuff.lDstPosY := 0;
                                  Blitter_Stuff.lScreenPosX := Screen_Point.X;
                                  Blitter_Stuff.lScreenPosY := Screen_Point.Y;
                                  Blitter_Stuff.ulNumDstRects := Region_Control.crcReturned;
                                  Blitter_Stuff.pVisDstRects := @Rectangles;
                                 { Transfer parameters to the DIVE system }
                                  My_Error_Code := DIVESetupBlitter( DIVE_Instance, @Blitter_Stuff );
                                  Okay := My_Error_Code = 0;
                                  If not Okay
                                    then
                                      Begin
                                       {$IfDef Trace}
                                        TWriteLnInt( Trace_File, Title + ': DIVESetupBlitter error', My_Error_Code );
                                       {$EndIf}
                                        DosBeep( 2000, 100 );
                                      End;
                                End
                              else
                                Begin
                                  My_Error_Code := WinGetLastError( HWND_Desktop );
                                 {$IfDef Trace}
                                  TWriteLnInt( Trace_File, Title + ': WinMapWindowPoints error', My_Error_Code );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Error_Dialog( 'ScrnBuf8.' + Title + ': WinMapWindowPoints error', My_Error_Code );
                                 {$EndIf}
                                  Okay := False;
                                End;
                          End
                        else
                          Begin
                            My_Error_Code := WinGetLastError( HWND_Desktop );
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': GPIQueryRegionRects error', My_Error_Code );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title +
                                          ': GPIQueryRegionRects error, no rectangles', My_Error_Code );
                           {$EndIf}
                            My_Error_Code := DIVESetupBlitter( DIVE_Instance, nil );
                            Okay := False;
                          End;
                      If not GpiDestroyRegion( DIVE_Handle_Presentation_Space, Handle_Region )
                        then
                          Begin
                            My_Error_Code := WinGetLastError( HWND_Desktop );
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': GPIDestroyRegion error', My_Error_Code );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': GPIDestroyRegion error', My_Error_Code );
                           {$EndIf}
                            Okay := False;
                          End;
                    End
                  else
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': GPICreateRegion error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': GPICreateRegion error', My_Error_Code );
                     {$EndIf}
                      Okay := False;
                    End;
              End
            else
              Begin
                My_Error_Code := Invalid_Handle;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Invalid presentation space error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': Invalid presentation space error', My_Error_Code );
               {$EndIf}
                Okay := False;
              End;
          If Okay
            then
              Begin
                My_Error_Code := Post_Signal_Semaphore( DIVE_Running );
               {$IfDef Trace}
                If My_Error_Code <> 0
                  then
                    TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Running ) error', My_Error_Code );
               {$EndIf}
              End
            else
              Begin
                My_Error_Code := Reset_Signal_Semaphore( DIVE_Running );
               {$IfDef Trace}
                If My_Error_Code <> 0
                  then
                    TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Running ) error', My_Error_Code );
               {$EndIf}
                My_Error_Code := 0;
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': DIVE system remains disabled' );
               {$EndIf}
              End;
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef FreePascal}
          My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
         { Set the return code }
          My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the window activate event *)
      Procedure Window_Activate;
        Const
          Title = 'My_Window_Function.Window_Activate';
        Var
         { Window anchor block handle }
          Window_Anchor_Block: HAB;
         { Temporary palette handle }
          Temp_Palette_Handle: HPal;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Case MessagePart1 of
            0:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': starting deactivate' );
               {$EndIf}
                If GPISelectPalette( DIVE_Handle_Presentation_Space, NullHandle ) = Pal_Error
                  then
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': GPISelectPalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': GPISelectPalette error', My_Error_Code );
                     {$EndIf}
                    End;
               { Set the DIVE palette mapper }
                My_Error_Code := DIVESetDestinationPalette( DIVE_Instance, 0, 256, Nil );
                If My_Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': DIVESetDestinationPalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetDestinationPalette error', My_Error_Code );
                     {$EndIf}
                    End;
               {$IfDef FreePascal}
                My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
                Foreground := False;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': finished deactivate, result is', My_Error_Code );
               {$EndIf}
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': starting activate' );
               {$EndIf}
                Temp_Palette_Handle := DIVE_Palette_Handle;
               { Translate the palette for use }
                Translate_Palette_Buffer( DIVE_Explicit );
                DIVE_Explicit := False;
               { Create the initial palette }
                Window_Anchor_Block := WinQueryAnchorBlock( Window_Handle );
                DIVE_Palette_Handle := GPICreatePalette( Window_Anchor_Block, LCOL_PureColor, LCOLF_ConsecRGB, 245,
                                                        {$IfDef FreePascal}
                                                         LongWord( DIVEPalette[ 10 ] ) );
                                                        {$Else}
                                                         LongInt( DIVEPalette[ 10 ] ) );
                                                        {$EndIf}
                If DIVE_Palette_Handle = HPal( GPI_Error ) { Modified for VirtualPascal }
                  then
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': GPICreatePalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GPICreatePalette error', My_Error_Code );
                     {$EndIf}
                      RunError( My_Error_Code );
                    End;
                If GPISelectPalette( DIVE_Handle_Presentation_Space, DIVE_Palette_Handle ) = Pal_Error
                  then
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': GPISelectPalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': GPISelectPalette error', My_Error_Code );
                     {$EndIf}
                    End;
                If WinRealizePalette( Window_Handle, DIVE_Handle_Presentation_Space,
                                     {$IfDef FreePascal}
                                      @My_Result ) = Pal_Error
                                     {$Else}
                                      My_Result ) = Pal_Error
                                     {$EndIf}
                  then
                    Begin
                      My_Error_Code := WinGetLastError( HWND_Desktop );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': WinRealizePalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': WinRealizePalette error', My_Error_Code );
                     {$EndIf}
                    End;
                If Temp_Palette_Handle <> 0
                  then
                    If not GPIDeletePalette( Temp_Palette_Handle )
                      then
                        Begin
                          My_Error_Code := WinGetLastError( HWND_Desktop );
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': GPIDeletePalette error', My_Error_Code );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ScrnBuf8.' + Title + ': GPIDeletePalette error', My_Error_Code );
                         {$EndIf}
                        End;
               { Set the DIVE palette mapper }
                My_Error_Code := DIVESetDestinationPalette( DIVE_Instance, 0, 256, Nil );
                If My_Error_Code <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': DIVESetDestinationPalette error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetDestinationPalette error', My_Error_Code );
                     {$EndIf}
                    End;
               {$IfDef FreePascal}
                My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
                Foreground := True;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': finished activate, result is', My_Error_Code );
               {$EndIf}
              End;
          End; {case}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the window create event *)
      Procedure Window_Create;
        Const
          Title = 'My_Window_Function.Window_Create';
        Var
         { Window anchor block handle }
          Window_Anchor_Block: HAB;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Get the Anchor block handle }
          Window_Anchor_Block := WinQueryAnchorBlock( Window_Handle );
          If Window_Anchor_Block = NullHandle
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': WinQueryAnchorBlock error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': WinQueryAnchorBlock error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Initialize the screen device }
          DIVE_Handle_Device_Context := WinOpenWindowDC( Window_Handle );
          If DIVE_Handle_Device_Context = NullHandle
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': WinOpenWindowDC error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': WinOpenWindowDC error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Create the presentation space }
          DIVE_Handle_Presentation_Space := GPICreatePS( Window_Anchor_Block, DIVE_Handle_Device_Context, PageSize,
                                                         PU_Pels or GPIF_Default or GPIT_Micro or GPIA_Assoc );
          If DIVE_Handle_Presentation_Space = HPal( GPI_Error ) { Modified for VirtualPascal }
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPICreatePS error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GPICreatePS error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Translate the palette for use }
          Translate_Palette_Buffer( DIVE_Explicit );
         { Create the initial palette }
          DIVE_Palette_Handle := GPICreatePalette( Window_Anchor_Block, LCOL_PureColor, LCOLF_ConsecRGB, 245,
                                                  {$IfDef FreePascal}
                                                   LongWord( DIVEPalette[ 10 ] ) );
                                                  {$Else}
                                                   LongInt( DIVEPalette[ 10 ] ) );
                                                  {$EndIf}
          If DIVE_Palette_Handle = HPal( GPI_Error ) { Modified for VirtualPascal }
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPICreatePalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GPICreatePalette error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Select the palette for use }
          Old_Palette_Handle := GPISelectPalette( DIVE_Handle_Presentation_Space, DIVE_Palette_Handle );
          If Old_Palette_Handle = Pal_Error
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPISeletePalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GPISelectPalette error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Set the palette }
          If WinRealizePalette( Window_Handle, DIVE_Handle_Presentation_Space,
                               {$IfDef FreePascal}
                                @My_Result ) = Pal_Error
                               {$Else}
                                My_Result ) = Pal_Error
                               {$EndIf}
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': WinRealizePalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': WinRealizePalette error', My_Error_Code );
               {$EndIf}
              End;
         { Set the DIVE palette mapper }
          My_Error_Code := DIVESetDestinationPalette( DIVE_Instance, 0, 256, Nil );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVESetDestinationPalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetDestinationPalette error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Call the original code }
         {$IfDef FreePascal}
          My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
          My_Window_Function := MResult( My_Error_Code );
         { Set the pointer buttons }
          DIVE_Button1 := False;
          DIVE_Button2 := False;
          DIVE_Button3 := False;
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Set the semaphore to remind the system that the screen is started }
          My_Error_Code := Post_Signal_Semaphore( Screen_Started );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Error_Code );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the window destroy event *)
      Procedure Window_Destroy;
        Const
          Title = 'My_Window_Function.Window_Destroy';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Lock the structure }
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          If GPISelectPalette( DIVE_Handle_Presentation_Space, NullHandle ) = Pal_Error
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPISelectPalette error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': GPISelectPalette error', My_Error_Code );
               {$EndIf}
              End;
          If DIVE_Palette_Handle <> 0
            then
              If not GPIDeletePalette( DIVE_Palette_Handle )
                then
                  Begin
                    My_Error_Code := WinGetLastError( HWND_Desktop );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': GPIDeletePalette error', My_Error_Code );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ScrnBuf8.' + Title + ': GPIDeletePalette error', My_Error_Code );
                   {$EndIf}
                    DIVE_Palette_Handle := 0;
                  End;
          If not GPIDestroyPS( DIVE_Handle_Presentation_Space )
            then
              Begin
                My_Error_Code := WinGetLastError( HWND_Desktop );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GPIDestroyPS error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': GPIDestroyPS error', My_Error_Code );
               {$EndIf}
              End;
         {$IfDef FreePascal}
          My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
          My_Window_Function := MResult( My_Error_Code );
         { Release the semaphore }
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the Window close event *)
      Procedure Window_Close;
        Const
          Title = 'My_Window_Function.Window_Close';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting'  );
         {$EndIf}
         { Tell the DIVE system to stop blitting }
          My_Error_Code := Reset_Signal_Semaphore( DIVE_Running );
         { Lock the structure }
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Disable the DIVE Blitter region }
          My_Error_Code := DIVESetupBlitter( DIVE_Instance, nil );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVESetupBlitter error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': DIVESetupBlitter - nil error', My_Error_Code )
               {$EndIf}
              End
            else
              Begin
               { Then let the default routine finish the close. }
               {$IfDef FreePascal}
                My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
               {$Else}
                My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
               {$EndIf}
              End;
          My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the wake event *)
      Procedure Wake_Procedure;
        Const
          Title = 'My_Window_Function.Wake_Procedure';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef FreePascal}
          My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
          My_Window_Function := MResult( My_Error_Code );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the Translate *)
      Procedure Translate_Accel;
        Const
          Title = 'My_Window_Function.Translate_Accel';
        Var
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
{ OS/2 uses this code to signal a mouse scroll movement and translates it into arrow codes automatically }
         {$IfDef FreePascal}
          My_Result := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
         {$Else}
          My_Result := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
         {$EndIf}
          DIVE_VWheel := 0;
          DIVE_HWheel := 0;

          My_Window_Function := MResult( My_Result );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'My_Window_Function';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        My_Window_Function := 0;
       { Reset the signal }
        My_Error_Code := Reset_Signal_Semaphore( Dive_Thread_Status );
       { Handle the event }
        Case The_Message of
          WM_Paint:
            Window_Paint;
          WM_MouseMove,
          WM_Button1Up,
          WM_Button2Up,
          WM_Button3Up,
          WM_Button1Down,
          WM_Button2Down,
          WM_Button3Down:
            Mouse_Buttons;
          WM_TranslateAccel:
            Translate_Accel;
          WM_Char:
            Character;
          WM_Wake:
            Wake_Procedure;
          WM_RealizePalette:
            Set_Palette;
          WM_VRNDisabled:
            Disable_Blitter;
          WM_VRNEnabled:
            Enable_Blitter;
          WM_Activate:
            Window_Activate;
          WM_Create:
            Window_Create;
          WM_Destroy:
            Window_Destroy;
          WM_Close:
            Window_Close;
          else
            Begin
             {$IfDef Trace}
              Case The_Message of
                WM_AdjustWindowPos:
                  My_String := 'WM_AdjustWindowPos';
                WM_BeginDrag:
                  My_String := 'WM_BeginDrag';
                WM_BeginSelect:
                  My_String := 'WM_BeginSelect';
                WM_Button1Click:
                  My_String := 'WM_Button1Click';
                WM_Button1DblClk:
                  My_String := 'WM_Button1DblClk';
                WM_Button1MotionEnd:
                  My_String := 'WM_Button1MotionEnd';
                WM_Button1MotionStart:
                  My_String := 'WM_Button1MotionStart';
                WM_Button2Click:
                  My_String := 'WM_Button2Click';
                WM_Button2DblClk:
                  My_String := 'WM_Button2DblClk';
                WM_Button2MotionEnd:
                  My_String := 'WM_Button2MotionEnd';
                WM_Button2MotionStart:
                  My_String := 'WM_Button2MotionStart';
                WM_Button3Click:
                  My_String := 'WM_Button3Click';
                WM_Button3DblClk:
                  My_String := 'WM_Button3DblClk';
                WM_Button3MotionEnd:
                  My_String := 'WM_Button3MotionEnd';
                WM_Button3MotionStart:
                  My_String := 'WM_Button3MotionStart';
                WM_CalcValidRects:
                  My_String := 'WM_CalcValidRects';
                WM_Command:
                  My_String := 'WM_Command';
                WM_ContextHelp:
                  My_String := 'WM_ContextHelp';
                WM_Control:
                  My_String := 'WM_Control';
                WM_ContextMenu:
                  My_String := 'WM_ContextMenu';
                WM_DestroyClipBoard:
                  My_String := 'WM_DestroyClipBoard';
                WM_DrawClipBoard:
                  My_String := 'WM_DrawClipBoard';
                WM_DrawItem:
                  My_String := 'WM_DrawItem';
                WM_Enable:
                  My_String := 'WM_Enable';
                WM_EndDrag:
                  My_String := 'WM_EndDrag';
                WM_EndSelect:
                  My_String := 'WM_EndSelect';
                WM_EraseBackground:
                  My_String := 'WM_EraseBackground';
                WM_FocusChange:
                  My_String := 'WM_FocusChange';
                WM_FormatFrame:
                  My_String := 'WM_FormatFrame';
                WM_HScroll:
                  My_String := 'WM_HScroll';
                WM_HScrollClipBoard:
                  My_String := 'WM_HScrollClipBoard';
                WM_InitDlg:
                  My_String := 'WM_InitDlg';
                WM_InitMenu:
                  My_String := 'WM_InitMenu';
                WM_MeasureItem:
                  My_String := 'WM_MeasureItem';
                WM_MenuSelect:
                  My_String := 'WM_MenuSelect';
                WM_MinMaxFrame:
                  My_String := 'WM_MinMaxFrame';
                WM_MouseFirst:
                  My_String := 'WM_MouseFirst';
                WM_Move:
                  My_String := 'WM_Move';
                WM_Open:
                  My_String := 'WM_Open';
                WM_PaintClipBoard:
                  My_String := 'WM_PaintClipBoard';
                WM_QueryFocusChain:
                  My_String := 'WM_QueryFocusChain';
                WM_QueryDlgCode:
                  My_String := 'WM_QueryDlgCode';
                WM_Quit:
                  My_String := 'WM_Quit';
                WM_SaveApplication:
                  My_String := 'WM_SaveApplication';
                WM_SetFocus:
                  My_String := 'WM_SetFocus';
                WM_SetSelection:
                  My_String := 'WM_SetSelection';
                WM_SingleSelect:
                  My_String := 'WM_SingleSelect';
                WM_Show:
                  My_String := 'WM_Show';
                WM_Size:
                  My_String := 'WM_Size';
                WM_SizeClipBoard:
                  My_String := 'WM_SizeClipBoard';
                WM_SysColorChange:
                  My_String := 'WM_SysColorChange';
                WM_SysCommand:
                  My_String := 'WM_SysCommand';
                WM_TextEdit:
                  My_String := 'WM_TextEdit';
                WM_Timer:
                  My_String := 'WM_Timer';
                WM_TranslateAccel:
                  My_String := 'WM_TranslateAccel';
                WM_User:
                  My_String := 'WM_User';
                WM_UpdateFrame:
                  My_String := 'WM_UpdateFrame';
                WM_VScrollClipBoard:
                My_String := 'WM_VScrollClipBoard';
                WM_VScroll:
                  My_String := 'WM_VScroll';
                WM_WindowPosChanged:
                  My_String := 'WM_WindowPosChanged';
                else
                  Begin
                   {$IfDef SpeedPascal}
                    My_String := 'Unknown message = ' + ToStr( The_Message );
                   {$Else}
                   {$IfDef VirtualPascal}
                    My_String := 'Unknown message = ' + ToStr( The_Message );
                   {$Else}
                    My_String := 'Unknown message';
                   {$EndIf} {VP}
                   {$EndIf} {SP}
                  End;
              End {case};
              TWriteLn( Trace_File, Title + ': ' + My_String + ' starting' );
             {$EndIf} {Trace}
             {$IfDef FreePascal}
              My_Error_Code := LongInt( WinDefWindowProc( Window_Handle, The_Message, @MessagePart1, @MessagePart2 ) );
             {$Else}
              My_Error_Code := WinDefWindowProc( Window_Handle, The_Message, MessagePart1, MessagePart2 );
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ' +  My_String + ' finished, result is', My_Error_Code );
             {$EndIf}
             { Set the return code }
              My_Window_Function := MResult( My_Error_Code );
            End;
        End; { Case }
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {OS/2}
{----------------------------------------------------------------------------}
{$IfDef WindowsAll}
{----------------------------------------------------------------------------}

(***************************************

  Function:  My window function.

    This function handles the commands
    dispatched to the display window.
    To maximize efficiency, the messages
    are arranged in order of likelyhood
    of frequency.

***************************************)

   {$IfDef FreePascal}
    Function My_Window_Function( Window_Handle: HWND; The_Message: LongWord; W_Param, I_Param: WParam ): LResult;
      StdCall; Far;
   {$Else}
    Function My_Window_Function( Window_Handle: HWND; The_Message, W_Param, I_Param: LongInt ): LongInt;
      CDECL; Far;
   {$EndIf}
      Var
        My_Error_Code: LongInt;

     (* This sub-procedure handles a window paint event *)
      Procedure Window_Paint;
        Const
          Title = 'My_Window_Function.Window_Paint';
        Var
         {$IfDef SpeedPascal}
          Rectangle: Rect;
         {$Else}
          Rectangle: TRect;
         {$EndIf}
          Presentation_Space: HDC;
         {$IfDef SpeedPascal}
          Paint_Structure: PaintStruct;
         {$Else}
          Paint_Structure: TPaintStruct;
         {$EndIf}
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Error_Code := Check_Signal_Semaphore( DIVE_Running );
          If My_Error_Code = 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': DIVE is running, starting DIVE_Update_Screen' );
               {$EndIf}
                My_Error_Code := Screen^.Reserve_Fast;
                If My_Error_Code = 0
                  then
                    Begin
                      DIVE_Update_Screen;
                      My_Error_Code := Screen^.Release_Fast;
                      If My_Error_Code <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': Screen^.Release_Fast error', My_Error_Code );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Error_Code );
                           {$EndIf}
                            RunError( My_Error_Code );
                          End;
                    End
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Screen^.Reserve_Fast error', My_Error_Code );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Reserve_Fast error', My_Error_Code );
                     {$EndIf}
                    End;
               { Tell the system that the window is updated }
                ValidateRect( Window_Handle, Nil );
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': Dive is not ready yet, using default code' );
               {$EndIf}
               { Request the handle to paint the window }
                Presentation_Space := BeginPaint( Window_Handle, Paint_Structure );
               { Get the client rectangle and paint if it exists }
                If GetClientRect( Window_Handle, Rectangle )
                  then
                    FillRect( Presentation_Space, Rectangle, DIVE_Initial_Color );
               { Release the handle request to paint the window }
                EndPaint( Window_Handle, Paint_Structure );
              End;
         { Set the return code }
          My_Window_Function := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the mouse buttons *)
      Procedure Mouse_Button;
        Const
          Title = 'My_Window_Function.Mouse_Button';
        Var
          My_Mouse_X,
          My_Mouse_Y: LongInt;
         {$IfDef SpeedPascal}
          Rectangle: Rect;
         {$Else}
          Rectangle: TRect;
         {$EndIf}
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Mouse_X := I_Param and $FFFF;
          My_Mouse_Y := I_Param shr 16;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': WM_Button: X = ', My_Mouse_X );
          TWriteLnInt( Trace_File, Title + ': WM_Button: Y = ', My_Mouse_Y );
         {$EndIf}
          Case The_Message of
            WM_LButtonUp:
              DIVE_Button1 := False;
            WM_MButtonUp:
              DIVE_Button2 := False;
            WM_RButtonUp:
              DIVE_Button3 := False;
            WM_LButtonDown:
              DIVE_Button1 := True;
            WM_MButtonDown:
              DIVE_Button2 := True;
            WM_RButtonDown:
              DIVE_Button3 := True;
          End;  {case}
         { Same window as DIVE_Window_Handle }
          If GetClientRect( Window_Handle, Rectangle )
            then
              Begin
                DIVE_Pointer_X := ( My_Mouse_X * DIVE_Width ) div Rectangle.Right;
                DIVE_Pointer_Y := ( My_Mouse_Y * DIVE_Height ) div Rectangle.Bottom;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': X =', DIVE_Pointer_X );
                TWriteLnInt( Trace_File, Title + ': Y =', DIVE_Pointer_Y );
                TWriteLnBoolean( Trace_File, Title + ': B1 =', DIVE_Button1 );
                TWriteLnBoolean( Trace_File, Title + ': B2 =', DIVE_Button2 );
                TWriteLnBoolean( Trace_File, Title + ': B3 =', DIVE_Button3 );
               {$EndIf}
              End
            else
              Begin
                My_Error_Code := GetLastError;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': GetClientRect error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': GetClientRect error', My_Error_Code );
               {$EndIf}
              End;
          Mouse_Change := True;
          My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
         { Set the return code }
          My_Window_Function := My_Error_Code;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles a scroll wheel event *)
      Procedure Scroll_VWheel;
        Const
          Title = 'My_Window_Function.Scroll_VWheel';
        Var
          Keys,
          Delta: Word;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Retreive the value }
          Delta := W_Param shr 16;
          Keys := W_Param and $FFFF;
         { Note the direction }
          If Delta > $7FFF
            then
              DIVE_VWheel := -1
            else
              DIVE_VWheel := 1;
          Mouse_Change := True;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Delta is ', Delta );
          TWriteLnInt( Trace_File, Title + ': Keys is ', Keys );
          TWriteLnInt( Trace_File, Title + ': DIVE_VWheel is ', DIVE_VWheel );
         {$EndIf}
         { Set the return code }
          My_Window_Function := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles the character *)
      Procedure Character_Procedure;
       {$IfDef FreePascal} Inline; {$EndIf}
        Const
          Title = 'My_Window_Function.Character_Procedure';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Add character to the queue }
          Add_KeyCode( Char( W_Param ) );
         { Set the return code }
          My_Window_Function := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles a key press *)
      Procedure Key_Pressed;
        Const
          Title = 'My_Window_Function.Key_Pressed';
        Var
          Temp: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Case W_Param of
            VK_Shift:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Shift' );
               {$EndIf}
                Set_KeyBoard_Shift( True );
              End;
            VK_Control:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Control' );
               {$EndIf}
                Set_KeyBoard_Control( True );
              End;
            VK_Capital:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Capital' );
               {$EndIf}
                Temp := Get_KeyBoard_CapLock;
                Set_KeyBoard_CapLock( not Temp );
              End;
            VK_Insert:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Insert' );
               {$EndIf}
                Temp := Get_KeyBoard_Insert;
                Set_KeyBoard_Insert( not Temp );
              End;
            VK_NumLock:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_NumLock' );
               {$EndIf}
                Temp := Get_KeyBoard_NumLock;
                Set_KeyBoard_NumLock( not Temp );
              End;
            VK_Scroll:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Scroll' );
               {$EndIf}
                Temp := Get_KeyBoard_ScroLock;
                Set_KeyBoard_ScroLock( not Temp );
              End;
          End; {case}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles a key release *)
      Procedure Key_Released;
        Const
          Title = 'My_Window_Function.Key_Released';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Case W_Param of
            VK_Left:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Left' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #115 )
                  else
                    Add_KeyCodes( #0, 'K' );
              End;
            VK_Up:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Up' );
               {$EndIf}
                Add_KeyCodes( #0, 'H' );
              End;
            VK_Right:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Right' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #116 )
                  else
                    Add_KeyCodes( #0, 'M' );
              End;
            VK_Down:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Down' );
               {$EndIf}
                Add_KeyCodes( #0, 'P' );
              End;
            VK_Prior:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Prior' );
               {$EndIf}
                Add_KeyCodes( #0, 'I' );
              End;
            VK_Next:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Next' );
               {$EndIf}
                Add_KeyCodes( #0, 'Q' );
              End;
            VK_Home:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Home' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #119 )
                  else
                    Add_KeyCodes( #0, #71 );
              End;
            VK_End:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_End' );
               {$EndIf}
                If Get_KeyBoard_Control
                  then
                    Add_KeyCodes( #0, #117 )
                  else
                    Add_KeyCodes( #0, #79 );
              End;
            VK_Insert:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Insert' );
               {$EndIf}
                Add_KeyCodes( #0, #82 );
              End;
            VK_Delete:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Delete' );
               {$EndIf}
                Add_KeyCodes( #0, #83 );
              End;
            VK_F1:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F1' );
               {$EndIf}
                Add_KeyCodes( #0, #59 );
              End;
            VK_F2:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F2' );
               {$EndIf}
                Add_KeyCodes( #0, #60 );
              End;
            VK_F3:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F3' );
               {$EndIf}
                Add_KeyCodes( #0, #61 );
              End;
            VK_F4:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F4' );
               {$EndIf}
                Add_KeyCodes( #0, #62 );
              End;
            VK_F5:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F5' );
               {$EndIf}
                Add_KeyCodes( #0, #63 );
              End;
            VK_F6:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F6' );
               {$EndIf}
                Add_KeyCodes( #0, #64 );
              End;
            VK_F7:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F7' );
               {$EndIf}
                Add_KeyCodes( #0, #65 );
              End;
            VK_F8:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F8' );
               {$EndIf}
                Add_KeyCodes( #0, #66 );
              End;
            VK_F9:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F9' );
               {$EndIf}
                Add_KeyCodes( #0, #67 );
              End;
            VK_F10:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F10' );
               {$EndIf}
                Add_KeyCodes( #0, #68 );
              End;
            VK_F11:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F11' );
               {$EndIf}
                Add_KeyCodes( #0, #133 );
              End;
            VK_F12:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_F12' );
               {$EndIf}
                Add_KeyCodes( #0, #134 );
              End;
            VK_Shift:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Shift' );
               {$EndIf}
                Set_KeyBoard_Shift( False );
              End;
            VK_Control:
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': VK_Control' );
               {$EndIf}
                Set_KeyBoard_Control( False );
              End;
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VK other', W_Param );
               {$EndIf}
              End;
          End; {Case}
         { Set the return code }
          My_Window_Function := 0;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-Procedure sets up the new palette *)
      Procedure SetUp_Palette;
        Const
          Title = 'My_Window_Function.SetUp_Palette';
        Var
          Indexer: LongInt;
          Presentation_Space: HDC;
          My_Old_Bitmap_Handle: HBitmap;
         {$IfNDef SpeedPascal}
          My_Bitmap_Information: TBitmapInfo absolute Bitmap_Information;
         {$EndIf}
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Request exclusive access to the DIVE system }
          My_Error_Code := DIVE_Semaphore.Reserve_With_Fast( Screen^ );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_With_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_With_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Set the physical palette }
          Set_Color_Registers( 15 );
         { Save the old bitmap handle }
          My_Old_Bitmap_Handle := Bitmap_Handle;
         { Request the presentation space}
          Presentation_Space := GetDC( Window_Handle );
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': GetDC result is ', Presentation_Space );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
         { Set up the new bitmap }
          With Bitmap_Information do
            Begin
              Header.BiSize := SizeOf( Bitmap_Information.Header );
              Header.BiWidth := Abs( DIVE_Width );
              Header.BiHeight := -Abs( DIVE_Height );
              Header.BiPlanes := 1;
              Header.BiBitCount := DIVE_Pixel_Depth;
              Header.BiCompression := 0;
              Header.BiSizeImage := 0;
              Header.BiXPelsPerMeter := 0;
              Header.BiYPelsPerMeter := 0;
              Header.BiClrUsed := 256;
              Header.BiClrImportant := 256;
             { Set up the palette }
              For Indexer := 0 to 255 do
                With Colors[ Indexer ], Screen_Palette[ Indexer ] do
                  Begin
                    rgbRed := Byte( Red shl 2 );
                    rgbBlue := Byte( Blue shl 2 );
                    rgbGreen := Byte( Green shl 2 );
                  End;
            End;
         { Create the new bitmap section }
          Bitmap_Handle := CreateDIBSection( Presentation_Space,
                                            {$IfDef SpeedPascal}
                                             BitMapInfo( Bitmap_Information ),
                                            {$Else}
                                             My_Bitmap_Information,
                                            {$EndIf}
                                             DIB_RGB_Colors, Screen_Buffer, 0, 0 );
         { Delete the old bitmap }
          If not DeleteObject( My_Old_Bitmap_Handle )
            then
              Begin
                My_Error_Code := GetLastError;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DeleteObject( My_Old_Bitmap_Handle ) error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DeleteObject error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': CreateDibSecton result is', Bitmap_Handle );
          TWriteLnInt( Trace_File, Title + ':   Screen_Buffer =', LongInt( Screen_Buffer ) );
          TWriteLnInt( Trace_File, Title + ':   Width =', Bitmap_Information.Header.BiWidth );
          TWriteLnInt( Trace_File, Title + ':   Height =', Bitmap_Information.Header.BiHeight );
          TWriteLnInt( Trace_File, Title + ':   Planes =', Bitmap_Information.Header.BiPlanes );
          TWriteLnInt( Trace_File, Title + ':   Depth =', Bitmap_Information.Header.BiBitCount );
          TWriteLnInt( Trace_File, Title + ':   Size =', Bitmap_Information.Header.BiSizeImage );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
         { Release the presentation space back to the system }
          My_Error_Code := ReleaseDC( Window_Handle, Presentation_Space );
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': ReleaseDC result is', My_Error_Code );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
         { Relinquish exclusive access }
          My_Error_Code := Screen^.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Screen^.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen^.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Set the return code }
          My_Window_Function := 0;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles the window create event *)
      Procedure Window_Create;
        Const
          Title = 'My_Window_Function.Window_Create';
        Var
          Indexer: LongInt;
          Presentation_Space: HDC;
         {$IfNDef SpeedPascal}
          My_Bitmap_Information: TBitmapInfo absolute Bitmap_Information;
         {$EndIf}
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          Presentation_Space := GetDC( Window_Handle );
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': GetDC result is ', Presentation_Space );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
          With Bitmap_Information do
            Begin
              Header.BiSize := SizeOf( Bitmap_Information.Header );
              Header.BiWidth := Abs( DIVE_Width );
              Header.BiHeight := -Abs( DIVE_Height );
              Header.BiPlanes := 1;
              Header.BiBitCount := DIVE_Pixel_Depth;
              Header.BiCompression := 0;
              Header.BiSizeImage := 0;
              Header.BiXPelsPerMeter := 0;
              Header.BiYPelsPerMeter := 0;
              Header.BiClrUsed := 256;
              Header.BiClrImportant := 256;
             { Set up the palette }
              For Indexer := 0 to 255 do
                With Colors[ Indexer ], Screen_Palette[ Indexer ] do
                  Begin
                    rgbRed := Byte( Red shl 2 );
                    rgbBlue := Byte( Blue shl 2 );
                    rgbGreen := Byte( Green shl 2 );
                  End;
            End;
          Bitmap_Handle := CreateDIBSection( Presentation_Space,
                                            {$IfDef SpeedPascal}
                                             BitMapInfo( Bitmap_Information ),
                                            {$Else}
                                             My_Bitmap_Information,
                                            {$EndIf}
                                             DIB_RGB_Colors, Screen_Buffer, 0, 0 );
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': CreateDibSecton result is ', Bitmap_Handle );
          TWriteLnInt( Trace_File, Title + ':   Screen_Buffer = ', LongInt( Screen_Buffer ) );
          TWriteLnInt( Trace_File, Title + ':   Width = ', Bitmap_Information.Header.BiWidth );
          TWriteLnInt( Trace_File, Title + ':   Height = ', Bitmap_Information.Header.BiHeight );
          TWriteLnInt( Trace_File, Title + ':   Planes = ', Bitmap_Information.Header.BiPlanes );
          TWriteLnInt( Trace_File, Title + ':   Depth = ', Bitmap_Information.Header.BiBitCount );
          TWriteLnInt( Trace_File, Title + ':   Size = ', Bitmap_Information.Header.BiSizeImage );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
          My_Error_Code := ReleaseDC( Window_Handle, Presentation_Space );
         {$IfDef Trace}
         {$IfDef Trace2}
          TWriteLnInt( Trace_File, Title + ': ReleaseDC result is', My_Error_Code );
         {$EndIf} {Trace2}
         {$EndIf} {Trace}
          My_Error_Code := Post_Signal_Semaphore( DIVE_Running );
         {$IfDef Trace}
          If My_Error_Code <> 0
            then
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Running ) error ', My_Error_Code );
         {$EndIf}
         { Set the pointer buttons }
          DIVE_Button1 := False;
          DIVE_Button2 := False;
          DIVE_Button3 := False;
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Call the original code }
          My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
          My_Window_Function := My_Error_Code;
          My_Error_Code := Post_Signal_Semaphore( Screen_Started );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Error_Code );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This procedure handles the window close event *)
      Procedure Window_Close;
        Const
          Title = 'My_Window_Function.Window_Close';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting'  );
         {$EndIf}
         { Tell the DIVE system to stop blitting }
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          My_Error_Code := Reset_Signal_Semaphore( DIVE_Running );
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Running ) error', My_Error_Code );
               {$EndIf}
              End;
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Call the default code }
          My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
         { Set the return code }
          My_Window_Function := My_Error_Code;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

     (* This sub-procedure handles a window destroy event *)
      Procedure Window_Destroy;
        Const
          Title = 'My_Window_Function.Window_Destroy';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Use_DirectDraw
            then
              Drop_DirectDraw;
         { Lock the structure }
          My_Error_Code := DIVE_Semaphore.Reserve_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Reserve_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          If not DeleteObject( Bitmap_Handle )
            then
              Begin
                My_Error_Code := GetLastError;
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DeleteObject( Bitmap_Handle ) error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DeleteObject error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
          Screen_Buffer := Nil;
         { Release the buffer }
          My_Error_Code := DIVE_Semaphore.Release_Fast;
          If My_Error_Code <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Release_Fast error', My_Error_Code );
               {$EndIf}
                RunError( My_Error_Code );
              End;
         { Warning:  Don't change! }
          My_Window_Function := 0;
          PostQuitMessage( 0 );
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Error_Code );
         {$EndIf}
        End;

      Const
        Title = 'My_Window_Function';
     {$IfDef Trace}
      Var
        My_String: String;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        My_Window_Function := 0;
       { Signal that the function has started }
        My_Error_Code := Reset_Signal_Semaphore( DIVE_Thread_Status );
       { Process the event }
        Case The_Message of
          WM_Paint:
            Window_Paint;
          WM_MouseMove,
          WM_LButtonUp,
          WM_RButtonUp,
          WM_MButtonUp,
          WM_LButtonDown,
          WM_RButtonDown,
          WM_MButtonDown:
            Mouse_Button;
          WM_MouseWheel:
            Scroll_VWheel;
          WM_Char:
            Character_Procedure;
          WM_KeyDown:
            Key_Pressed;
          WM_KeyUp:
            Key_Released;
          WM_Wake:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': WM_Wake starting' );
             {$EndIf}
              My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
              My_Window_Function := My_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WM_Wake finished, result is', My_Error_Code );
             {$EndIf}
            End;
          WM_QueryNewPalette:
            SetUp_Palette;
          WM_Activate:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': WM_Activate starting' );
             {$EndIf}
             {$IfDef SpeedPascal}
              Window_Active := Hi( W_Param ) = 0;
             {$Else}
              Window_Active := HiWord( W_Param ) = 0;
             {$EndIf}
              My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
              My_Window_Function := My_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': WM_Activate finished, result is', My_Error_Code );
             {$EndIf}
            End;
          WM_Create:
            Window_Create;
          WM_Close:
            Window_Close;
          WM_Destroy:
            Window_Destroy;
          else
            Begin
             {$IfDef Trace}
              Case The_Message of
                WM_ActivateApp:
                  My_String := 'WM_ActivateApp';
                WM_AskCbFormatName:
                  My_String := 'WM_AskCbFormatName';
                WM_CancelJournal:
                  My_String := 'WM_CancelJournal';
                WM_CancelMode:
                  My_String := 'WM_CancelMode';
                WM_ChangeCBChain:
                  My_String := 'WM_ChangeCBChain';
                WM_Char:
                  My_String := 'WM_Char';
                WM_CharToItem:
                  My_String := 'WM_CharToItem';
                WM_ChildActivate:
                  My_String := 'WM_ChildActivate';
                WM_Clear:
                  My_String := 'WM_Clear';
                WM_Command:
                  My_String := 'WM_Command';
                WM_Compacting:
                  My_String := 'WM_Compacting';
                WM_CompareItem:
                  My_String := 'WM_CompareItem';
                WM_Copy:
                  My_String := 'WM_Copy';
                WM_CopyData:
                  My_String := 'WM_CopyData';
                WM_CTLColorBtn:
                  My_String := 'WM_CTLColorBtn';
                WM_CTLColorDlg:
                  My_String := 'WM_CTLColorDlg';
                WM_CTLColorEdit:
                  My_String := 'WM_CTLColorEdit';
                WM_CTLColorListBox:
                  My_String := 'WM_CTLColorListBox';
                WM_CTLColorMsgBox:
                  My_String := 'WM_CTLColorMsgBox';
                WM_CTLColorScrollBar:
                  My_String := 'WM_CTLColorScrollBar';
                WM_CTLColorStatic:
                  My_String := 'WM_CTLColorStatic';
                WM_Cut:
                  My_String := 'WM_Cut';
                WM_DeadChar:
                  My_String := 'WM_DeadChar';
                WM_DeleteItem:
                  My_String := 'WM_DeleteItem';
                WM_DestroyClipBoard:
                  My_String := 'WM_DestroyClipBoard';
                WM_DevModeChange:
                  My_String := 'WM_DevModeChange';
                WM_DrawClipBoard:
                  My_String := 'WM_DrawClipBoard';
                WM_DrawItem:
                  My_String := 'WM_DrawItem';
                WM_DropFiles:
                  My_String := 'WM_DropFiles';
                WM_Enable:
                  My_String := 'WM_Enable';
                WM_EndSession:
                  My_String := 'WM_EndSession';
                WM_EnterIdle:
                  My_String := 'WM_EnterIdle';
                WM_EnterMenuLoop:
                  My_String := 'WM_EnterMenuLoop';
                WM_ExitMenuLoop:
                  My_String := 'WM_ExitMenuLoop';
                WM_EraseBkgnd:
                  My_String := 'WM_EraseBkgnd';
                WM_FontChange:
                  My_String := 'WM_FontChange';
                WM_GetDlgCode:
                  My_String := 'WM_GetDlgCode';
                WM_GetFont:
                  My_String := 'WM_GetFont';
                WM_GetHotKey:
                  My_String := 'WM_GetHotKey';
                WM_GetMinMaxInfo:
                  My_String := 'WM_GetMinMaxInfo';
                WM_GetText:
                  My_String := 'WM_GetText';
                WM_GetTextLength:
                  My_String := 'WM_GetTextLength';
                WM_HotKey:
                  My_String := 'WM_HotKey';
                WM_HScroll:
                  My_String := 'WM_HScroll';
                WM_HScrollClipBoard:
                  My_String := 'WM_HScrollClipBoard';
                WM_IconEraseBkgnd:
                  My_String := 'WM_IconEraseBkgnd';
                WM_InitDialog:
                  My_String := 'WM_InitDialog';
                WM_InitMenu:
                  My_String := 'WM_InitMenu';
                WM_InitMenuPopUp:
                  My_String := 'WM_InitMenuPopUp';
                WM_KeyDown:
                  My_String := 'WM_KeyDown';
                WM_KeyUp:
                  My_String := 'WM_KeyUp';
                WM_KillFocus:
                  My_String := 'WM_KillFocus';
                WM_LButtonDblClk:
                  My_String := 'WM_LButtonDblClk';
                WM_MButtonDblClk:
                  My_String := 'WM_MButtonDblClk';
                WM_MdiActivate:
                  My_String := 'WM_MdiActivate';
                WM_MdiCascade:
                  My_String := 'WM_MdiCascade';
                WM_MdiCreate:
                  My_String := 'WM_MdiCreate';
                WM_MdiDestroy:
                  My_String := 'WM_MdiDestroy';
                WM_MdiGetActive:
                  My_String := 'WM_MdiGetActive';
                WM_MdiIconArrange:
                  My_String := 'WM_MDiIconArrange';
                WM_MdiMaximize:
                  My_String := 'WM_MdiMaximize';
                WM_MdiNext:
                  My_String := 'WM_MdiNext';
                WM_MdiRefreshMenu:
                  My_String := 'WM_MdiRefreshMenu';
                WM_MdiRestore:
                  My_String := 'WM_MdiRestore';
                WM_MdiSetMenu:
                  My_String := 'WM_MdiSetMenu';
                WM_MdiTile:
                  My_String := 'WM_MdiTile';
                WM_MeasureItem:
                  My_String := 'WM_MeasureItem';
                WM_MenuChar:
                  My_String := 'WM_MenuChar';
                WM_MenuSelect:
                  My_String := 'WM_MenuSelect';
                WM_MouseActivate:
                  My_String := 'WM_MouseActivate';
                WM_MouseFirst:
                  My_String := 'WM_MouseFirst';
                WM_MouseLast:
                  My_String := 'WM_MouseLast';
                WM_Move:
                  My_String := 'WM_Move';
                WM_NcActivate:
                  My_String := 'WM_NcActivate';
                WM_NcCalcSize:
                  My_String := 'WM_NcCalcSize';
                WM_NcCreate:
                  My_String := 'WM_NcCreate';
                WM_NcDestroy:
                  My_String := 'WM_NcDestroy';
                WM_NcHitTest:
                  My_String := 'WM_NcHitTest';
                WM_NcLButtonDblClk:
                  My_String := 'WM_NcLButtonDblClk';
                WM_NcLButtonDown:
                  My_String := 'WM_NcLButtonDown';
                WM_NcLButtonUp:
                  My_String := 'WM_NcLButtonUp';
                WM_NcMButtonDblClk:
                  My_String := 'WM_NcMBottonDblClk';
                WM_NcMouseMove:
                  My_String := 'WM_NcMouseMove';
                WM_NcPaint:
                  My_String := 'WM_NcPaint';
                WM_NcRButtonDblClk:
                  My_String := 'WM_NcRButtonDblClk';
                WM_NextDlgCtl:
                  My_String := 'WM_NextDlgCtl';
                WM_PaintClipBoard:
                  My_String := 'WM_PaintClipBoard';
                WM_PaintIcon:
                  My_String := 'WM_PaintIcon';
                WM_PaletteChanged:
                  My_String := 'WM_PaletteChanged';
                WM_PaletteIsChanging:
                  My_String := 'WM_PaletteIsChanging';
                WM_ParentNotify:
                  My_String := 'WM_ParentNotify';
                WM_Paste:
                  My_String := 'WM_Paste';
                WM_Power:
                  My_String := 'WM_Power';
                WM_QueryDragIcon:
                  My_String := 'WM_QueryDragIcon';
                WM_QueryEndSession:
                  My_String := 'WM_QueryEndSession';
                WM_QueryOpen:
                  My_String := 'WM_QueryOpen';
                WM_Quit:
                  My_String := 'WM_Quit';
                WM_RButtonDblClk:
                  My_String := 'WM_RButtonDblClk';
                WM_RenderAllFormats:
                  My_String := 'WM_RenderAllFormats';
                WM_RenderFormat:
                  My_String := 'WM_RenderFormat';
                WM_SetCursor:
                  My_String := 'WM_SetCursor';
                WM_SetFocus:
                  My_String := 'WM_SetFocus';
                WM_SetFont:
                  My_String := 'WM_SetFont';
                WM_SetHotKey:
                  My_String := 'WM_SetHotKey';
                WM_SetRedraw:
                  My_String := 'WM_SetRedraw';
                WM_SetText:
                  My_String := 'WM_SetText';
                WM_ShowWindow:
                  My_String := 'WM_ShowWindow';
                WM_Size:
                  My_String := 'WM_Size';
                WM_SizeClipBoard:
                  My_String := 'WM_SizeClipBoard';
                WM_SpoolerStatus:
                  My_String := 'WM_SpoolerStatus';
                WM_SysChar:
                  My_String := 'WM_SysChar';
                WM_SysColorChange:
                  My_String := 'WM_SysColorChange';
                WM_SysCommand:
                  My_String := 'WM_SysCommand';
                WM_SysDeadChar:
                  My_String := 'WM_SysDeadChar';
                WM_SysKeyDown:
                  My_String := 'WM_SysKeyDown';
                WM_SysKeyUp:
                  My_String := 'WM_SysKeyUp';
                WM_TimeChange:
                  My_String := 'WM_TimeChange';
                WM_Timer:
                  My_String := 'WM_Timer';
                WM_Undo:
                  My_String := 'WM_Undo';
                WM_User:
                  My_String := 'WM_User';
                WM_VKeyToItem:
                  My_String := 'WM_VKeyToItem';
                WM_VScroll:
                  My_String := 'WM_VScroll';
                WM_VScrollClipBoard:
                  My_String := 'WM_VScrollClipBoard';
                WM_WindowPosChanged:
                  My_String := 'WM_WindowPosChanged';
                WM_WindowPosChanging:
                  My_String := 'WM_WindowPosChanging';
                WM_WinIniChange:
                  My_String := 'WM_WinIniChange';
                else
                  Begin
                   {$IfDef SpeedPascal}
                    My_String := 'Unknown message = ' + ToStr( The_Message );
                   {$Else}
                    Str( The_Message, My_String );
                    My_String := 'Unknown message = ' + My_String;
                   {$EndIf}
                  End;
              End {case};
              TWriteLn( Trace_File, Title + ': ' + My_String + ' starting' );
             {$EndIf} {Trace}
              My_Error_Code := DefWindowProc( Window_Handle, The_Message, W_Param, I_Param );
             { Set the return code }
              My_Window_Function := My_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': ' + My_String + ' finished, result is', My_Error_Code );
             {$EndIf}
            End;
        End; {Case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Win}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  DIVE buffer thread.

    This thread handles the creation and
    accessing of the DIVE window.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function DIVE_Buffer_Thread( P: Pointer ): LongInt; Far;
     {$IfDef ThreadTrace}
      Var
        Trace_File: Trace_File_Type;
     {$EndIf}

     {$IfDef Linux}
     (* This sub-procedure handles the X-Window code *)
      Procedure Window_Handler;
        Const
          Title = 'DIVE_Buffer_Thread.Window_Handler';
        Var
          New_Event: TXEvent;
          My_Black,
          My_White,
          My_Result,
          Use_Width,
          Use_Height,
          Pixel_Bits,
          Pixel_Bytes,
          My_Input_Type,
          My_Attribute_Mask: LongInt;
          My_ColorMap: TColorMap;
          Use_Color,
          Close_Color: TXColor;
          My_Window_Attributes: XSetWindowAttributes;
          My_Window_Hints: PXSizeHints;
        Begin
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' starting' );
          TWriteLn( Trace_File, Title + ': X-Window Information' );
          TWriteLnInt( Trace_File, Title + ':   Width = ', DIVE_Width );
          TWriteLnInt( Trace_File, Title + ':   Height = ', DIVE_Height );
          TWriteLnInt( Trace_File, Title + ':   Pixel Depth = ', DIVE_Pixel_Depth );
         {$EndIf}
         { Make sure the X-Display is working }
          If The_X_Display <> Nil
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ':   The screen width is', X_Screen_Width );
                TWriteLnInt( Trace_File, Title + ':   The screen height is', X_Screen_Height );
               {$EndIf}
               { Get the default color map }
                My_ColorMap := DefaultColormap( The_X_Display, The_X_Screen );
               { Find out the black color }
                My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'Black' + #0, Use_Color, Close_Color );
                My_Black := Use_Color.Pixel;
               { Find out the white color }
                My_Result := XAllocNamedColor( The_X_Display, My_ColorMap, 'White' + #0, Use_Color, Close_Color );
                My_White := Use_Color.Pixel;
               { Calculate the needed size for the window }
                Use_Width := X_Screen_Width;
                Use_Height := X_Screen_Height;
               { Set up the input types }
                My_Input_Type := ExposureMask or KeyPressMask or KeyReleaseMask or KeymapStateMask or
                                 ButtonPressMask or ButtonReleaseMask or PointerMotionMask or ButtonMotionMask or
                                 StructureNotifyMask or ColormapChangeMask or EnterWindowMask or
                                 LeaveWindowMask or FocusChangeMask or StructureNotifyMask;
               { Create a window }
                FillChar( My_Window_Attributes, SizeOf( My_Window_Attributes ), #0 );
                My_Window_Attributes.Background_Pixel := My_White;
                My_Window_Attributes.Event_Mask := My_Input_Type;
                My_Window_Attributes.Bit_Gravity := StaticGravity;
                My_Attribute_Mask := CWBackPixel or CWEventMask or CWBitGravity;
                DIVE_Window_Handle := XCreateWindow( The_X_Display, RootWindow( The_X_Display, The_X_Screen ),
                                                     0, 0, Use_Width, Use_Height, 0, CopyFromParent,
                                                     InputOutput, XDefaultVisual( The_X_Display, The_X_Screen ),
                                                     My_Attribute_Mask, @My_Window_Attributes );
               { Set the window name }
                My_Result := XStoreName( The_X_Display, Dive_Window_Handle, @Window_Title [ 1 ] );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XStoreName error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XStoreName error', 1 );
                     {$EndIf}
                    End;
               { Specify the minimum requested size for our window }
                My_Window_Hints := XAllocSizeHints;
                If My_Window_Hints <> Nil
                  then
                    Begin
                     { Specify which values we are requesting }
                      My_Window_Hints^.flags := PMinSize;
                     { Specify which minimum sizes we're requesting }
                      My_Window_Hints^.Min_Width := DIVE_Width;
                      My_Window_Hints^.Min_Height := DIVE_Height;
                     { pass the hints to the window manager }
                      XSetWMNormalHints( The_X_Display, DIVE_Window_Handle, My_Window_Hints );
                      My_Result := XFree( My_Window_Hints );
                      If My_Result = 0
                        then
                          Begin
                           {$IfDef ThreadTrace}
                            TWriteLn( Trace_File, Title + ': XFree error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': XFree error', 1 );
                           {$EndIf}
                          End;
                    End
                  else
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XAllocSizeHints error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XAllocSizeHints error', 1 );
                     {$EndIf}
                    End;
               { Clear the window }
                My_Result := XClearWindow( The_X_Display, Dive_Window_Handle );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XClearWindow error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XClearWindow error', 1 );
                     {$EndIf}
                    End;
               { Set the window manager to override the close button for our window }
                WM_Delete_Window := XInternAtom( The_X_Display, 'WM_DELETE_WINDOW', False );
                My_Result := XSetWmProtocols( The_X_Display, DIVE_Window_Handle, @WM_Delete_Window, 1 );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XSetWMProtocols error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XSetWmProtocols error', 1 );
                     {$EndIf}
                    End;
               { Show the window }
                My_Result := XMapRaised( The_X_Display, Dive_Window_Handle );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XMapRaised error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XMapRaised error', 1 );
                     {$EndIf}
                    End;
               { Set up the Image }
                Pixel_Bits := 32;
                Pixel_Bytes := Pixel_Bits div 8;
                My_Image_Buffer_Size := DIVE_Width * DIVE_Height * Pixel_Bytes;
                If Screen_Buffer <> Nil
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': Screen_Buffer is already allocated!' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Screen_Buffer already allocated', Invalid_Pointer );
                     {$EndIf}
                      RunError( Invalid_Pointer );
                    End;
               { Allocate memory for the image }
                GetMem_Lock( Screen_Buffer, My_Image_Buffer_Size );
                If Screen_Buffer = Nil
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': Screen_Buffer allocation error!' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': GetMem( Screen_Buffer )', Out_Of_Memory );
                     {$EndIf}
                      RunError( Out_Of_Memory );
                    End;
                FillChar( Screen_Buffer^, My_Image_Buffer_Size, #0 );
               { Create the image }
                My_Image := XCreateImage( The_X_Display, XDefaultVisual( The_X_Display, The_X_Screen ),
                                          XDefaultDepth( The_X_Display, The_X_Screen ), ZPixmap, 0,
                                          Screen_Buffer, DIVE_Width, DIVE_Height, Pixel_Bits, 0 );
               { Signal back to the calling program that the X window is ready }
                My_Result := Post_Signal_Semaphore( DIVE_Ready );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                    End;
               { Set the semaphore to remind the system that the screen is started }
                My_Result := Post_Signal_Semaphore( Screen_Started );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( Screen_Started ) error', My_Result );
                     {$EndIf}
                    End;
                XFlush( The_X_Display );
               { Do the event loop }
                Repeat
                 { We get the next event from the X-Window system }
                  XNextEvent( The_X_Display, New_Event );
                 { Here we process the event }
                  My_Result := My_Event_Handler( New_Event );
                 { Check and see if it's time to leave }
                  My_Result := Check_Signal_Semaphore( Time_To_Leave );
                Until ( My_Result = 0 );
               {$IfDef ThreadTrace}
                TWriteLn( Trace_File, Title + ' --- Out of Input loop' );
               {$EndIf}
               { Signal that the system is no longer running }
                My_Result := Reset_Signal_Semaphore( DIVE_Running );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Running ) error', My_Result );
                     {$EndIf}
                    End;
               { Reset the signaling semaphore }
                My_Result := Reset_Signal_Semaphore( DIVE_Ready );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                    End;
               { Destroy the window }
                My_Result := XDestroyWindow( The_X_Display, Dive_Window_Handle );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XDestroyWindow error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': XDestroyWindow error', 1 );
                     {$EndIf}
                    End;
                DIVE_Window_Handle := 0;
               { Lock the screen so we have no mishaps }
                My_Result := Screen^.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Reserve_Fast error', My_Result );
                     {$EndIf}
                    End
                  else
                    Begin
                     { Here we'll dispose of the image memory OURSELVES }
                      FreeMem_Lock( Screen_Buffer, My_Image_Buffer_Size );
                      Screen_Buffer := Nil;
                      My_Image_Buffer_Size := 0;
                      Window_Width := 0;
                      Window_Height := 0;
                     { Then let the X Server do the rest }
                      My_Image^.Data := Nil;
                      My_Result := XDestroyImage( My_Image );
                      If My_Result = 0
                        then
                          Begin
                           {$IfDef ThreadTrace}
                            TWriteLn( Trace_File, Title + ': XDestroyImage error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': XDestroyImage error', 1 );
                           {$EndIf}
                          End;
                      My_Image := Nil;
                     { And release the screen }
                      My_Result := Screen^.Release_Fast;
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef ThreadTrace}
                            TWriteLnInt( Trace_File, Title + ': Screen.Release error', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': Screen.Release error', My_Result );
                           {$EndIf}
                          End;
                    End;
               { We have to flush the system here or the window will stay on the screen until the program ends }
                My_Result := XFlush( The_X_Display );
                If My_Result = 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLn( Trace_File, Title + ': XFlush error' );
                     {$EndIf}
                    End;
               { Reset the signal just in case we come back around }
                My_Result := Reset_Signal_Semaphore( Time_To_Leave );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': Reset_Signal_Semaphore( Time_To_Leave ) error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
               {$IfDef ThreadTrace}
                TWriteLn( Trace_File, Title + ': --- The_X_Display is Nil!' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': The_X_Display is Invalid', Invalid_Pointer );
               {$EndIf}
              End;
          My_Result := 0;
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {Lnx}

     {$IfDef OS2}
     (* This sub-procedure handles the OS/2 code *)
      Procedure Window_Handler;
        Const
          Title = 'DIVE_Buffer_Thread.Window_Handler';
        Var
          My_Result: LongInt;
          Window_Settings: LongInt;
          Message_Queue: QMSG;
          Handle_Message_Queue: HMQ;
          Okay: Boolean;
        Begin
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' starting' );
          TWriteLn( Trace_File, Title + ': DIVE Information' );
          TWriteLnInt( Trace_File, Title + ':   Width = ', DIVE_Width );
          TWriteLnInt( Trace_File, Title + ':   Height = ', DIVE_Height );
          TWriteLnInt( Trace_File, Title + ':   Pixel Depth = ', DIVE_Pixel_Depth );
         {$EndIf} {ThreadTrace}
         { Set up the Window base handler for this routine }
          Window_Base_Handle := WinInitialize( 0 );
          Okay := Window_Base_Handle <> 0;
          If Okay
            then
              Begin
               { Create a message queue for our new DIVE window }
                Handle_Message_Queue := WinCreateMsgQueue( Window_Base_Handle, 30 );
                If Handle_Message_Queue <> 0
                  then
                    Begin
                     { Register the DIVE window class }
                      If WinRegisterClass( Window_Base_Handle,
                                          {$IfDef VirtualPascal}
                                           @Window_Name[ 1 ], My_Window_Function, 0, SizeOf( ULong ) )
                                          {$Else}
                                          {$IfDef FreePascal}
                                           @Window_Name[ 1 ], OverRide_WinFunction( @My_Window_Function ), 0,
                                           SizeOf( ULong ) )
                                          {$Else}
                                           Window_Name, @My_Window_Function, 0, SizeOf( ULong ) )
                                          {$EndIf} {FP}
                                          {$EndIf} {VP}
                        then
                          Begin
                           { Set up the settings for the DIVE window }
                            Window_Settings := FCF_Tasklist or FCF_SysMenu or FCF_TitleBar or
                                               FCF_DlgBorder or FCF_ShellPosition;
                           { Create the DIVE window }
                            DIVE_Window_Handle := WinCreateStdWindow( HWND_Desktop, WS_Animate or WS_Maximized,
                                                                     {$IfDef VirtualPascal}
                                                                      Window_Settings, @Window_Name[ 1 ],
                                                                      @Window_Title[ 1 ], WS_SyncPaint, 0,
                                                                      ID_MainWnd, @Client_Window_Handle );
                                                                     {$Else}
                                                                     {$IfDef FreePascal}
                                                                      @Window_Settings, @Window_Name[ 1 ],
                                                                      @Window_Title[ 1 ], WS_SyncPaint, 0,
                                                                      ID_MainWnd, @Client_Window_Handle );
                                                                     {$Else}
                                                                      Window_Settings, Window_Name,
                                                                      Window_Title, WS_SyncPaint, 0,
                                                                      ID_MainWnd, Client_Window_Handle );
                                                                     {$EndIf} {FP}
                                                                     {$EndIf} {VP}
                            If DIVE_Window_Handle <> 0
                              then
                                Begin
                                 { Signal back to the calling program that the DIVE window is ready }
                                  My_Result := Post_Signal_Semaphore( DIVE_Ready );
                                  If My_Result <> 0
                                    then
                                      Begin
                                       {$IfDef ThreadTrace}
                                        TWriteLnInt( Trace_File, Title +
                                                     ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Error_Dialog( 'ScrnBuf8.' + Title +
                                                      ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                                       {$EndIf}
                                        Okay := False;
                                      End;
                                 { Turn on visible region notification. }
                                  If not WinSetVisibleRegionNotify( Client_Window_Handle, True )
                                    then
                                      Begin
                                        My_Result := WinGetLastError( HWND_Desktop );
                                       {$IfDef ThreadTrace}
                                        TWriteLnInt( Trace_File, Title + ': WinSetVisibleRegionNotify error', My_Result );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Error_Dialog( 'ScrnBuf8.' + Title + ': WinSetVisibleRegionNotify error', My_Result );
                                       {$EndIf}
                                        Okay := False;
                                      End;
                                 { Set the window position }
                                  If not WinSetWindowPos( DIVE_Window_Handle, HWND_Top, 10, 10, Window_Width, Window_Height,
                                                          SWP_Size or SWP_Activate or SWP_Show or SWP_Maximize )
                                    then
                                      Begin
                                        My_Result := WinGetLastError( HWND_Desktop );
                                       {$IfDef ThreadTrace}
                                        TWriteLnInt( Trace_File, Title + ': WinSetWindowPos error', My_Result );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Error_Dialog( 'ScrnBuf8.' + Title + ': WinSetWindowPos error', My_Result );
                                       {$EndIf}
                                        Okay := False;
                                      End;
                                 { Okay, now that we're ready, show DIVE to the world }
                                  Foreground := WinSetActiveWindow( HWND_Desktop, DIVE_Window_Handle );
                                 {$IfDef ThreadTrace}
                                  TWriteLn( Trace_File, Title + ': - starting message dispatch' );
                                 {$EndIf}
                                 { Repeat the message dispatching }
                                  While WinGetMsg( Window_Base_Handle, Message_Queue, 0, 0, 0 ) do
                                    WinDispatchMsg( Window_Base_Handle, Message_Queue );
                                 {$IfDef ThreadTrace}
                                  TWriteLn( Trace_File, Title + ': - finished message dispatch' );
                                 {$EndIf}
                                 { Reset the signaling semaphore }
                                  My_Result := Reset_Signal_Semaphore( DIVE_Ready );
                                 { Turn off the visible region notification }
                                  If not WinSetVisibleRegionNotify( Client_Window_Handle, False )
                                    then
                                      Begin
                                        My_Result := WinGetLastError( HWND_Desktop );
                                       {$IfDef ThreadTrace}
                                        TWriteLnInt( Trace_File, Title + ': WinSetVisibleRegionNotify error', My_Result );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Error_Dialog( 'ScrnBuf8.' + Title + ': WinSetVisibleRegionNotify error', My_Result );
                                       {$EndIf}
                                        Okay := False;
                                      End;
                                 { Destroy the DIVE window }
                                  If not WinDestroyWindow( DIVE_Window_Handle )
                                    then
                                      Begin
                                        My_Result := WinGetLastError( HWND_Desktop );
                                       {$IfDef ThreadTrace}
                                        TWriteLnInt( Trace_File, Title + ': WinDestroyWindow error', My_Result );
                                       {$EndIf}
                                       {$IfDef ErrorDialog}
                                        Error_Dialog( 'ScrnBuf8.' + Title + ': WinDestroyWindow error', My_Result );
                                       {$EndIf}
                                        Okay := False;
                                      End;
                                End
                              else
                                Begin
                                  My_Result := WinGetLastError( HWND_Desktop );
                                 {$IfDef ThreadTrace}
                                  TWriteLnInt( Trace_File, Title + ': WinCreateStdWindow error', My_Result );
                                 {$EndIf}
                                 {$IfDef ErrorDialog}
                                  Error_Dialog( 'ScrnBuf8.' + Title + ': WinCreateStdWindow error', My_Result );
                                 {$EndIf}
                                  Okay := False;
                                End;
                          End
                        else
                          Begin
                            My_Result := WinGetLastError( HWND_Desktop );
                           {$IfDef ThreadTrace}
                            TWriteLnInt( Trace_File, Title + ': WinRegisterClass error', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': WinRegisterClass error', My_Result );
                           {$EndIf}
                            Okay := False;
                          End;
                     { Destory the DIVE window message queue }
                      If not WinDestroyMsgQueue( Handle_Message_Queue )
                        then
                          Begin
                            My_Result := WinGetLastError( HWND_Desktop );
                           {$IfDef ThreadTrace}
                            TWriteLnInt( Trace_File, Title + ': WinDestroyMsgQueue error', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'ScrnBuf8.' + Title + ': WinDestroyMsgQueue error', My_Result );
                           {$EndIf}
                          End;
                    End
                  else
                    Begin
                      My_Result := WinGetLastError( HWND_Desktop );
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': WinCreateMsgQueue error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': WinCreateMsgQueue error', My_Result );
                     {$EndIf}
                    End;
               { Terminate the base window handle for this routine }
                Okay := WinTerminate( Window_Base_Handle );
                If not Okay
                  then
                    Begin
                      My_Result := WinGetLastError( HWND_Desktop );
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': WinTerminate error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title + ': WinTerminate error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
                My_Result := WinGetLastError( HWND_Desktop );
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': WinInitialize error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': WinInitialize error', My_Result );
               {$EndIf}
              End;
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {OS/2}

     {$IfDef WindowsAll}
     (* This sub-procedure handles the windows code *)
      Procedure Window_Handler;
        Const
          Title = 'DIVE_Buffer_Thread.Window_Handler';
        Var
          My_Result,
          Screen_Width,
          Screen_Height,
          My_Window_Class_Handle: LongInt;
          Window_Settings: LongWord;
         {$IfDef VirtualPascal}
          Message_Queue: TMSG;
          My_Window_Class: TWndClass;
          Class_Name: String;
          Base_Handle: LongInt;
         {$Else}
          Message_Queue: MSG;
          My_Window_Class: WndClass;
         {$IfDef SpeedPascal}
          Class_Name: CString;
         {$EndIf} {SP}
         {$IfDef FreePascal}
          Base_Handle: LongInt;
          Class_Name: String;
         {$EndIf} {FP}
         {$IfDef Delphi}
          Base_Handle: LongInt;
          Class_Name: String;
         {$EndIf} {D}
         {$EndIf} {VP}
          Value: Bool;
        Begin
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' starting' );
          TWriteLn( Trace_File, Title + ': Window information' );
          TWriteLnInt( Trace_File, Title + ':  Width =', DIVE_Width );
          TWriteLnInt( Trace_File, Title + ':  Height =', DIVE_Height );
          TWriteLnInt( Trace_File, Title + ':  Pixel Depth =', DIVE_Pixel_Depth );
         {$EndIf}
         { Create the window class }
         {$IfDef SpeedPascal}
          Class_Name := Window_Name;
         {$Else}
          Class_Name := Window_Name + #0;
         {$EndIf} {SP}
          With My_Window_Class do
            Begin
              cbClsExtra := 0;
              CbWndExtra := 0;
              hbrBackground := GetStockObject( Black_Brush );
              hCursor := LoadCursor( 0, IDC_Arrow );
              hIcon := 0;
             {$IfDef SpeedPascal}
              hInstance := DllModule;
              lpszClassName := @Class_Name;
             {$Else}
             {$IfDef Delphi}
              hInstance := System.MainInstance;
             {$Else}
              hInstance := System.HInstance;
             {$EndIf} {D}
              lpszClassName := @Class_Name[ 1 ];
             {$EndIf} {SP}
              lpfnWndProc := @My_Window_Function;
              lpszMenuName := Nil;
              Style := Cs_hRedraw or Cs_vRedraw or Cs_OwnDC;
            End;
         { Register the graphic window class }
          My_Window_Class_Handle := RegisterClass( My_Window_Class );
          If My_Window_Class_Handle = 0
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': RegisterClass error ', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': RegisterClass error', My_Result );
               {$EndIf}
                RunError( My_Result );
              End;
         {$IfDef ThreadTrace}
          TWriteLnInt( Trace_File, Title + ': RegisterClass result is', My_Window_Class_Handle );
         {$EndIf}
         { Set up the settings for the graphic window }
          If Use_DirectDraw
            then
              Window_Settings := LongWord( Ws_PopUp or Ws_ClipChildren or Ws_ClipSiblings or Ws_Maximize )
            else
              Window_Settings := LongWord( Ws_SysMenu or Ws_DlgFrame or Ws_Caption or
                                           Ws_ClipChildren or Ws_ClipSiblings or Ws_Maximize );
         { Create the graphic window }
          Screen_Width := GetSystemMetrics( SM_CXScreen );
          Screen_Height := GetSystemMetrics( SM_CYScreen );
         {$IfDef SpeedPascal}
          If DirectDraw_FullScreen
            then
              DIVE_Window_Handle := CreateWindowEx( Ws_Ex_TopMost, Class_Name, Window_Title, Window_Settings,
                                                    0, 0, Screen_Width, Screen_Height, 0, 0, DllModule, Nil )
            else
              DIVE_Window_Handle := CreateWindow( Class_Name, Window_Title, Window_Settings, 0, 0,
                                                  Screen_Width, Screen_Height, 0, 0, DllModule, Nil );
         {$Else}
         {$IfDef Delphi}
          Base_Handle := System.MainInstance;
         {$Else}
          Base_Handle := System.HInstance;
         {$EndIf} {D}
          If DirectDraw_FullScreen
            then
              DIVE_Window_Handle := CreateWindowEx( WS_Ex_TopMost, @Class_Name[ 1 ], @Window_Title[ 1 ], Window_Settings,
                                                    0, 0, Screen_Width, Screen_Height, 0, 0, Base_Handle, Nil )
            else
              DIVE_Window_Handle := CreateWindow( @Class_Name[ 1 ], @Window_Title[ 1 ], Window_Settings,
                                                  0, 0, Screen_Width, Screen_Height, 0, 0, Base_Handle, Nil );
         {$EndIf} {SP}
          If Dive_Window_Handle = 0
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': CreateWindow error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': CreateWindow error', My_Result );
               {$EndIf}
                RunError( My_Result );
              End;
         {$IfDef ThreadTrace}
          TWriteLnInt( Trace_File, Title + ': CreateWindow result is', DIVE_Window_Handle );
         {$EndIf}
          My_Result := Start_Primary_Sound_Buffer( DIVE_Window_Handle );
          If My_Result <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': Start_Primary_Sound_Buffer error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': Start_Primary_Sound_Buffer error', My_Result );
               {$EndIf}
              End;
         { Set the window position }
          If not SetWindowPos( DIVE_Window_Handle, HWND_Top, 10, 10, Window_Width, Window_Height, 0 )
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': SetWindowPos error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': SetWindowPos error', My_Result );
               {$EndIf}
                RunError( My_Result );
              End;
         {$IfDef ThreadTrace}
          TWriteLnInt( Trace_File, Title + ': SetWindowPos result is', GetLastError );
         {$EndIf}
         { Okay, now that we're ready, show window to the world }
          Foreground := not ShowWindow( DIVE_Window_Handle, Sw_ShowDefault );
         {$IfDef ThreadTrace}
          TWriteLnBoolean( Trace_File, Title + ': ShowWindow result is', ForeGround );
         {$EndIf}
          If not UpdateWindow( DIVE_Window_Handle )
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': UpdateWindow( DIVE_Window_Handle ) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': UpdateWindow( DIVE_Window_Handle ) error', My_Result );
               {$EndIf}
              End;
         { Signal back to the calling program that the graphic window is ready }
          My_Result := Post_Signal_Semaphore( DIVE_Ready );
          If My_Result <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( DIVE_Ready ) error', My_Result );
               {$EndIf}
              End;
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ': --- Message dispatch starting' );
         {$EndIf}
         { Repeat the message dispatching }
          My_Result := 0;
          While My_Result = 0 do
            Begin
              Value := GetMessage( Message_Queue, DIVE_Window_Handle, 0, 0 );
              If LongInt( Value ) = -1 { The signal that it's time to quit or error occured }
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef ThreadTrace}
                    TWriteLnInt( Trace_File, Title + ': GetMessage error or quit signal ', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                    If not TranslateMessage( Message_Queue )
                      then
                        Begin
                          My_Result := GetLastError;
                         {$IfDef ThreadTrace}
                          TWriteLnInt( Trace_File, Title + ': TranslateMessage( Message_Queue ) error', My_Result );
                         {$EndIf}
                        End;
                     My_Result := DispatchMessage( Message_Queue );
                  End;
            End;
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ': --- Message dispatch finished' );
         {$EndIf}
         { Reset the signaling semaphore }
          My_Result := Reset_Signal_Semaphore( DIVE_Ready );
          If My_Result <> 0
            then
              Begin
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Ready ) error', My_Result );
               {$EndIf}
               { Minor error, nothing to worry about }
                My_Result := 0;
              End;
         { Destroy the graphic window }
          If not DestroyWindow( DIVE_Window_Handle )
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': DestroyWindow( DIVE_Window_Handle ) error', My_Result );
               {$EndIf}
               { Minor error, nothing to worry about }
                My_Result := 0;
              End;
         { Unregister the window class }
         {$IfDef SpeedPascal}
          If not UnRegisterClass( Class_Name, 0 )
         {$Else}
          If not UnRegisterClass( My_Window_Class.lpszClassName, 0 )
         {$EndIf}
            then
              Begin
                My_Result := GetLastError;
               {$IfDef ThreadTrace}
                TWriteLnInt( Trace_File, Title + ': UnRegisterClass error ', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ScrnBuf8.' + Title + ': UnRegisterClass error', My_Result );
               {$EndIf}
              End;
         {$IfDef ThreadTrace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {Win}

      Const
        Title = 'DIVE_Buffer_Thread';
      Var
        Tries,
        My_Result: LongInt;
      Begin
       { Register the thread name }
        My_Result := Register_Thread_Name( Title );
       {$IfDef ThreadTrace}
        TSetup( Trace_File, 'DiveBfTd.Txt', Title + ' starting' );
       {$EndIf}
       { Signal that this thread is fully operational }
        My_Result := Post_Signal_Semaphore( DIVE_Buffer_Thread_Started );
        If My_Result <> 0
          then
            Begin
             {$IfDef ThreadTrace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( DIVE_Buffer_Thread_Started ) error', My_Result );
             {$EndIf}
            End;
        My_Result := 0;
        Repeat
         { Wait until permission is given to try the DIVE system }
          Tries := Maximum_Tries;
          Repeat
           {$IfDef ThreadTrace}
            TWriteLnInt( Trace_File, Title + ': --- Wait loop attempt', Tries );
           {$EndIf}
            My_Result := Wait_Signal_Semaphore( DIVE_Thread_Status );
            If My_Result = 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLn( Trace_File, Title + ': --- Wait responding to supervisor' );
                 {$EndIf}
                  My_Result := Check_Signal_Semaphore( Program_Ending );
                  If My_Result = 0
                    then
                      Begin
                       {$IfDef ThreadTrace}
                        TWriteLn( Trace_File, Title + ': Program_Ending is set, taking emergency exit' );
                       {$EndIf}
                        My_Result := Post_Signal_Semaphore( DIVE_Thread_Finished );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef ThreadTrace}
                              TWriteLnInt( Trace_File, Title +
                                           ': Post_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'ScrnBuf8.' + Title +
                                            ': Post_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                             {$EndIf}
                            End;
                       {$IfDef ThreadTrace}
                        TDone( Trace_File, Title + ' exiting' );
                       {$EndIf}
                        DIVE_Buffer_Thread := Signaled_To_Exit;
                        Exit;
                      End;
                  My_Result := Reset_Signal_Semaphore( DIVE_Thread_Status );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'ScrnBuf8.' + Title +
                                      ': Rest_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
                       {$EndIf}
                      End;
                End
              else
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( Trace_File, Title + ': --- Wait_Signal_Semaphore returned...', My_Result );
                 {$EndIf}
                End;
            Dec( Tries );
            My_Result := Check_Signal_Semaphore( Go_DIVE_Thread );
          Until ( Tries < 0 ) or ( My_Result = 0 );
         {$IfDef ThreadTrace}
          If My_Result = 0
            then
              TWriteLn( Trace_File, Title + ': --- Permission received' );
          If Tries < 0
            then
              TWriteLn( Trace_File, Title + ': --- Loop timeout' );
         {$EndIf}
          If Use_DIVE and ( My_Result = 0 )
            then
              Begin
               { Set up the DIVE thread semaphore }
                My_Result := Reset_Signal_Semaphore( DIVE_Thread_Finished );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title +
                                    ': Reset_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                     {$EndIf}
                    End;
               { Deal with the window }
                Window_Handler;
               { Signal end of thread }
                My_Result := Post_Signal_Semaphore( DIVE_Thread_Finished );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef ThreadTrace}
                      TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'ScrnBuf8.' + Title +
                                    ': Post_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                     {$EndIf}
                      DIVE_Buffer_Thread := My_Result;
                      Exit;
                    End;
               {$IfDef ThreadTrace}
                TWriteLn( Trace_File, Title + ': --- Window code finished' );
               {$EndIf}
              End;
        Until My_Result <> 0;
       { Set the return code }
        DIVE_Buffer_Thread := My_Result;
       {$IfDef ThreadTrace}
        TWriteLnInt( Trace_File, Title + ' will return', My_Result );
       {$EndIf}
       { Set the semaphore just in case }
        My_Result := Post_Signal_Semaphore( DIVE_Thread_Finished );
       {$IfDef ThreadTrace}
        TDoneInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Video buffer thread.

    This session thread takes care of
    the task of notifying the session
    when it is being moved in and out of
    the foreground under full screen
    mode.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Video_Buffer_Thread( P: Pointer ): LongInt; Far;
      Const
        Title = 'Video_Buffer_Thread';
      Var
        Tries,
        My_Result: LongInt;
        Event_Type: Word;
       {$IfDef ThreadTrace}
        Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
       { Register a thread name for debugging purposes }
        My_Result := Register_Thread_Name( Title );
       {$IfDef ThreadTrace}
        TSetup( Trace_File, 'VidBufTd.Txt', Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
        Repeat
          My_Result := VioSavReDrawWait( Restore_Method, Event_Type, 0 );
         {$IfDef ThreadTrace}
          TWriteLnInt( Trace_File, Title + ': VioSavReDrawWait returned with', My_Result );
         {$EndIf}
          If My_Result = 0
            then
              Case Event_Type of
                0: { Save video screen }
                  Begin
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + ': - Starting video save' );
                   {$EndIf}
                    ForeGround := False;
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + ': - Finished video save' );
                   {$EndIf}
                  End;
                1: { Restore video screen }
                  Begin
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + '- Starting video restore' );
                   {$EndIf}
                   { Set the video mode to textmode temporarily }
                    Tries := Maximum_Tries;
                    Repeat
                      My_Result := VioSetMode( VioModeInfo( Last_Mode ), 0 );
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                   {$IfDef ThreadTrace}
                    TWriteLnInt( Trace_File, Title + ': VioSetMode returned with', My_Result );
                   {$EndIf}
                    If Graphic_Mode
                      then
                        Begin
                         { Set the video mode to graphic mode }
                          If My_Result = 0
                            then
                              Begin
                                Tries := Maximum_Tries;
                                Repeat
                                  My_Result := VioSetMode( VioModeInfo( Current_Mode ), 0 );
                                  Dec( Tries );
                                Until ( Tries < 0 ) or ( My_Result = 0 );
                               {$IfDef ThreadTrace}
                                TWriteLnInt( Trace_File, Title + ': VioSetMode returned with', My_Result );
                               {$EndIf}
                              End;
                         { Restore the palette }
                          If ( My_Result = 0 ) and Use_Palette
                            then
                              My_Result := Set_Color_Registers( 17 );
                         { Restore the screen }
                          If ( My_Result = 0 ) and ( Real_Screen[ 0 ] <> Nil ) and ( Screen_Buffer <> Nil )
                            then
                              Begin
                                My_Result := Screen^.Reserve_Fast;
                                If My_Result = 0
                                  then
                                    Begin
                                      Do_Screen( Screen_Buffer^, Screen_Buffer_Size, Screen_Window_Size );
                                      My_Result := Screen^.Release_Fast;
                                     {$IfDef ThreadTrace}
                                      If My_Result <> 0
                                        then
                                          TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                                     {$EndIf}
                                    End
                                  else
                                    Begin
                                     {$IfDef ThreadTrace}
                                      TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                                     {$EndIf}
                                     { Keep right on going }
                                    End;
                                My_Result := 0;
                              End;
                        End;
                    ForeGround := True;
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + '- Finished video restore' );
                   {$EndIf}
                  End;
                else
                  My_Result := Invalid_Result;
              End;
        Until My_Result <> 0;
       {$Else}
        My_Result := Unavailable;
       {$EndIf} {OS/2}

       { Set the return code }
        Video_Buffer_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Pop up buffer thread.

    This session thread takes care of
    the task of notifying the session
    when it is being moved in and out
    of the foreground.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Pop_Up_Buffer_Thread( P: Pointer ): LongInt; Far;
      Const
        Title = 'Pop_Up_Buffer_Thread';
      Var
        Tries,
        My_Result: LongInt;
        Event_Type: Word;
       {$IfDef ThreadTrace}
        Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
       { Register the thread name for debugging purposes }
        My_Result := Register_Thread_Name( Title );
       {$IfDef ThreadTrace}
        TSetup( Trace_File, 'PopBfTd.Txt', Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
        Repeat
          My_Result := VioModeWait( 0, Event_Type, 0 );
         {$IfDef ThreadTrace}
          TWriteLnInt( Trace_File, Title + ': VioModeWait returned with', My_Result );
         {$EndIf}
          If My_Result = 0
            then
              Case Event_Type of
                0: { Restore video screen }
                  Begin
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + '- Starting video restore' );
                   {$EndIf}
                   { Set the video mode to textmode temporarily }
                    Tries := Maximum_Tries;
                    Repeat
                      If ApplicationType <> 1
                        then
                          My_Result := VioSetMode( VioModeInfo( Last_Mode ), 0 )
                        else
                          My_Result := 0;
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                   {$IfDef ThreadTrace}
                    TWriteLnInt( Trace_File, Title + ': VioSetMode returned with', My_Result );
                   {$EndIf}
                    If Graphic_Mode
                      then
                        Begin
                         { Set the video mode to graphic mode }
                          If My_Result = 0
                            then
                              Begin
                                Tries := Maximum_Tries;
                                Repeat
                                  If ApplicationType <> 1
                                    then
                                      My_Result := VioSetMode( VioModeInfo( Current_Mode ), 0 )
                                    else
                                      My_Result := 0;
                                  Dec( Tries );
                                Until ( Tries < 0 ) or ( My_Result = 0 );
                               {$IfDef ThreadTrace}
                                TWriteLnInt( Trace_File, Title + ': VioSetMode returned with', My_Result );
                               {$EndIf}
                              End;
                         { Restore the palette }
                          If ( My_Result = 0 ) and Use_Palette
                            then
                              My_Result := Set_Color_Registers( 17 );
                         { Restore the screen }
                          If ( My_Result = 0 ) and ( Real_Screen[ 0 ] <> Nil ) and ( Screen_Buffer <> Nil )
                            then
                              Begin
                                My_Result := Screen^.Reserve_Fast;
                                If My_Result = 0
                                  then
                                    Begin
                                      Do_Screen( Screen_Buffer^, Screen_Buffer_Size, Screen_Window_Size );
                                      My_Result := Screen^.Release_Fast;
                                     {$IfDef ThreadTrace}
                                      If My_Result <> 0
                                        then
                                          TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                                     {$EndIf}
                                    End
                                  else
                                    Begin
                                     {$IfDef ThreadTrace}
                                      TWriteLnInt( Trace_File, Title + ': Screen.Reserve_Fast error', My_Result );
                                     {$EndIf}
                                     { Keep right on going }
                                    End;
                                My_Result := 0;
                              End;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( Trace_File, Title + '- Finished video restore' );
                   {$EndIf}
                  End;
                else
                  My_Result := Invalid_Result;
              End; {case}
        Until My_Result <> 0;
       {$Else}
        My_Result := Unavailable;
       {$EndIf} {OS/2}

       { Set the result code }
        Pop_Up_Buffer_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit GUI.

    This procedure closes the GUI
    system.

***************************************)

    Procedure Exit_GUI;
      Var
        Tries,
        My_Result,
        Thread_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_GUI starting' );
       {$EndIf}

       { Politely signal close if not already finished }
       {$IfDef Linux}
        If DIVE_Window_Handle <> 0
          then
            Begin
              My_Result := Post_Signal_Semaphore( Time_To_Leave );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Exit_GUI: Post_Signal_Semaphore( Time_To_Leave ) result is', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {Lnx}

       {$IfDef OS2}
       {$IfDef FreePascal}
        WinPostMsg( DIVE_Window_Handle, WM_Close, Nil, Nil );
       {$Else}
        WinPostMsg( DIVE_Window_Handle, WM_Close, 0, 0 );
       {$EndIf} {FP}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        PostMessage( DIVE_Window_Handle, WM_Close, 0, 0 );
       {$EndIf} {Win}

       { First try to stop the supervisor politely }
        My_Result := Post_Signal_Semaphore( Supervisor_Stop );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Post_Signal_Semaphore( Supervisor_Stop ) error', My_Result );
             {$EndIf}
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Exit_GUI: --- Attempting wait loop for supervisor' );
             {$EndIf}
              Tries := 100;
              My_Result := Check_Signal_Semaphore( Supervisor_Stop );
              While ( My_Result = 0 ) and ( Tries > 0 ) do
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'Exit_GUI: --- Waiting countdown', Tries );
                 {$EndIf}

                 {$IfDef Linux}
                  My_Result := uSleep( 100 );
                 {$EndIf} {Lnx}

                 {$IfDef OS2}
                 {$IfDef FreePascal}
                  DosSleep( 100 );
                 {$Else}
                  My_Result := DosSleep( 100 );
                 {$EndIf} {FP}
                 {$EndIf} {OS/2}

                 {$IfDef WindowsAll}
                  Sleep( 100 );
                 {$EndIf} {Win}

                  Dec( Tries );
                  My_Result := Check_Signal_Semaphore( Supervisor_Stop );
                End;
             {$IfDef Trace}
              If Tries > 0
                then
                  TWriteLn( Trace_File, 'Exit_GUI: --- Waiting finished for supervisor' )
                else
                  TWriteLn( Trace_File, 'Exit_GUI: --- Wait timed out' );
             {$EndIf}
            End;
       { If that didn't work then force it to quit }
        My_Result := Check_Signal_Semaphore( Supervisor_Stop );
        If My_Result = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Exit_GUI: --- Waiting failed, Attempting thread slaying.' );
             {$EndIf}
              My_Result := Slay_Thread( DIVE_Supervisor_ID );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Slay_Thread( DIVE_Supervisor_ID ) result is', My_Result );
             {$EndIf}
            End;

       { This should already be done, but let's do it again }
        My_Result := Post_Signal_Semaphore( Program_Ending );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Post_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.Exit_GUI: Post_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
            End;
       { Let's release the DIVE thread }
        My_Result := Post_Signal_Semaphore( DIVE_Thread_Status );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Post_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.Exit_GUI: Post_Signal_Semaphore( DIVE_Thread_Status ) error', My_Result );
             {$EndIf}
            End;
       { Give threads time to respond }
        My_Result := Relinquish_Time;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Relinquish_Time error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.Exit_GUI: Relinquish_Time error', My_Result );
             {$EndIf}
            End;
       { Nothing to do but wait }
        My_Result := Wait_Thread_Done( Video_Buffer_Thread_ID, Thread_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: Wait_Thread_Done( Video_Buffer_Thread_ID ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.Exit_GUI: Wait_Thread_Done( Video_Buffer_Thread_ID ) error', My_Result );
             {$EndIf}
            End;

       {$IfDef Linux}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_GUI:  --- Waiting to leave window code' );
       {$EndIf}
        My_Result := Wait_Signal_Semaphore( DIVE_Thread_Finished );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Exit_GUI: Wait_Signal_Semaphore returned', My_Result );
       {$EndIf} {Trace}
       {$EndIf} {Lnx}

       { This shouldn't be necessary, but just in case }
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_GUI: -- Going to attempt to slay the thread' );
       {$EndIf}
        My_Result := Slay_Thread( Video_Buffer_Thread_ID );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Exit_GUI: Slay_Thread( Video_Buffer_Thread_ID ) result is', My_Result );
       {$EndIf}

       {$IfDef Linux}
        My_Result := End_Signal_Semaphore( Time_To_Leave );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: End_Signal_Semaphore( Time_To_Leave ) error', My_Result );
             {$EndIf}
            End;
        If ( Screen_Buffer <> Nil ) and ( My_Image_Buffer_Size > 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: --- Starting dispose of Screen_Buffer, Size is', My_Image_Buffer_Size );
             {$EndIf}
              FreeMem_Lock( Screen_Buffer, My_Image_Buffer_Size );
              Screen_Buffer := Nil;
              My_Image_Buffer_Size := 0;
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Exit_GUI: --- Disposal of Screen_Buffer finished' );
             {$EndIf}
            End;
        If DIVE_Buffer <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: --- Ready to dispose of DIVE_Buffer, Size is', Screen_Buffer_Size );
             {$EndIf}
              FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
              Screen_Buffer_Size := 0;
              DIVE_Buffer := Nil;
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Exit_GUI: --- Disposal of DIVE_Buffer finished' );
             {$EndIf}
           End;
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Exit_GUI: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Lnx}

       {$IfDef WindowsAll}
        If Screen_Buffer <> Nil
          then
            Begin
             { Lock the structure }
              My_Result := Screen^.Reserve_Fast;
              If My_Result = 0
                then
                  Begin
                   { Delete the handle }
                    If not DeleteObject( Bitmap_Handle )
                      then
                        Begin
                          My_Result := GetLastError;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, 'Exit_GUI: DeleteObject( Bitmap_Handle ) error', My_Result );
                         {$EndIf}
                        End;
                    Screen_Buffer := Nil;
                   { Release the structure }
                    My_Result := Screen^.Release_Fast;
                   {$IfDef Trace}
                    If My_Result <> 0
                      then
                        TWriteLnInt( Trace_File, 'Exit_GUI: Screen.Release_Fast error', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Exit_GUI: Screen.Reserve_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
        If DIVE_Buffer <> Nil
          then
            Begin
              FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
              DIVE_Buffer := Nil;
            End;
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_GUI finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit Console.

    This procedure takes closes the
    console system.

***************************************)

    Procedure Exit_Console;
      Const
        Title = 'Exit_Console';
      Var
        Tries,
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef OS2}
       { There are no provisions for asking these threads to end, we must kill both of them }
        My_Result := Slay_Thread( Video_Buffer_Thread_ID );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Slay_Thread( Video_Buffer_Thread_ID ) result is', My_Result );
       {$EndIf}
        My_Result := Slay_Thread( Pop_Up_Buffer_Thread_ID );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Slay_Thread( Pop_Up_Buffer_Thread_ID ) result is', My_Result );
       {$EndIf}
        If Graphic_Mode
          then
            Begin
              Tries := Maximum_Tries;
              Repeat
                My_Result := VioSetMode( VioModeInfo( Last_Mode ), 0 );
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VioSetMode result is', My_Result );
               {$EndIf}
                Dec( Tries );
              Until ( Tries < 0 ) or ( My_Result = 0 );
            End;
        If Screen_Buffer <> Nil
          then
            Begin
              My_Result := Screen^.Reserve_Fast;
              If My_Result = 0
                then
                  Begin
                    FreeMem_Lock( Screen_Buffer, Last_Screen_Buffer_Size );
                    Screen_Buffer := Nil;
                    My_Result := Screen^.Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Screen.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Screen.Reserve_Fast error', My_Result );
                   {$EndIf}
                  End
            End;
       {$EndIf} {OS/2}

       {$IfDef Trace}
        TWriteLn( Trace_file, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure takes control of the
    system in case an emergency exit is
    needed.  It simply restores the
    system to text mode for any error
    reporting routine.

***************************************)

    Procedure Exit_Procedure; Far;
      Const
        Title = 'Exit_Procedure';
      Var
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'ScrnBuf8.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Signal for the threads to finish }
        My_Result := Post_Signal_Semaphore( Program_Ending );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Samaphore( Program_Ending ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': Post_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
            End;
       { Depending on the mode, perform exit routines }
        If ApplicationType = 1
          then
            Exit_GUI
          else
            Exit_Console;
       { Dispose of the semaphores }
        My_Result := End_Signal_Semaphore( Go_Dive_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Go_Dive_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': End_Signal_Semaphore( Go_Dive_Thread ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( DIVE_Thread_Finished );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': End_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( DIVE_Ready );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( DIVE_Ready ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': End_Signal_Semaphore( DIVE_Ready ) error', My_Result );
             {$EndIf}
            End;
        My_Result := End_Signal_Semaphore( Program_Ending );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': End_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
            End;
       {$IfDef FreePascal}
        DIVE_Semaphore.Finish;
        My_Result := DIVE_Semaphore.Get_Error_Code;
       {$Else}
        My_Result := 0;
        DIVE_Semaphore.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DIVE_Semaphore.Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ScrnBuf8.' + Title + ': DIVE_Semaphore.Uninitialize error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'ScrnBuf8.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes all the
    variables & structures of this unit.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Set up the variables }
        DIVE_Width := 0;
        DIVE_Height := 0;
        Window_Width := 0;
        Window_Height := 0;
        DIVE_Pixel_Depth := 0;
        Window_Base_Handle := 0;
        Client_Window_Handle := 0;
        Video_Buffer_Thread_ID := Nil;
        Pop_Up_Buffer_Thread_ID := Nil;
        DIVE_Buffer := Nil;
        Old_Exit_Procedure := Nil;
        FillChar( Last_Mode, SizeOf( Last_Mode ), 0 );

       {$IfDef OS2}
        Old_Palette_Handle := 0;
        DIVE_Buffer_Number := 0;
        DIVE_Source_Format := 0;
        DIVE_Palette_Handle := 0;
        DIVE_Buffer_Scan_Lines := 0;
        DIVE_Handle_Device_Context := 0;
        DIVE_Buffer_Scan_Line_Bytes := 0;
        DIVE_Handle_Presentation_Space := 0;
        DIVE_Real_Buffer := Nil;
        FillChar( DIVE_Query, SizeOf( DIVE_Query ), 0 );
       {$EndIf}

       {$IfDef WindowsAll}
        Bitmap_Handle := 0;
        FillChar( Bitmap_Information, SizeOf( Bitmap_Information ), 0 );
       {$EndIf}

        My_Result := Start_Signal_Semaphore( Program_Ending, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; Start_Signal_Semaphore( Program_Ending ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       {$IfDef Linux}
        My_Image := Nil;
        My_Image_Buffer_Size := 0;
        My_Result := Start_Signal_Semaphore( Time_To_Leave, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore( Time_To_Leave ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; Start_Signal_Semaphore( Time_To_Leave ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        WM_Delete_Window := 1339;
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Lnx}

       { Start the semaphores }
        DIVE_Semaphore.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: DIVE_Semaphore.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; DIVE_Semaphore.Initialize error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( DIVE_Ready, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore( DIVE_Ready ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; Start_Signal_Semaphore( DIVE_Ready ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( Go_DIVE_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; Start_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        My_Result := Start_Signal_Semaphore( DIVE_Thread_Finished, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Initialize; Start_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Initialize finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start Console.

    This procedure sets up the main
    system.

***************************************)

    Procedure Start_Console;
      Const
        Title = 'Start_Console';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {Launch the pop up restoring thread }
        My_Result := Spawn_Thread( Pop_Up_Buffer_Thread_Id,
                                  {$IfDef FreePascal}
                                   @Pop_Up_Buffer_Thread,
                                  {$Else}
                                   Pop_Up_Buffer_Thread,
                                  {$EndIf}
                                   Nil, Commit_Entire_Stack, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Spawn_Thread( Pop_Up_Buffer_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Spawn_Thread( Pop_Up_Buffer_Thread ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Launch the normal switching mode restoring thread }
        My_Result := Spawn_Thread( Video_Buffer_Thread_Id,
                                  {$IfDef FreePascal}
                                   @Video_Buffer_Thread,
                                  {$Else}
                                   Video_Buffer_Thread,
                                  {$EndIf}
                                   Nil, Commit_Entire_Stack, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Spawn_Thread( Video_Buffer_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.' + Title + ': Spawn_Thread( Video_Buffer_Thread ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Start GUI.

    This procedure sets up the main
    system for GUI operation.

***************************************)

    Procedure Start_GUI;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_GUI starting' );
       {$EndIf}
        KeyBuffer_Set_Up;
       { Launch the DIVE window thread }
        My_Result := Spawn_Thread( Video_Buffer_Thread_Id,
                                  {$IfDef FreePascal}
                                   @DIVE_Buffer_Thread,
                                  {$Else}
                                   DIVE_Buffer_Thread,
                                  {$EndIf}
                                   Nil, Commit_Entire_Stack, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Start_GUI: Spawn_Thread( DIVE_Buffer_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Start_GUI; Spawn_Thread( DIVE_Buffer_Thread ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Start the DIVE supervisor thread }
        My_Result := Spawn_Thread( DIVE_Supervisor_Id,
                                  {$IfDef FreePascal}
                                   @DIVE_Supervisor,
                                  {$Else}
                                   DIVE_Supervisor,
                                  {$EndIf}
                                   Nil, Commit_Entire_Stack, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Start_GUI: Spawn_Thread( DIVE_Supervisor ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Start_GUI; Spawn_Thread( DIVE_Supervisor ) error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;

       {$IfDef WindowsAll}
        Window_Base_Handle := GetActiveWindow;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Start_GUI: GetActiveWindow result is', Window_Base_Handle );
       {$EndIf} {Trace}
       {$EndIf} {Win}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_GUI finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Procedure:  Main start.

    This procedure sets up the main
      unit system.
    Insert emergency exit routine.
    If needed open the tracing file.
    Initialize the virtual screen.
    Initialize the default palette.
    Record the default video mode.

***************************************)

    Procedure Main_Start;
      Var
       {$IfDef OS2}
        Tries: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Main_Start starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;

       {$IfDef OS2}
       { Record the current video configuration }
        Last_Mode.Record_Length := SizeOf( Video_Mode_Info_Type );
        Tries := Maximum_Tries;
        Repeat
          If ApplicationType <> 1
            then
              My_Result := VioGetMode( VIOModeInfo( Last_Mode ), 0 )
            else
              My_Result := 494;
          Dec( Tries );
        Until ( Tries < 0 ) or ( My_Result = 0 );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Main_Start: VioGetMode result is', My_Result );
       {$EndIf} {Trace}
       {$EndIf} {OS/2}

        Current_Mode := Last_Mode;
       { Launch the assisting threads }
        If ApplicationType <> 1
          then
            Start_Console
          else
            Start_GUI;

       { Put new exit procedure in exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;

       { Set up the screen }
        My_Result := Screen^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Main_Start: Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ScrnBuf8.Main_Start; Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        DIVEPalette_Pointer := @DIVEPalette;
        DIVE_Explicit := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Main_Start finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Unit main.

    If needed, open the tracing file.
    Initialize the unit.
    Start the main unit code.

**************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'ScrnBuf8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ScrnBuf8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
    Main_Start;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ScrnBuf8 started' );
   {$EndIf}
   End.


