(*****************************************************************************

  VESA 8
    Unit version 6.55

  This unit is designed to allow direct minipulation of regions of the
    graphic screen for use with Images, animation and such.

  How it works:
    This unit relies directly on Images as it's counterpart.
    The features of this unit are dependent on the ability of the programmer
      to understand their purpose.  Various routines are multi-purposed and
      are designed to be used together to achieve the desired purpose.
    The screen is defined as Left side, X is 0; Right side, X is 639;
      Top, Y is 0; Bottom, Y is 479.

  Features:
    Screen images stored as arrays of bytes, one byte devoted to each pixel
    allowing a maximum of 256 colors out of a palette of 262144 colors.
    Up to 255 colors are supported in images, reserving one color, 0, as the
    clear color.  (Clear doesn't show up on the screen like the  other colors)
    Extensive use of assembly code for maximum speed.
    Work directly with graphic screen hardware for maximum speed in
      certain environments.

  Limitations:
    As some of this unit is written in assembly, normal pascal
      programming is very limited.
    The OS/2 fullscreen support was never finished, This code does work
      with OS/2's presentation manager through the DIVE system.

  Warning!
    Debugging and altering some of this code should only be attempted by
      experienced assembler programmers.

  Versions
    1.00 - Original version.
    2.00 - Added additional code to support DIVE.
    2.10 - Added additional code to support Windos.
    2.20 - Added additional code for Virtual Pascal.
    3.00 - Completely overhalled code for stability.
    4.00 - Updated code to use new Image unit
    4.10 - Consolidated exit code into ScrnBuff and eliminated extra
           initialization code.
    4.20 - Altered code for use of event semaphores in ScrnBuff.
    4.30 - Altered code to remove memory error.
    4.40 - Added wait states to make more reliable on faster machines.
    5.00 - Updated windows portion to support DirectDraw.
    5.10 - Updated code to support Free Pascal compiler.
    5.20 - Updated code to elimate need of WinCRT.
    6.00 - Updated code to use Trace unit and other enhancements.
    6.10 - Updated code for new version of FreePascal.
    6.20 - Updated code for Delphi and Windows64.
    6.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    6.30 - Updated code fo Linux.
    6.31 - Updated code for tracing.
    6.40 - Updated code for OS/2 bank switching.  Apparently, I'm not getting
           the video mode I thought I was, so that support is still
           unfinished.
    6.41 - Updated code for consolidation.
    6.42 - Minor code changes for speed.
    6.43 - Minor code changes for file size.
    6.44 - Adjustments to 64-bit assembler code.
    6.50 - Added Arm 32-bit assembler code.
    6.51 - Added Arm 64-bit assembler code.
    6.52 - Optimized Arm 64-bit assembler.
    6.53 - Optimizations for AMD 64-bit assembler code.
    6.54 - Minor alterations for speed.
    6.55 - More tweaks for faster processing.

  Authors:
    Paul Renaud - 2015-2025, 2000-2003, 1996-1997, 1992.

  Dedication:
    To my cousin Shelly.

  Compilers:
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

Unit VESA8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

     Uses
       MiscBase;

    Const
     { These define the available colors to be used in the system. }
      VESA_Red = 4;
      VESA_Blue = 1;
      VESA_Cyan = 3;
      VESA_Grey = 8;
      VESA_Clear = 0;
      VESA_Black = 16;
      VESA_Green = 2;
      VESA_Brown = 6;
      VESA_White = 15;
      VESA_Yellow = 14;
      VESA_Orange = 6;
      VESA_Magenta = 5;
      VESA_Light_Red = 12;
      VESA_Dark_Grey = 8;
      VESA_Light_Cyan = 11;
      VESA_Light_Grey = 7;
      VESA_Light_Blue = 9;
      VESA_Light_Green = 10;
      VESA_Light_Magenta = 13;

     { These define the aspect ratio of the VESA high resolution screen. }
      VESA_Xasp = 9999;
      VESA_Yasp = 10000;

     { These define the limits of pixels in the VESA high resolution screen. }
      VESA_Max_Y = 479;
      VESA_Max_X = 639;

(***************************************

  Function:  VESA graphic mode.

    This function attempts to change the
    graphic mode to the VESA low
    resolution screen.  The VESA
    resolution screen allows 256 screen
    colors on a grid of 480 by 640
    pixels.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function VESA_Graphic_Mode( Adaptive: Boolean ): Integer_Type;

(***************************************

  Function:  VESA restore mode.

    This function returns the screen
    mode to whichever one was being used
    before it was altered by
    VESA_Graphic_Mode.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function VESA_Restore_Mode: Integer_Type;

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
     {$EndIf} {DOS}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef OS2}
      DIVE,
     {$IfDef SpeedPascal}
      PMWin,
      BseDOS,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
      OS2PMAPI,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      PMWin,
      DOSCalls,
     {$EndIf}
      OS2Supp,
     {$EndIf} {OS/2}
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
     {$EndIf} {D}
     {$EndIf} {Win}
     {$IfDef Linux}
      X_Lib,
      LnXStart,
     {$EndIf} {Lnx}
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
      VESA_Min_Y = 0;
      VESA_Min_X = 0;

     { Defines extra error codes }
      Other_Error = 1000;

    Type
     {$IfDef TurboPascal}
      Int64 = Comp; { QWord }
     {$EndIf}
     {$IfDef VirtualPascal}
      Int64 = Comp;
     {$EndIf}

     { Used for remapping data - DO NOT CHANGE! }
      Array_Type = packed Array[ 1 .. Succ( VESA_Max_X ) ] of Byte;
      Data_Type = ^Array_Type;

     { This defines the VESA information record - DO NOT CHANGE! }
      VESA_Info_Type = packed Record
                         Signature: packed Array[ 1 .. 4 ] of Char;
                         Version: Word;
                         ID_String: Pointer;
                         Capabilities: LongInt;
                         Video_Mode: Pointer;
                         Total_Memory: Word;
                         Reserved: packed Array[ 1 .. 236 ] of Byte;
                       End;

     { This defines the VESA mode information record - DO NOT CHANGE! }
      VESA_Mode_Info_Type = packed Record
                              Mode_Attribute: Word;
                              Window_A_Attribute,
                              Window_B_Attribute: Byte;
                              Window_Granularity,
                              Window_Size,
                              Window_A_Segment,
                              Window_B_Segment: Word;
                              Window_Function_Pointer: Pointer;
                              Bytes_Per_Line,
                              X_Resolution,
                              Y_Resolution: Word;
                              X_Character_Size,
                              Y_Character_Size,
                              Number_Of_Planes,
                              Bits_Per_Pixel,
                              Number_Of_Banks,
                              Memory_Model,
                              Bank_Size,
                              Number_Of_Image_Pages,
                              Reserved,
                              Red_Mask_Size,
                              Red_Field_Position,
                              Green_Mask_Size,
                              Green_Field_Position,
                              Blue_Mask_Size,
                              Blue_Field_Position,
                              Reserved_Mask_Size,
                              Direct_Color_Mode_Info: Byte;
                              Physical_Base,
                              Off_Screen_Memory_Offset: Pointer;
                              Off_Screen_Memory_Size: Word;
                              Stuff: packed Array[ 1 .. 206 ] of Byte;
                            End;

     { Defines the new screen object type }
      VESA_Screen_Type = Object( Palette_Screen_Type )
                           Constructor Start( Width, Height: Word; Data: Pointer;
                                              Full: Boolean; Var My_Result: Integer_Type );
                          {$IfDef FreePascal}
                           Destructor Finish; virtual;
                          {$Else}
                           Destructor Finish( Var My_Result: Integer_Type ); virtual;
                          {$EndIf}
                           Function  Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type; virtual;
                           Procedure Internal_Fill_Image( Color: LongInt ); virtual;
                           Procedure Internal_Plot_Pixel( X, Y, Color: LongInt ); virtual;
                          {$IfDef MSDOS}
                           Procedure Internal_Put_Pixel( X, Y, Color: LongInt ); virtual;
                          {$EndIf}
                          Private
                          {$IfDef OS2}
                           DeviceHandle: LongInt;
                          {$EndIf}
                           Extra_Data: Data_Type;
                          { This holds internal information for the vesa system }
                           Window_Bank_Size,
                           Screen_Window_Bank: Word_Type;
                           Video_Read_Window,
                           Video_Write_Window: Byte;
                           Procedure Exchange_Line( Var Source, Destination; Length, Bank: Word_Type;
                                                    MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Function  Get_Address( Row, Column: Word_Type; Var Bank: Word_Type ): Pointer;
                           Procedure Get_Line( Var Source, Destination; Length, Bank: Word_Type;
                                               MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Get_Next_Address( Var Where: Pointer; Var Bank: Word_Type );
                           Procedure Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                        NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                                        MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Internal_Exchange_Image( Left, Top: LongInt; Var Image: Image_Type;
                                                              Var My_Data: Quick_Object ); virtual;
                           Procedure Internal_Fill_Horizontal_Line( Left, Row, Right: LongInt; Var Data ); virtual;
                           Procedure Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                   NX_Area, Amount: Integer_Type; Bank: Word_Type );
                           Procedure Internal_Get_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                   NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                                   MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Internal_Put_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Function  Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type; virtual;
                           Procedure Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                   NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                                   MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Internal_Set_Image( Left, Top: LongInt; Var Image: Image_Type ); virtual;
                           Procedure Put_Destination( Var Source, Destination; Length, Bank: Word_Type;
                                                      MVideo_Write_Window: Byte );
                           Procedure Put_Line( Var Source, Destination; Length, Bank: Word_Type;
                                               MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Set_Line( Var Source, Destination; Length, Bank: Word_Type;
                                               MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Store( Var Destination; Length: Word_Type; Data: Byte; Bank: Word_Type;
                                            MVideo_Read_Window, MVideo_Write_Window: Byte );
                           Procedure Switch_Banks( Bank: Word_Type );
                         End;

     { This structure is used for bank switching with the OS/2 graphic driver - DO NOT CHANGE! }
      VESAStructure = packed Record
                        Length: LongWord;
                        Bank: Word;
                        ModeType: Word;
                        BankMode: Word;
                      End;

     { This allows arithmetic use with pointers }
     {$IfDef CPU64}
      Pointer_Remap = Int64;
     {$Else}
      Pointer_Remap = LongInt;
     {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA get information.

    This function polls the VESA system
    for information about the video
    card.  It returns true if it exists,
    otherwise false

***************************************)

    Function VESA_Get_Information( Var Info: VESA_Info_Type ): Boolean;
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Ax, $4F00
        LEs Di, Info
        Int $10
        Cmp Ax, $4F
        Mov Ax, False
        JNE @Exit
        Mov Ax, True
        @Exit:
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Get_Information starting' );
       {$EndIf}
        VESA_Get_Information := False;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Get_Information finished' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA Set mode.

    This function sets the VESA system
    for the new video mode, saving the
    old one first.  It returns true if
    successful, otherwise false.

***************************************)

   Function VESA_Set_Mode( Mode: Word ): Boolean;
    {$IfDef MSDOS}
     Assembler;
     Asm
       Mov Ah, $F
       Int $10
       Mov Old_Screen.Last_Mode, Al
       Mov Bx, Mode
       Mov Ax, $4F02
       Int $10
       Cmp Ax, $4F
       Mov Ax, False
       JNE @Exit
       Mov Ax, True
       @Exit:
     End;
    {$Else}
     Begin
      {$IfDef Trace}
       TWriteLn( Trace_File, 'VESA_Set_Mode starting' );
      {$EndIf}
       VESA_Set_Mode := False;
      {$IfDef Trace}
       TWriteLn( Trace_File, 'VESA_Set_Mode finished' );
      {$EndIf}
     End;
    {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA get mode information.

    This function polls the VESA system
    for information about the video
    mode. It returns true if successful,
    otherwise false.

***************************************)

    Function VESA_Get_Mode_Information( Mode: Word; Var Info: VESA_Mode_Info_Type ): Boolean;
     {$IfDef MSDOS}
      Assembler;
      Asm
        Mov Ax, $4F01
        Mov Cx, Mode
        LEs Di, Info
        Int $10
        Cmp Ax, $4F
        Mov Ax, False
        JNE @Exit
        Mov Ax, True
        @Exit:
      End;
     {$Else}
      Const
        Title = 'VESA_Get_Mode_Information';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        VESA_Get_Mode_Information := False;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Function:  VESA internal restore mode.

    This function restores the video
    mode internally for the system.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function VESA_Internal_Restore_Mode: Integer_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'VESA_Internal_Restore_Mode';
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
                          Error_Dialog( 'VESA8.' + Title +
                                        ': Wait_Signal_Semaphore( DIVE_Thread_Finished ) error', My_Result );
                         {$EndIf}
                          VESA_Internal_Restore_Mode := My_Result;
                          Exit;
                        End;
                   {$IfDef FreePascal}
                    Screen^.Finish;
                    My_Result := Screen^.Get_Error_Code;
                   {$Else}
                    Screen^.Finish( My_Result );
                   {$EndIf} {FP}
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
                          Error_Dialog( 'VESA8.' + Title + ': Screen.Finish error', My_Result );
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
              Error_Dialog( 'VESA8.' + Title + ': Screen.Finish error', My_Result );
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
                          Error_Dialog( 'VESA8.' + Title +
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
                          Error_Dialog( 'VESA8.' + Title + ': Screen.Finish error', My_Result );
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
                                Error_Dialog( 'VESA8.' + Title + ': DIVEClose error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DIVEFreeImageBuffer error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': DIVEFreeImageBuffer error', My_Result );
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
                    Error_Dialog( 'VESA8.' + Title + ': Screen.Finish error', My_Result );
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
             { Tell the Window that it must close now. }
              If not PostMessage( DIVE_Window_Handle, WM_Close, 0, 0 )
                then
                  Begin
                    My_Result := GetLastError;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': PostMessage error is', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': PostMessage error', My_Result );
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
                          Error_Dialog( 'VESA8.' + Title +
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
                          Error_Dialog( 'VESA8.' + Title + ': Screen.Finish error', My_Result );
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

    Function VESA_Graphic_Mode( Adaptive: Boolean ): Integer_Type;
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
          FillChar( Info, SizeOf( Info ), #0 );
          With Info do
            Begin
              Type_Mask := 11;
              Bits_Per_Pixel := 8;
              Text_Rows := 30;
              Text_Columns := 80;
              Attribute_Format := 0;
              Attribute_Number := 0; { 0 or 1 }
              Vertical_Resolution := Succ( VESA_Max_Y );
              Horizontal_Resolution := Succ( VESA_Max_X );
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
                If not My_Video_Get_Mode( Info )  { VioSetMode }
                  then
                    My_Result := Other_Error;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ': My_Video_Set_Mode error' );
               {$EndIf}
                My_Result := Other_Error;
              End;
         { Set the return code }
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
                TWriteLnInt( Trace_File, Title + ' exiting, Get_Screen_Buffer error', My_Result );
               {$EndIf}
                Finish_FullScreen := My_Result;
                Exit;
              End;
          Old_Screen.Hold := VESA_Screen;
         { Attempt block allocation }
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
                TWriteLnInt( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Finish_FullScreen := Out_Of_Memory;
                Exit;
              End;
         { Initialize screen structure }
          VESA_Screen^.Start( Succ( VESA_Max_X ), Succ( VESA_Max_Y ), Screen_Buffer, True, My_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
               {$EndIf}
                Finish_FullScreen := My_Result;
                Exit;
              End;
         { Set the background color and clear the screen }
          VESA_Screen^.Background_Color := VESA_Black;
          VESA_Screen^.Window_Bank_Size := $FFFF;
          My_Result := VESA_Screen^.Clear_Screen;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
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
         { Let's poll the system for DIVE information }
          Info := Old_Screen.Last_Mode;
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
                      Error_Dialog( 'VESA8.' + Title + ': DIVEOpen error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DIVEQueryCaps error', My_Result );
               {$EndIf}
                My_Result := Other_Error;
              End;
          Use_DIVE := My_Result = 0;
         { Set the return code }
          Go_DIVE := My_Result;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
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
          DIVE_Source_Format := FOURCC_LUT8;
          DIVE_Width := Succ( VESA_Max_X );
          DIVE_Height := Succ( VESA_Max_Y );
          DIVE_Buffer_Number := 0;
         { Attempt to allocate a system memory buffer for DIVE }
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
                TWriteLn( Trace_File, Title + ' exiting, GetMem error' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': GetMem error', Out_Of_Memory );
               {$EndIf}
                Finish_DIVE := Out_Of_Memory;
                Exit;
              End;
          If Dive_Pixel_Depth > 8
            then
              My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format,
                                                 DIVE_Width, DIVE_Height, DIVE_Width, DIVE_Buffer )
            else
              My_Result := DIVEAllocImageBuffer( DIVE_Instance, @DIVE_Buffer_Number, DIVE_Source_Format,
                                                 DIVE_Width, DIVE_Height, DIVE_Width, DIVE_Real_Buffer );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, DIVEAllocImageBuffer error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DIVEAllocImageBuffer error', My_Result );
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
              My_Result := Out_Of_Memory
            else
              Begin
                VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, False, My_Result );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Start error', My_Result );
                     {$EndIf}
                    End;
              End;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, VESA_Screen allocation error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': VESA_Screen allocation error', My_Result );
               {$EndIf}
                Finish_DIVE := My_Result;
                FreeMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
                DIVE_Buffer := Nil;
                Exit;
              End;
         { Set values and start the thread }
          DIVE_Buffer_Scan_Line_Bytes := DIVE_Width;
          DIVE_Buffer_Scan_Lines := DIVE_Height;
          VESA_Screen^.Window_Bank_Size := Screen_Buffer_Size;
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
                      Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                     {$EndIf}
                    End;
              End
            else
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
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
                      Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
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
                      Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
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
     (* This sub-function starts the DirectDraw system *)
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.SetCooperativeLevel error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_System^^.SetCooperativeLevel error', My_Result );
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
          DirectDrawSurfaceDescription.DwFlags := DDSD_Caps;
          DirectDrawSurfaceDescription.DdsCaps.DwCaps := DDSCaps_PrimarySurface;
          My_Result := DirectDraw_System^^.CreateSurface( DirectDraw_System, DirectDrawSurfaceDescription,
                                                          DirectDraw_MainBuffer, Nil );
          If My_Result <> DD_Okay
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateSurface( primary ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_System^^.CreateSurface( primary ) error', My_Result );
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateSurface( secondary ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_System^^.CreateSurface( secondary ) error',  My_Result );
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_System^^.CreateClipper error', My_Result );
                TWriteLn( Trace_File, Title +  '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_System^^.CreateClipper error', My_Result );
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_Clipper^^.SetHWnd error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_Clipper^^.SetHWnd error', My_Result );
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
                TWriteLnInt( Trace_File, Title + ': DirectDraw_MainBuffer^^.SetClipper error', My_Result );
                TWriteLn( Trace_File, Title + '--- DirectDraw error ' + DDErrorString( My_Result ) );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'VESA8.' + Title + ': DirectDraw_MainBuffer^^.SetClipper error', My_Result );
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
      Var
       {$IfDef WindowsAll}
        Hold: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
       {$IfDef MSDOS}
        Mode_Number: Word;
        VESA_Information: VESA_Info_Type;
        VESA_Mode_Information: VESA_Mode_Info_Type;
       {$EndIf}
       {$IfDef OS2}
        Mode_Information: Video_Mode_Info_Type;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Old_Screen.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'VESA8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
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
                    Error_Dialog( 'VESA8.' + Title + ': VESA_Internal_Restore_Mode error', My_Result );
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
        Screen_Buffer_Size := Succ( VESA_Max_Y ) * Succ( VESA_Max_X );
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
        DIVE_Width := Succ( VESA_Max_X );
        DIVE_Height := Succ( VESA_Max_Y );
       { Attempt to allocate a system memory buffer for DIVE }
        If BlockAvail < Screen_Buffer_Size
          then
            DIVE_Buffer := Nil
          else
            GetMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
       { Check the allocation }
        If DIVE_Buffer <> Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File,Title +  '--- DIVE_Buffer memory allocation successful' );
             {$EndIf}
              Old_Screen.Hold := VESA_Screen;
              If SizeOf( VESA_Screen_Type ) > BlockAvail
                then
                  VESA_Screen := Nil
                else
                  Begin
                    Memory_Lock;
                    New( VESA_Screen );
                    Memory_Unlock;
                  End;
              If VESA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + '--- VESA_Screen memory allocation successful' );
                   {$EndIf}
                    VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, False, My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Start error', My_Result );
                         {$EndIf}
                        End;
                    VESA_Screen^.Window_Bank_Size := Screen_Buffer_Size;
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
                          TWriteLn( Trace_File, Title +  '--- Post_Signal_Semaphore( GO_DIVE_Thread ) successful' );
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
                                Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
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
              Error_Dialog( 'VESA8.' + Title + ': GetMem error', My_Result );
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
                    Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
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
                    Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette( Adaptive );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_The_Palette result', My_Result );
             {$EndIf}
             { This error should be ignored }
              My_Result := 0;
            End;
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
       { This code starts the DOS graphic system }
        Mode_Number := $101;
        If VESA_Get_Information( VESA_Information )
          then
            My_Result := 0
          else
            My_Result := Other_Error;
        If ( My_Result = 0 ) and ( VESA_Information.Signature = 'VESA' )
          then
            Begin
              If VESA_Set_Mode( Mode_Number )
                then
                  Begin
                   {$IfDef Trace}
                    FillChar( VESA_Mode_Information, SizeOf( VESA_Mode_Information ), #0 );
                   {$EndIf}
                    If VESA_Get_Mode_Information( Mode_Number, VESA_Mode_Information )
                      then
                        If VESA_Mode_Information.Window_Granularity = 64
                          then
                            Begin
                              Old_Screen.Hold := Screen;
                              If SizeOf( VESA_Screen_Type ) <= BlockAvail
                                then
                                  Begin
                                    VESA_Screen := Nil;
                                    New( VESA_Screen, Start( VESA_Mode_Information.Bytes_Per_Line, Succ( VESA_Max_Y ),
                                                             Ptr( $A000,0000 ), False, My_Result ) );
                                    If VESA_Screen = Nil
                                      then
                                        My_Result := Out_Of_Memory
                                      else
                                        If My_Result <> 0
                                          then
                                            Begin
                                             {$IfDef Trace}
                                              TWriteLnInt( Trace_File, Title +
                                                           ': VESA_Screen.Start error', My_Result );
                                             {$EndIf}
                                            End;
                                  End
                                else
                                  My_Result := Out_Of_Memory;
                              If My_Result = 0
                                then
                                  Begin
                                    VESA_Screen^.Window_Bank_Size := VESA_Mode_Information.Bank_Size;
                                    Case VESA_Mode_Information.Window_A_Attribute of
                                      3, 7:
                                        VESA_Screen^.Video_Read_Window := 0;
                                      5:
                                        VESA_Screen^.Video_Read_Window := 1;
                                      else
                                        VESA_Screen^.Video_Read_Window := 1;
                                    End; { Case }
                                    Case VESA_Mode_Information.Window_B_Attribute of
                                      3:
                                        VESA_Screen^.Video_Write_Window := 0;
                                      5, 7:
                                        VESA_Screen^.Video_Write_Window := 1;
                                      else
                                        VESA_Screen^.Video_Write_Window := 0;
                                    End; { Case }
                                  End;
                            End
                          else
                            Begin
                             {$IfDef Trace}
                              With VESA_Mode_Information do
                                Begin
                                  TWriteLn( Trace_File, Title + ': Unsupported video hardware' );
                                  TWriteLn( Trace_File, Title + '' );
                                  TWriteLnInt( Trace_File, Title + ':  Mode Attribute', Mode_Attribute );
                                  TWriteLnInt( Trace_File, Title + ':  Window A Attribute', Window_A_Attribute );
                                  TWriteLnInt( Trace_File, Title + ':  Window B Attribute', Window_B_Attribute );
                                  TWriteLnInt( Trace_File, Title + ':  Window Granularity', Window_Granularity );
                                  TWriteLnInt( Trace_File, Title + ':  Window Size', Window_Size );
                                  TWriteLn( Trace_File, Title + '' );
                                  TWriteLnInt( Trace_File, Title + ':  Window A Segment', Window_A_Segment );
                                  TWriteLnInt( Trace_File, Title + ':  Window B Segment', Window_B_Segment );
                                  TWriteLnInt( Trace_File, Title + ':  Bytes per scan line', Bytes_Per_Line );
                                  TWriteLnInt( Trace_File, Title + ':  X Resolution', X_Resolution );
                                  TWriteLnInt( Trace_File, Title + ':  Y Resolution', Y_Resolution );
                                  TWriteLnInt( Trace_File, Title + ':  X Character Size', X_Character_Size );
                                  TWriteLnInt( Trace_File, Title + ':  Y Character Size', Y_Character_Size );
                                  TWriteLnInt( Trace_File, Title + ':  Number of planes', Number_Of_Planes );
                                  TWriteLnInt( Trace_File, Title + ':  Bits per pixel', Bits_Per_Pixel );
                                  TWriteLnInt( Trace_File, Title + ':  Number of Banks', Number_Of_Banks );
                                  TWriteLnInt( Trace_File, Title + ':  Memory Model', Memory_Model );
                                  TWriteLnInt( Trace_File, Title + ':  Window Bank Size', Bank_Size );
                                  TWriteLnInt( Trace_File, Title + ':  Number of image pages', Number_Of_Image_Pages );
                                  TWriteLn( Trace_File, Title +  '' );
                                End;
                             {$EndIf}
                            End
                      else
                        Begin
                          My_Result := Other_Error;
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + ': VESA_Get_Mode_Information failure' );
                         {$EndIf}
                        End;
                  End
                else
                  Begin
                    My_Result := Other_Error;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': VESA_Set_Mode error 3' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': VESA_Set_Mode', My_Result );
                   {$EndIf}
                  End;
            End
          else
            My_Result := Other_Error;
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette( Adaptive );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Set_The_Palette error', My_Result );
                   {$EndIf}
                  End;
              VESA_Screen^.Background_Color := VESA_Black;
            End;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       { This code starts the OS/2 graphic system }
        Screen_Buffer_Size := Succ( VESA_Max_Y ) * Succ( VESA_Max_X );
        If My_Video_Get_Mode( Old_Screen.Last_Mode )
          then
            Begin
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
                          Error_Dialog( 'VESA8.' + Title + ': My_Video_Set_Mode error', Other_Error );
                         {$EndIf}
                        End;
                  End;
            End
          else
            Begin
             { Start setting up the PM DIVE system }
              My_Result := Go_DIVE( Mode_Information );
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
              My_Result := VESA_Screen^.Set_The_Palette( Adaptive );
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
        Screen_Buffer_Size := Succ( VESA_Max_Y ) * Succ( VESA_Max_X );
        DIVE_Pixel_Depth := 8;
        Use_DIVE := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Graphics initializing finished' );
       {$EndIf}
       { Please note that this code is used for both normal and DirectDraw modes.  The code is designed to fall back to
         normal mode if DirectDraw is unavailable }
        If not DirectDrawAvailable
          then
            Use_DirectDraw := False;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Screen allocation starting' );
       {$EndIf}
        My_Result := Reset_Signal_Semaphore( Screen_Started );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Screen_Started ) error', My_Result );
             {$EndIf}
            End;
        DIVE_Width := Succ( VESA_Max_X );
        DIVE_Height := Succ( VESA_Max_Y );
       { Compare requested screen size to system and override if necessary }
        Hold := GetSystemMetrics( SM_CXFullScreen );
        If Dive_Width > Hold
          then
            Use_DirectDraw := False;
        Hold := GetSystemMetrics( SM_CYFullScreen );
        If Dive_Height > Hold
          then
            Use_DirectDraw := False;
       { Attempt to to allocate a system memory buffer for DIVE }
        If BlockAvail < Screen_Buffer_Size
          then
            DIVE_Buffer := Nil
          else
            GetMem_Lock( DIVE_Buffer, Screen_Buffer_Size );
       { Check allocation }
        If DIVE_Buffer <> Nil
          then
            Begin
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
             { Check allocation }
              If VESA_Screen = Nil
                then
                  My_Result := Out_Of_Memory
                else
                  Begin
                   { Set up structure }
                    VESA_Screen^.Start( DIVE_Width, DIVE_Height, DIVE_Buffer, False, My_Result );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': VESA_Screen.Start error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Start error', My_Result );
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
                                TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( DIVE_Ready ) error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': Post_Signal_Semaphore( Go_DIVE_Thread ) error', My_Result );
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
              Error_Dialog( 'VESA8.' + Title + ': GetMem error', My_Result );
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
                    Error_Dialog( 'VESA8.' + Title + ': Wait_Signal_Semaphore( Screen_Started ) error', My_Result );
                   {$EndIf}
                  End;
             { Set the background color and clear the screen }
              VESA_Screen^.Background_Color := VESA_Black;
              VESA_Screen^.Window_Bank_Size := Screen_Buffer_Size;
              My_Result := VESA_Screen^.Clear_Screen;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': VESA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': VESA_Screen.Clear_Screen error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Graphics allocation finished, result is', My_Result );
       {$EndIf}
        If My_Result = 0
          then
            Begin
              My_Result := VESA_Screen^.Set_The_Palette( Adaptive );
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
              Error_Dialog( 'VESA8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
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

    Function VESA_Restore_Mode: Integer_Type;
      Const
        Title = 'VESA_Restore_Mode';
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
              Error_Dialog( 'VESA8.' + Title + ': Old_Screen.Reserve_Fast error', My_Result );
             {$EndIf}
              VESA_Restore_Mode := My_Result;
              Exit;
            End;
       { Restore the mode }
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
              Error_Dialog( 'VESA8.' + Title + ': Old_Screen.Release_Fast error', My_Result );
             {$EndIf}
              VESA_Restore_Mode := My_Result;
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

(*************************************************

  Constructor:  VESA screen type - Start.

    This method initializes the screen structure
    and allocates the extra data structure for it.
    It returns false if it fails.

*************************************************)

    Constructor VESA_Screen_Type.Start( Width, Height: Word; Data: Pointer; Full: Boolean; Var My_Result: Integer_Type );
      Const
        Title = 'VESA_Screen_Type.Start';
     {$IfDef OS2}
      Var
        Action: LongWord;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Palette_Screen_Type.Start( Width, Height, Data, My_Result );
        If My_Result = 0
          then
            Begin
             { Attempt memory allocation }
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
              Window_Bank_Size := 0;
              Screen_Window_Bank := 30000;
             {$IfDef OS2}
              DeviceHandle := 0;
              If ( My_Result = 0 ) and Full
                then
                  Begin
                   { This opens the device handle for switching screen memory pages }
                    My_Result := DOSOpen( 'SCREEN$', DeviceHandle, Action, 0, 0, Open_Action_Open_If_Exists,
                                          Open_Flags_NoInherit or Open_Share_DenyNone or Open_Access_ReadWrite, Nil );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': DOSOpen error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'VESA8.' + Title + ': DOSOpen error', My_Result );
                         {$EndIf}
                          DeviceHandle := 0;
                        End;
                  End;
             {$EndIf} {OS/2}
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
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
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
              Error_Dialog( 'VESA8.' + Title + ': Palette_Screen_Type.Finish error', My_Result );
             {$EndIf}
            End;
        If Extra_Data <> Nil
          then
            Begin
              Memory_Lock;
              Dispose( Extra_Data );
              Memory_Unlock;
              Extra_Data := Nil;
            End;
       {$IfDef OS2}
        If DeviceHandle <> 0
          then
            Begin
             { This closes the device handle }
              My_Result := DOSClose( DeviceHandle );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DOSClose error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': DOSClose error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Switch banks.

    This procedure switches the screen bank since
    a VESA screen is much larger than the video
    memory, the screen bank must be switched at
    various times to enable the system to write
    to the entire screen area.

*************************************************)

    Procedure VESA_Screen_Type.Switch_Banks( Bank: Word_Type );
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Self
        Mov Al, [ Es:Di ].VESA_Screen_Type.Video_Read_Window
        Mov Dx, Bank
        Cmp Al, [ Es:Di ].VESA_Screen_Type.Video_Write_Window
        Mov Ax, $4F05
        JE @Over
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over:
        Mov Bx, 0
        Int $10
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Switch_Banks';
        Get_Value = 0;
        Set_Value = 1;
        Planer_Mode = 1;
        Linear_Mode = 2;
     {$IfDef OS2}
      Var
        Data2: Pointer;
        Size,
        StructureSize: LongWord;
        My_Result: LongInt;
        Data: VESAStructure;
        Use_Mode: Word;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef OS2}
        If DeviceHandle <> 0
          then
            Begin
             { Ask the device driver to switch the page banks }
              Size := 0;
              Use_Mode := Linear_Mode; { Linear_Mode / Planer_Mode }
              StructureSize := SizeOf( Data );
              Data.Length := StructureSize;
              Data.Bank := Bank;
              Data.ModeType := Use_Mode;
              Data.BankMode := 0;
             {$IfDef VirtualPascal}
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, @Data, StructureSize, @StructureSize, Nil, 0, @Size );
             {$Else}
             {$IfDef SpeedPascal}
              Data2 := Nil;
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Data2^, 0, Size );
             {$Else}
             {$IfDef FreePascal}
              Data2 := Nil;
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Data2^, 0, Size );
             {$Else}
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Nil, 0, Size );
             {$EndIf} {FP}
             {$EndIf} {SP}
             {$EndIf} {VP}
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DOSDevIOCtl error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': DOSDevIOCtl error', My_Result );
                   {$EndIf}
                  End;
              Size := 0;
              StructureSize := SizeOf( Data );
              Data.Length := StructureSize;
              Data.Bank := Bank;
              Data.ModeType := Use_Mode;
              Data.BankMode := 1;
             {$IfDef VirtualPascal}
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, @Data, StructureSize, @StructureSize, Nil, 0, @Size );
             {$Else}
             {$IfDef SpeedPascal}
              Data2  := Nil;
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Data2^, 0, Size );
             {$Else}
             {$IfDef FreePascal}
              Data2 := Nil;
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Data2^, 0, Size );
             {$Else}
              My_Result := DOSDevIOCtl( DeviceHandle, $80, Set_Value, Data, StructureSize, StructureSize, Nil, 0, Size );
             {$EndIf} {FP}
             {$EndIf} {SP}
             {$EndIf} {VP}
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DOSDevIOCtl error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': DOSDevIOCtl error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$EndIf} {OS/2}
        Screen_Window_Bank := Bank;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf}

(*************************************************

  Function:  VESA screen type - Get address.

    This function not only calculates the byte
    location of the supplied screen coordinate,
    it also switches the screen bank to the proper
    one needed.  It returns the location as a
    pointer.

*************************************************)

    Function VESA_Screen_Type.Get_Address( Row, Column: Word_Type; Var Bank: Word_Type ): Pointer;
     {$IfNDef Optimize}
      Var
        My_Index: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address starting' );
        TWriteLnInt( Trace_File, ' --- Row is', Row );
        TWriteLnInt( Trace_File, ' --- Column is', Column );
        TWriteLnInt( Trace_File, ' --- Window_Bank_Size is', Window_Bank_Size );
       {$EndIf}
        My_Index := Row;
        My_Index := Succ( ( My_Index * X_Area ) + Column );
        Bank := My_Index div Window_Bank_Size;
        Get_Address := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] );
        If Bank <> Screen_Window_Bank
          then
            Switch_Banks( Bank );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, ' --- Index result is', My_Index );
        TWriteLnInt( Trace_File, ' --- Bank result is', Bank );
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Self
       { Calculate location }
        Mov Ax, Row
        Mul [ Ds:Si ].VESA_Screen_Type.X_Area
        Add Ax, Column
        AdC Dx, 0
       { Dx: Ax now has location }
        Push Ax
       { Switch bank }
        LEs Di, Bank
        Mov [ Es:Di ], Dx
        Cmp Dx, [ Ds:Si ].VESA_Screen_Type.Screen_Window_Bank
        JE @Skip
        Mov Al, [ Ds:Si ].VESA_Screen_Type.Video_Read_Window
        Mov [ Ds:Si ].VESA_Screen_Type.Screen_Window_Bank, Dx
        Cmp Al, [ Ds:Si ].VESA_Screen_Type.Video_Write_Window
        Mov Ax, $4F05
        JE @Over
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over:
        Mov Bx, 0
        Int $10
        @Skip:
       { Set results }
        Pop Ax
        Mov Dx, word ptr [ Ds:Si ].VESA_Screen_Type.Image_Area + 2
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Get_Address';
      Var
        My_Result: Pointer;
        My_Index: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EDi, Self
          Mov EAx, Row
          MovZX EDx, word ptr [ EDi ].VESA_Screen_Type.X_Area
          Mov ESi, Bank
          Mul EDx
          Div dword ptr [ EDi ].VESA_Screen_Type.Window_Bank_Size
          Mov [ ESi ], EAx
          Add EDx, Column
          Add EDx, [ EDi ].VESA_Screen_Type.Image_Area
          Mov My_Result, EDx
        End;
       {$Else}
        Asm
          Push EAx
          Push EDx
          Push EDi
          Push ESi
          Mov EDi, Self
          Mov EAx, Row
          MovZX EDx, [ EDi ].VESA_Screen_Type.X_Area
          Mov ESi, Bank
          Mul EDx
          Div [ EDi ].VESA_Screen_Type.Window_Bank_Size
          Mov dword ptr [ ESi ], EAx
          Add EDx, Column
          Add EDx, [ EDi ].VESA_Screen_Type.Image_Area
          Mov My_Result, EDx
          Pop ESi
          Pop EDi
          Pop EDx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov R8, Self
          Mov EAx, Row
          MovZX EDx, [ R8 ].VESA_Screen_Type.X_Area
          Mov RSi, Bank
          Mul EDx
          Div [ R8 ].VESA_Screen_Type.Window_Bank_Size
          Add EDx, Column
          Mov dword ptr [ RSi ], EAx
          LEA RDx, [ EDx ]
          Add RDx, [ R8 ].VESA_Screen_Type.Image_Area
          Mov My_Result, RDx
        End [ 'RAx', 'RBx', 'RDx', 'RSi', 'R8' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, __Self
         (* My_Index := Row *)
          LdR R1, Row
         (* My_Index := Succ( ( My_Index * X_Area ) + Column ) *)
          LdRH R2, [ R0, VESA_Screen_Type.X_Area ]
          LdR R3, Column
          MlA R0, R1, R2, R3
          Add R0, R0, #1
          StR R0, My_Index
        End [ 'R0', 'R1', 'R2', 'R3' ];
        Bank := My_Index div Window_Bank_Size;
        My_Result := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] );
       {$Else}
        My_Index := Row;
        My_Index := Succ( ( My_Index * X_Area ) + Column );
        Bank := My_Index div Window_Bank_Size;
        My_Result := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] );
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
        Get_Address := My_Result;
        If Bank <> Screen_Window_Bank
          then
            Switch_Banks( Bank );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Get next address.

    This procedure calculates the video address
    directly below the supplied one and switches
    the video bank if necessary.

*************************************************)

    Procedure VESA_Screen_Type.Get_Next_Address( Var Where: Pointer; Var Bank: Word_Type );
     {$IfNDef Optimize}
      Var
        My_Index: Pointer_Remap;
        At_Bank: Word_Type;
       {$IfDef Intel16}
        Value: Word;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address starting' );
       {$EndIf}
       {$IfDef MSDOS}
        Value := word( Where );
        Inc( Value, X_Area );
        word( Where ) := word( Value );
        If Value > Window_Bank_Size
          then
            Begin
              Inc( Bank );
              Switch_Banks( Bank );
            End;
       {$Else}
        My_Index := Pointer_Remap( Where ) - Pointer_Remap( Image_Area );
        Inc( My_Index, X_Area );
        At_Bank := My_Index div Window_Bank_Size;
        Where := Addr( Image_Area^[ Succ( My_Index mod Window_Bank_Size ) ] );
        If At_Bank <> 0
          then
            Begin
              Inc( Bank );
              Switch_Banks( Bank );
            End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Next_Address finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Self
       { Load the pointer }
        LEs Di, Where
        Mov Ax, [ Ds:Si ].VESA_Screen_Type.X_Area
        Add [ Es:Di ], Ax
        JNC @Exit
        LEs Di, Bank
        Inc word ptr [ Es:Di ]
        Mov Dx, [ Es:Di ]
        Cmp Dx, [ Ds:Si ].VESA_Screen_Type.Screen_Window_Bank
        JE @Exit
        Mov Al, [ Ds:Si ].VESA_Screen_Type.Video_Read_Window
        Mov [ Ds:Si ].VESA_Screen_Type.Screen_Window_Bank, Dx
        Cmp Al, [ Ds:Si ].VESA_Screen_Type.Video_Write_Window
        Mov Ax, $4F05
        JE @Over
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over:
        Mov Bx, 0
        Int $10
        @Exit:
        Pop Ds
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Get_Next_Address';
      Var
        My_Index: Pointer_Remap;
        At_Bank: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        At_Bank := 0;
        Case SizeOf( Pointer ) of
          4:
            Begin
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov EDi, Where
                Mov ESi, Self
               { My_Index := LongInt( Where ) - LongInt( Image_Area ) }
                Mov EAx, [ EDi ]
               { Inc( My_Index, X_Area ) }
                MovZX EBx, word ptr [ ESi ].VESA_Screen_Type.X_Area
                Sub EAx, [ ESi ].VESA_Screen_Type.Image_Area
               { At_Bank := My_Index div Window_Bank_Size }
                Mov ECx, [ ESi ].VESA_Screen_Type.Window_Bank_Size
                Add EAx, EBx
                CDQ
                Mov My_Index, EAx   {not really necessary}
                Div ECx
                Mov At_Bank, EAx
               { Where := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] ) }
                Add EDx, [ ESi ].VESA_Screen_Type.Image_Area
                Mov [ EDi ], EDx
              End;
             {$Else}
              Asm
                PushAD
                Mov EDi, Where
                Mov ESi, Self
               { My_Index := LongInt( Where ) - LongInt( Image_Area ) }
                Mov EAx, [ EDi ]
               { Inc( My_Index, X_Area ) }
                MovZX EBx, [ ESi ].VESA_Screen_Type.X_Area
                Sub EAx, [ ESi ].VESA_Screen_Type.Image_Area
               { At_Bank := My_Index div Window_Bank_Size }
                Add EAx, EBx
                CDQ
                Mov My_Index, EAx   {not really necessary}
                Div [ ESi ].VESA_Screen_Type.Window_Bank_Size
               { Where := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] ) }
                Add EDx, [ ESi ].VESA_Screen_Type.Image_Area
                Mov At_Bank, EAx
                Mov [ EDi ], EDx
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
{Unoptimized}
              My_Index := LongInt( Where ) - LongInt( Image_Area );
              Inc( My_Index, X_Area );
              At_Bank := My_Index div Window_Bank_Size;
              Where := Addr( Image_Area^[ Succ( My_Index mod Window_Bank_Size ) ] );
             {$Else}
             {$IfDef CPU32}
              My_Index := LongInt( Where ) - LongInt( Image_Area );
              Inc( My_Index, X_Area );
              At_Bank := My_Index div Window_Bank_Size;
              Where := Addr( Image_Area^[ Succ( My_Index mod Window_Bank_Size ) ] );
             {$Else}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'VESA8.' + Title + ': Unfinished code error', Invalid_Pointer );
             {$EndIf}
              RunError( Invalid_Pointer );
             {$EndIf} {CPU32}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
            End;
          8:
            Begin
             {$IfDef AMD64}
              Asm
                Mov RDi, Where
                Mov RSi, Self
               { My_Index := LongInt( Where ) - LongInt( Image_Area ) }
                Mov RAx, [ RDi ]
               { Inc( My_Index, X_Area ) }
                Sub RAx, [ RSi ].VESA_Screen_Type.Image_Area
               { At_Bank := My_Index div Window_Bank_Size }
                MovZX RBx, [ RSi ].VESA_Screen_Type.X_Area
                MovSXD RCx, [ RSi ].VESA_Screen_Type.Window_Bank_Size
                Add RAx, RBx
                CQO
                Mov My_Index, RAx  { Not really necessary }
                Div RCx
                Mov At_Bank, EAx
               { Where := Addr( Image_Area^[ My_Index mod Window_Bank_Size ] ) }
                Add RDx, [ RSi ].VESA_Screen_Type.Image_Area
                Mov [ RDi ], RDx
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi' ];
             {$Else}
             {$IfDef Arm64}
              Asm
               (* My_Index := Int64( Where ) - Int64( Image_Area ) *)
                LdR X0, Where
                LdR X8, __Self
                LdR X2, [ X0 ]
                LdRH W3, [ X8, VESA_Screen_Type.X_Area ]
                LdR W4, [ X8, VESA_Screen_Type.Window_Bank_Size ]
                LdR X1, [ X8, VESA_Screen_Type.Image_Area ]!
                Sub X5, X2, X1
               (* Inc( My_Index, X_Area ) *)
                Add X5, X5, X3
               (* At_Bank := My_Index div Window_Bank_Size *)
                UDiv X6, X5, X4
                StR X5, My_Index (* Unnecessary *)
                StR W6, At_Bank
               (* Where := Addr( Image_Area^[ Succ( My_Index mod Window_Bank_Size ) ] ) *)
                Mul X7, X6, X5
                Sub X7, X5, X7
                Add X7, X1, X7
                StR X7, [ X0 ]
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
             {$Else}
             {$IfDef CPU64}
              My_Index := Int64( Where ) - Int64( Image_Area )
              Inc( My_Index, X_Area );
              At_Bank := My_Index div Window_Bank_Size;
              Where := Addr( Image_Area^[ Succ( My_Index mod Window_Bank_Size ) ] );
             {$Else}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'VESA8.' + Title + ': Unfinished code error', Invalid_Pointer );
             {$EndIf}
              RunError( Invalid_Pointer );
             {$EndIf} {CPU64}
             {$EndIf} {Arm64}
             {$EndIf} {AMD64}
            End;
          else
            Begin
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'VESA8.' + Title + ': Pointer size error', Invalid_Pointer );
             {$EndIf}
              RunError( Invalid_Pointer );
            End;
        End; {case}
        If At_Bank <> 0
          then
            Begin
              Inc( Bank );
              Switch_Banks( Bank );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal plot pixel.

    This procedure takes care of the task of
    putting a pixel of the specified color in the
    location defined by the supplied coordinates.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Plot_Pixel( X, Y, Color: LongInt );
      Const
        Title = 'VESA_Screen_Type.Internal_Plot_Pixel';
      Var
        Where: Pointer;
        Bank: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y < Y_Area ) and ( X < X_Area ) and ( Y >= 0 ) and ( X >= 0 )
          then
            Begin
              Where := Get_Address( Y, X, Bank );
              Put_Destination( Color, Where^, 1, Bank, Video_Write_Window );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;


(*************************************************

  Procedure:  VESA screen type - Internal fill image.

    This procedure fills the entire image area
    with the specified color.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Fill_Image( Color: LongInt );
      Const
        Title = 'VESA_Screen_Type.Internal_Fill_Image';
      Var
        Hold: Pointer;
        Bank,
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Hold := Get_Address( 0, 0, Bank );
        For Count := 1 to Y_Area do
          Begin
            Store( Hold^, X_Area, Color, Bank, Video_Read_Window, Video_Write_Window );
            Get_Next_Address( Hold, Bank );
          End;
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

    Procedure VESA_Screen_Type.Set_Line( Var Source, Destination; Length, Bank: Word_Type;
                                         MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Length
        Mov Dx, Bank
        JCxZ @Exit
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        @My_Loop:
        MovSB
        Test Di, Di
        JNZ @Over2
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over1
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over1:
        Mov Bx, 0
        Int $10
        @Over2:
        Loop @My_Loop
        LEs Di, Self
        Pop Ds
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Set_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Intel32}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
        Asm
          Mov ECx, Length
          ClD
          Mov ESi, Source
          Mov EDi, Destination
          JECxZ !Finished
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
          Rep
            MovSB
         {$EndIf} {Faster}
          !Finished:
        End;
       {$Else}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          Mov ESi, Source
          Mov EDi, Destination
          JECxZ @Finished
          ClD
         {$IfDef Faster}
          ShR ECx, 1
          JNC @Do_Words
          MovSB
          @Do_Words:
          ShR ECx, 1
          JNC @Start_Main
          MovSW
          @Start_Main:
          JECxZ @Finished
          Rep
            MovSD
         {$Else}
          Rep
            MovSB
         {$EndIf} {Faster}
          @Finished:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$EndIf} {SP}
       {$Else}
{ Note: This code doesn't switch banks }
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          Cmp R0, #0
          BLE .LDone
          LdR R1, Source
          LdR R2, Destination
          .Loop:
          LdRB R3, [ R1 ], #1
          StRB R3, [ R2 ], #1
          SubS R0, R0, #1
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
        Move( Source, Destination, Length );
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

(*************************************************

  Procedure:  VESA screen type - Internal set.

    This procedure copies the image onto the
    screen at the specified predetermined location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Set( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                             NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                             MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Const
        Title = 'VESA_Screen_Type.Internal_Set'
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        LDs Si, Area
        Mov Dx, Bank
        Add Si, Position
        Cmp Number, 0
        JE @Quit
        Dec Si
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Si
       { Set_Line( Area[ Position ], Hold^, Number, Bank ) }
        Mov Cx, Number
        LEs Di, Hold
       {$IfDef Faster}
        Push Cx
        Add Cx, Di
        Pop Cx
        JNC @Do_Short
        @My_Loop:
        MovSB
        Test Di, Di
        JNZ @Over2
        Push Ds
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Over2:
        Loop @My_Loop
        Jmp @Finished
        @Do_Short:
        ShR Cx, 1
        JNC @Start_Main
        MovSB
        @Start_Main:
        JCxZ @Finished
        Rep
          MovSW
       {$Else}
        @My_Loop:
        MovSB
        Test Di, Di
        JNZ @Over2
        Push Ds
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over1
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over1:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Over2:
        Loop @My_Loop
       {$EndIf} {Faster}
        @Finished:
       { Get_Next_Address( Hold, Bank ) }
        Mov Ax, Bytes_Per_Scan_Line
        Add word ptr Hold, Ax
        JNC @Skip_switch
        Inc Bank
        Cmp Bank, Dx
        JE @Skip_switch
        Push Ds
        Mov Al, MVideo_Read_Window
        Mov Dx, Bank
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over11
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over11:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Skip_switch:
       { Position := Position + NX_Area }
        Pop Si
        Add Si, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JG @Big_Loop
        @Quit:
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Internal_Set';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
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
         { Position := Position + NX_Area }
         { Get_Next_Address( Hold ) }
          Add EDx, NX_Area
          Add EBx, Bytes_Per_Scan_Line
         { Dec( Amount ) }
          Dec dword ptr Amount
         { Until Amount <= 0 }
          JG !Bigloop
          !Exit:
        End;
       {$Else}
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
          JNC @Start_Main
          MovSW
          @Start_Main:
          JECxZ @Finished
          Rep
            MovSD
         {$Else}
          JECxZ @Finished
          Rep
            MovSB
         {$EndIf} {Faster}
          @Finished:
         { Position := Position + NX_Area }
         { Get_Next_Address( Hold ) }
          Add EDx, NX_Area
          Add EBx, Bytes_Per_Scan_Line
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop
          @Exit:
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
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
         { Position := Position + NX_Area }
         { Get_Next_Address( Hold ) }
          Add RDx, R8
          Add RBx, R9
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop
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
          StRB R8, [ R6 ], #1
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
          StRB W8, [ X6 ], #1
          Sub W3, W3, #1
          .LOver1:
          TBZ W3, #1, .LOver2
          LdRH W8, [ X7 ], #2
          StRH W8, [ X6 ], #2
          Sub W3, W3, #2
          .LOver2:
          TBZ W3, #2, .LOver3
          LdR W8, [ X7 ], #4
          StR W8, [ X6 ], #4
          Sub W3, W3, #4
          .LOver3:
          TBZ W3, #3, .LOver4
          LdR X8, [ X7 ], #8
          StR X8, [ X6 ], #8
          Sub W3, W3, #8
          .LOver4:
          CBZ W3, .LOver5
          .Loop:
          LdP X8, X9, [ X7 ], #16
          StP X8, X9, [ X6 ], #16
          SubS W3, W3, #16
          B.Gt .Loop
          .LOver5:
         (* Position := Position + NX_Area *)
          Add X4, X4, X1
         (* Get_Next_Address( Hold ) *)
          Add X2, X2, X5
         (* Dec( Amount ) *)
          SubS W0, W0, #1
         (* Until Amount <= 0 *)
          B.Gt .LBigloop
          .LExit:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
       {$Else}
        While Amount > 0 do
          Begin
            Set_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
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
        Width,
        Right,
        Length,
        Bottom,
        Height: LongInt;
        Bank,
        First: Word_Type;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > VESA_Max_X
          then
            Right := VESA_Max_X;
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            First := 1;
        If Bottom > VESA_Max_Y
          then
            Bottom := VESA_Max_Y;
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
              Hold := Get_Address( Top, Left, Bank );
              Internal_Set( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height,
                            Bank, X_Area, Video_Read_Window, Video_Write_Window );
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

    Procedure VESA_Screen_Type.Get_Line( Var Source, Destination; Length, Bank: Word_Type;
                                         MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line starting' );
       {$EndIf}
        Count := 1;
        While Count <= Length do
          Begin
            Destination_Stuff[ Count ] := Source_Stuff[ Count ];
            Inc( Count );
            If ( Pointer_Remap( Addr( Source_Stuff[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Get_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Const
        Title = 'VESA_Screen_Type.Get_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
        Asm
          Mov ECx, Length
          Mov ESi, Destination
          Mov EDi, Source
          JECxZ !Exit
          ClD
         {$IfDef Faster}
          ShR ECx, 1
          JNC !Do_Words
          MovSB
          !Do_Words:
          ShR ECx, 1
          JNC !Do_DWords
          MovSW
          !Do_DWords:
          JECxZ !Exit
          Rep
            MovSD
         {$Else}
          Rep
            MovSB
         {$EndIf} {Faster}
          !Exit:
        End;
       {$Else}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov ECx, Length
          Mov ESi, Destination
          Mov EDi, Source
          JECxZ @Exit
          ClD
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
          Rep
            MovSB
         {$EndIf} {Faster}
          @Exit:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Length
        Mov Dx, Bank
        JCxZ @Exit
        Push Ds
        LEs Di, Source
        LDs Si, Destination
        @Loop1:
        MovSB
        Test Si, Si
        JNZ @Over
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over1
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over1:
        XOr Bx, Bx
        Int $10
        @Over:
        Loop @Loop1
        Pop Ds
        LEs Si, Self
        Mov [ Es:Si ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Get_Line';
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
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
          JRCxZ @Exit
          Rep
            MovSQ
         {$Else}
          Rep
            MovSB
         {$EndIf} {Faster}
          @Exit:
        End [ 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          Cmp R0, #0
          BLE .LDone
          LdR R1, Destination
          LdR R2, Source
          .Loop:
          LdRB R3, [ R1 ], #1
          StRB R3, [ R2 ], #1
          SubS R0, R0, #1
          BGt .Loop
          .LDone:
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Length
          LdR X1, Destination
          LdR X2, Source
          Cmp W0, WZR
          B.LE .LDone
          TBZ W0, #0, .LOver1
          LdRB W3, [ X1 ], #1
          StRB W3, [ X2 ], #1
          Sub W0, W0, #1
          .LOver1:
          TBZ W0, #1, .LOver2
          LdRH W3, [ X1 ], #2
          StRH W3, [ X2 ], #2
          Sub W0, W0, #2
          .LOver2:
          TBZ W0, #2, .LOver3
          LdR W3, [ X1 ], #4
          StR W3, [ X2 ], #4
          Sub W0, W0, #4
          .LOver3:
          TBZ W0, #3, .LOver4
          LdR X3, [ X1 ], #8
          StR X3, [ X2 ], #8
          Sub W0, W0, #8
          .LOver4:
          CBZ W0, .LDone
          .Loop:
          LdP X3, X4, [ X1 ], #16
          StP X3, X4, [ X2 ], #16
          SubS W0, W0, #16
          B.Gt .Loop
          .LDone:
        End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Count := 1;
        While Count <= Length do
          Begin
            Destination_Stuff[ Count ] := Source_Stuff[ Count ];
            Inc( Count );
            If ( Pointer_Remap( Addr( Source_Stuff[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal get.

    This procedure read the pixel black off the
    screen and returns it in the image structure
    from the predetermined location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Get( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                             NX_Area, Amount: Integer_Type; Bank: Word_Type );
      Const
        Title = 'VESA_Screen_Type.Internal_Get';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Get_Line( Area[ Position ], Hold^, Number, Bank, Video_Read_Window, Video_Write_Window );
            Get_Next_Address( Hold, Bank );
            Inc( Position, NX_Area );
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  VESA screen type - Internal get image.

    This method attempts to read the image area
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
        Bank: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > VESA_Max_X
          then
            Right := VESA_Max_X;
        If Bottom > VESA_Max_Y
          then
            Bottom := VESA_Max_Y;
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
        Hold := Get_Address( Top, Left, Bank );
        Internal_Get( Image.Image_Area^, Hold, Succ( Right - Left ), 1, Image.X_Area, Bottom - Top, Bank );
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

    Procedure VESA_Screen_Type.Put_Line( Var Source, Destination; Length, Bank: Word_Type;
                                         MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
        Count := 1;
        While Count <= Length do
          Begin
            If Source_Stuff[ Count ] <> 0
              then
                Destination_Stuff[ Count ] := Source_Stuff[ Count ];
            Inc( Count );
            If ( Pointer_Remap( Addr( Destination_Stuff[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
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
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Length
        Mov Dx, Bank
        JCxZ @Exit
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        @My_Loop:
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        @CheckBank:
        Test Di, Di
        JNZ @Over2
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over1
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over1:
        XOr Bx, Bx
        Int $10
        @Over2:
        Loop @My_Loop
        Jmp @Finished
        @Over:
        Inc Di
        Jmp @CheckBank
        @Finished:
        Pop Ds
        LEs Si, Self
        Mov [ Es:Si ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
      Var
        Source_Stuff: BImage_Type absolute Source;
        Destination_Stuff: BImage_Type absolute Destination;
        Count: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef AMD64}
        Asm
          XOr RCx, RCx
          ClD
          Mov ECx, Length
          Mov RSi, Source
          JRCxZ @Finished
          Mov RDi, Destination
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
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LOut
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
        Count := 1;
        While Count <= Length do
          Begin
            If Source_Stuff[ Count ] <> 0
              then
                Destination_Stuff[ Count ] := Source_Stuff[ Count ];
            Inc( Count );
            If ( Pointer_Remap( Addr( Destination_Stuff[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VESA_Screen_Type.Put_Line finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal put.

    This procedure attempts to copy the given
    image to the screen (skipping the transparent
    pixels) at the specified location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Put( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                             NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                             MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Const
        Title = 'VESA_Screen_Type.Internal_Put';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Put_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Const
        Title = 'VESA_Screen_Type.Internal_Put';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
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
          !Over:
          Inc EDi
          Loop !My_Repeat
         {$EndIf} {Faster}
          !Finished:
         { Position := Position + NX_Area }
          Pop ESi
         { Get_Next_Address( Hold ) }
          Mov EAx, Bytes_Per_Scan_Line
          Add ESi, NX_Area
          Add Hold, EAx
         { Dec( Amount ) }
          Dec dword ptr Amount
         { Until Amount <= 0 }
          JG !Bigloop
          !Exit:
        End;
       {$Else}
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
         { Position := Position + NX_Area }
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
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        ClD
        Cmp Number, 0
        Mov Dx, Bank
        JE @Quit
        LDs Si, Area
        Add Si, Position
        Dec Si
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Si
       { Put_Line( Area[ Position ], Hold^, Number, Bank ) }
        Mov Cx, Number
        LEs Di, Hold
       {$IfDef Faster}
        Push Cx
        Add Cx, Di
        Pop Cx
        JNC @Faster_Method
        @Loop1:
        LodSB
        Test Al, Al
        JZ @Over1
        StoSB
        @CheckBank:
        Test Di, Di
        JNZ @Over2
        Push Ds
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Over2:
        Loop @Loop1
        Jmp @Finished
        @Over1:
        Inc Di
        Jmp @CheckBank
        @Faster_Method:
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
        @Finished:
       {$Else}
        @Around:
        LodSB
        Test Al, Al
        JZ @Over
        StoSB
        Jmp @Check_Bank
        @Over:
        Inc Di
        @Check_Bank:
        Test Di, Di
        JNZ @Over2
        Push Ds
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Over2:
        Loop @Around
       {$EndIf} {Faster}
       { Get_Next_Address( Hold, Bank ) }
        Mov Ax, Bytes_Per_Scan_Line
        Add word ptr Hold, Ax
        JNC @Skip_switch
        Inc Bank
        Cmp Dx, Bank
        JE @Skip_switch
        Push Ds
        Mov Al, MVideo_Read_Window
        Mov Dx, Bank
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over11
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over11:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Skip_switch:
       { Position := Position + X_Area }
        Pop Si
        Add Si, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JG @Big_Loop
        @Quit:
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Internal_Put';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
{ Note: This code doesn't switch banks }
        Asm
         { If Amount > 0 then }
          Cmp Amount, 0
          Mov RSi, Area
          JE @Exit
          Mov EAx, Position
          Mov R8d, NX_Area
          LEA RAx, [ EAx - 1 ]
          Mov R9d, Bytes_Per_Scan_Line
          Mov R10d, Number
          Add RSi, RAx
          LEA R8, [ R8d ]
          LEA R9, [ R9d ]
          Mov R11, 16
         { Repeat }
          ClD
          @Bigloop:
          Mov RDx, RSi
         { Put_Line( Area[ Position ], Hold^, Number ) }
          LEA RCx, [ R10d ]
          Mov RDi, Hold
          @My_Repeat:
         {$IfDef Faster}
         { This code does the processing 16 bytes at a time }
          Cmp RCx, R11
          JLE @Single
          MovDQU Xmm0, [ RSi ]
          MovDQU Xmm1, [ RDi ]
          PXOr Xmm2, Xmm2
          PCmpEqB Xmm2, Xmm0
          VPAndN Xmm0, Xmm2, Xmm0
          PAnd Xmm1, Xmm2
          POr Xmm1, Xmm0
          Add RSi, R11
          MovDQU [ RDi ], Xmm1
          Add RDi, R11
          Sub RCx, R11
          JG @My_Repeat
          JZ @Finished
         { This code does the processing a single byte at a time }
          @Single:
          LodSB
          Test Al, Al
          JZ @Over
          Mov [ RDi ], Al
          @Over:
          Inc RDi
          Loop @My_Repeat
         {$Else}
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
         { Position := Position + NX_Area }
          Mov RSi, RDx
         { Get_Next_Address( Hold ) }
          Add Hold, R9
          Add RSi, R8
         { Dec( Amount ) }
          Dec Amount
         { Until Amount <= 0 }
          JG @Bigloop
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
              'R9', 'R10', 'R11', 'Xmm0', 'Xmm1', 'Xmm2' ];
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
          LdR X2, Hold
          Add X4, X4, X5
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
            Put_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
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
        Bank,
        First: Word_Type;
        Adjustment: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform calculations }
        Right := Pred( Left + Image.X_Area );
        Bottom := Pred( Top + Image.Y_Area );
        If Right > VESA_Max_X
          then
            Right := VESA_Max_X;
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              First := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            First := 1;
        If Bottom > VESA_Max_Y
          then
            Bottom := VESA_Max_Y;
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
              Hold := Get_Address( Top, Left, Bank );
              Internal_Put( Image.Image_Area^, Hold, Length, First, Image.X_Area, Height,
                            Bank, X_Area, Video_Read_Window, Video_Write_Window );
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

    Procedure VESA_Screen_Type.Exchange_Line( Var Source, Destination; Length, Bank: Word_Type;
                                              MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Const
        Title = 'VESA_Screen_Type.Exchange_Line';
      Var
        My_Source: BImage_Type absolute Source;
        My_Destination: BImage_Type absolute Destination;
        Count: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Count := 1;
        While Count <= Length do
          Begin
            If ( My_Source[ Count ] <> 0 ) and ( My_Destination[ Count ] <> 0 )
              then
                Begin
                  Temporary := My_Source[ Count ];
                  My_Source[ Count ] := My_Destination[ Count ];
                  My_Destination[ Count ] := Temporary;
                End;
            Inc( Count );
            If ( Pointer_Remap( Addr( My_Destination[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Const
        Title = 'VESA_Screen_Type.Exchange_Line';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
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
          Mov Ah, [ EDi ]
          Test Ah, Ah
          JZ !Over
          Mov [ EDi ], Al
          Mov [ ESi ], Ah
          !Over:
          Inc EDi
          Inc ESi
          Loop !Around
          !Exit:
        End;
       {$Else}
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
          Mov Ah, [ EDi ]
          Test Ah, Ah
          JZ @Over
          Mov [ EDi ], Al
          Mov [ ESi ], Ah
          @Over:
          Inc EDi
          Inc ESi
          Loop @Around
          @Exit:
          PopAD
        End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Length
        Mov Dx, Bank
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
        JNZ @Over3
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        XOr Bx, Bx
        Int $10
        @Over3:
        Loop @Around
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Exchange_Line';
      Var
        My_Source: BImage_Type absolute Source;
        My_Destination: BImage_Type absolute Destination;
        Count: Word_Type;
        Temporary: Image_Element;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
{ Note: This code doesn't switch banks }
        Asm
          XOr RCx, RCx
          ClD
          Mov ECx, Length
          Mov RSi, Source
          JRCxZ @Exit
          Mov RDi, Destination
          @Around:
          Mov Al, [ RSi ]
          Test Al, Al
          JZ @Over
          Mov Ah, [ RDi ]
          Test Ah, Ah
          JZ @Over
          Mov [ RDi ], Al
          Mov [ RSi ], Ah
          @Over:
          Inc RDi
          Inc RSi
          Loop @Around
          @Exit:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Length
          LdR R1, Source
          LdR R2, Destination
          Cmp R0, #0
          BLE .LOut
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
          LdR X1, Source
          LdR X2, Destination
          Cmp W0, WZR
          B.LE .LOut
          .Loop:
          LdRB W3, [ X1 ]
          LdRB W4, [ X2 ]
          CBZ W3, .LOver
          CBZ W4, .LOver
          StRB W3, [ X2 ], #1
          StRB W4, [ X1 ], #1
          SubS W0, W0, #1
          B.Gt .Loop
          B .LOut
          .LOver:
          Add X1, X1, #1
          Add X2, X2, #1
          SubS W0, W0, #1
          B.Gt .Loop
          .LOut:
        End [ 'W0', 'X1', 'X2', 'W3', 'W4' ];
       {$Else}
        Count := 1;
        While Count <= Length do
          Begin
            If ( My_Source[ Count ] <> 0 ) and ( My_Destination[ Count ] <> 0 )
              then
                Begin
                  Temporary := My_Source[ Count ];
                  My_Source[ Count ] := My_Destination[ Count ];
                  My_Destination[ Count ] := Temporary;
                End;
            Inc( Count );
            If ( Pointer_Remap( Addr( My_Destination[ Count ] ) ) and $FFFF ) = 0
              then
                Begin
                  Inc( Bank );
                  Switch_Banks( Bank );
                End;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {Optimize}

(*************************************************

  Procedure:  VESA screen type - Internal exchange.

    This procedure attempts to exchange the image
    pixels with those on the screen taking care to
    skip transparent ones at the pre-determined
    location.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Exchange( Var Area: BImage_Type; Hold: Pointer; Number, Position: Word_Type;
                                                  NX_Area, Amount: Integer_Type; Bank, Bytes_Per_Scan_Line: Word_Type;
                                                  MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfNDef Optimize}
      Const
        Title = 'VESA_Screen_Type.Internal_Exchange';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
      Const
        Title = 'VESA_Screen_Type.Internal_Exchange';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
       {$IfDef SpeedPascal}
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
         { Exchange_Line( Area[ Position ], Hold^, Number, Bank, Video_Read_Window, Video_Write_Window ) }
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
         { Position := Position + NX_Area }
          Pop ESi
         { Get_Next_Address( Hold, Bank ) }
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
         { Exchange_Line( Area[ Position ], Hold^, Number, Bank, Video_Read_Window, Video_Write_Window ) }
          Mov ECx, Number
          Mov EDi, Hold
         {$IfDef Faster}
          ShR ECx, 1
          JNC @Start_Main
          Mov Al, [ ESi ]
          Mov Bl, [ EDi ]
          Test Al, Al
          JZ @Over
          Test Bl, Bl
          JZ @Over
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          @Over:
          Inc ESi
          Inc EDi
          @Start_Main:
          JECxZ @Finished
          @Around:
          Mov Ax, [ ESi ]
          Mov Bx, [ EDi ]
          Test Al, Al
          JZ @Over1
          Test Bl, Bl
          JZ @Over1
          Test Ah, Ah
          JZ @Over2
          Test Bh, Bh
          JZ @Over2
          Mov [ ESi ], Bx
          StoSW           { Mov [ EDi ], Ax, Add EDi, 2 }
          Add ESi, 2
          Loop @Around
          Jmp @Finished
          @Over2:
          Mov [ ESi ], Bl
          Mov [ EDi ], Al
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
          Mov [ ESi ], Bh
          Mov [ EDi ], Ah
          @Over3:
          Inc ESi
          Inc EDi
          Loop @Around
         {$Else}
          @Around:
          Mov Al, [ ESi ]
          Mov Bl, [ EDi ]
          Test Al, Al
          JZ @Over
          Test Bl, Bl
          JZ @Over
          Mov [ EDi ], Al
          Mov [ ESi ], Bl
          @Over:
          Inc ESi
          Inc EDi
          Loop @Around
         {$EndIf} {Faster}
          @Finished:
         { Position := Position + NX_Area }
          Pop ESi
         { Get_Next_Address( Hold, Bank ) }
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
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Push Ds
        Cmp Number, 0
        Mov Dx, Bank
        JE @Quit
        LEs Di, Area
        Add Di, Position
        Dec Di
       { While Amount > 0 do }
        Cmp Amount, 0
        JLE @Quit
        @Big_Loop:
        Push Di
       { Exchange_Line( Area[ Position ], Hold^, Number, Bank ) }
        Mov Cx, Number
        LDs Si, Hold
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
        Inc Si
        Inc Di
        @Check_Bank:
        Test Si, Si
        JNZ @Over2
        Push Ds
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Over2:
        Loop @Around
        @Finished:
       { Get_Next_Address( Hold, Bank ) }
        Mov Ax, Bytes_Per_Scan_Line
        Add word ptr Hold, Ax
        JNC @Skip_switch
        Inc Bank
        Cmp Dx, Bank
        JE @Skip_switch
        Push Ds
        Mov Al, MVideo_Read_Window
        Mov Dx, Bank
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over11
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over11:
        Mov Bx, 0
        Int $10
        Pop Ds
        @Skip_switch:
       { Position := Position + NX_Area }
        Pop Di
        Add Di, NX_Area
       { Dec( Amount ) }
        Dec Amount
        JG @Big_Loop
        @Quit:
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
      End;
     {$Else}
      Const
        Title = 'VESA_Screen_Type.Internal_Exchange';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
{ Note: This code doesn't switch banks }
        Asm
         { If Amount > 0 then }
          Cmp Amount, 0
          JLE @Exit
          Cmp Number, 0
         { Repeat }
          Mov RSi, Area
          JLE @Exit
          Mov EAx, Position
          LEA RAx, [ EAx - 1 ]
          Mov R9d, Bytes_Per_Scan_Line
          Mov R10d, Number
          LEA R9, [ R9d ]
          Add RSi, RAx
          ClD
          @BigLoop:
          Mov R8, RSi
         { Exchange_Line( Area[ Position ], Hold^, Number, Bank, Video_Read_Window, Video_Write_Window ) }
          Mov RDi, Hold
          LEA RCx, [ R10d ]
         {$IfDef Faster}
          ShR RCx, 1
          JNC @Start_Main
          Mov Al, [ RSi ]
          Mov Bl, [ RDi ]
          Test Al, Al
          JZ @Over
          Test Bl, Bl
          JZ @Over
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          @Over:
          Inc RDi
          Inc RSi
          @Start_Main:
          JRCxZ @Finished
          @Around:
          Mov Ax, [ RSi ]
          Mov Bx, [ RDi ]
          Test Al, Al
          JZ @Over1
          Test Bl, Bl
          JZ @Over1
          Test Ah, Ah
          JZ @Over2
          Test Bh, Bh
          JZ @Over2
          Mov [ RSi ], Bx
          StoSW                 { Mov [ RDi ], Ax; LEA RDi, [ RDi + 2 ] }
          LEA RSi, [ RSi + 2 ]
          Loop @Around
          Jmp @Finished
          @Over2:
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          LEA RDi, [ RDi + 2 ]
          LEA RSi, [ RSi + 2 ]
          Loop @Around
          Jmp @Finished
          @Over1:
          Inc RDi
          Inc RSi
          Test Ah, Ah
          JZ @Over3
          Test Bh, Bh
          JZ @Over3
          Mov [ RDi ], Ah
          Mov [ RSi ], Bh
          @Over3:
          Inc RDi
          Inc RSi
          Loop @Around
         {$Else}
          @Around:
          Mov Al, [ RSi ]
          Mov Bl, [ RDi ]
          Test Al, Al
          JZ @Over
          Test Bl, Bl
          JZ @Over
          Mov [ RDi ], Al
          Mov [ RSi ], Bl
          @Over:
          Inc RSi
          Inc RDi
          Loop @Around
         {$EndIf} {Faster}
          @Finished:
         { Position := Position + NX_Area }
          Mov RSi, R8
         { Get_Next_Address( Hold, Bank ) }
          Mov EBx, NX_Area
          Add Hold, R9
          LEA RBx, [ EBx ]
          Add RSi, RBx
         { Dec( Amount ) }
          Dec Amount
         { Until Amount < 0 }
          JG @BigLoop
          @Exit:
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
       {$Else}
        While Amount > 0 do
          Begin
            Exchange_Line( Area[ Position ], Hold^, Number, Bank, MVideo_Read_Window, MVideo_Write_Window );
            Get_Next_Address( Hold, Bank );
            Position := Position + NX_Area;
            Dec( Amount );
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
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
        Bank: Word_Type;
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
        If Right > VESA_Max_X
          then
            Right := VESA_Max_X;
        Adjustment := Left < VESA_Min_X;
        If Adjustment
          then
            Begin
              My_Data.Position := 1 - Pred( Left );
              Left := VESA_Min_X;
            End
          else
            My_Data.Position := 1;
        If Bottom > VESA_Max_Y
          then
            Bottom := VESA_Max_Y;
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
        My_Data.Hold := Get_Address( Top, Left, Bank );
        My_Data.Bank := Bank;
        My_Data.Visible := True;
        My_Data.Length := Succ( Right - Left );
        If Adjustment
          then
            Dec( My_Data.Length );
       { Exchange the image }
        With My_Data do
          If ( Height > 0 ) and ( Length > 0 )
            then
              Internal_Exchange( Image.Image_Area^, Hold, Length, Position, My_Data.X_Area, Height,
                                 Bank, Self.X_Area, Video_Read_Window, Video_Write_Window );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;


(***********************************************************

  Function:  VESA screen type - Draw horizontal line.

    This function draws a horizontal line of the specified
    color pixels on the screen at the specified coordinates.
    It returns zero if successful, otherwise an error code,

***********************************************************)

    Function VESA_Screen_Type.Draw_Horizontal_Line( Left, Top, Right, Color: LongInt ): Integer_Type;
      Const
        Title = 'VESA_Screen_Type.Draw_Horizontal_Line';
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
             { Single length pixel }
              My_Result := Plot_Pixel( Left, Top, Color );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'VESA8.' + Title + ': Plot_Pixel error', My_Result );
                   {$EndIf}
                  End;
            End
          else
            If Extra_Data <> Nil
              then
                Begin
                 { Draw the line }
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

  Function:  VESA screen type - Internal quick replace image.

    This function attempts to quickly exchange the image
    that was previously exchanged with it using the already
    calculated information to reduce overhead.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Function VESA_Screen_Type.Internal_Quick_Replace_Image( Var Last_Data: Quick_Object ): Integer_Type;
      Const
        Title = 'VESA_Screen_Type.Internal_Quick_Replace_Image';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Last_Data do
          Begin
           { Exchange the image }
            Switch_Banks( Bank );
            Internal_Exchange( BImage_Type( Area^ ), Hold, Length, Position, Last_Data.X_Area,
                               Height, Bank, Self.X_Area, Video_Read_Window, Video_Write_Window );
          End;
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
        Bank: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Get_Address( Row, Left, Bank );
        Put_Destination( Data, Where^, Succ( Right - Left ), Bank, Video_Write_Window );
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

    Procedure VESA_Screen_Type.Store( Var Destination; Length: Word_Type; Data: Byte; Bank: Word_Type;
                                      MVideo_Read_Window, MVideo_Write_Window: Byte );
     {$IfDef Intel16}
      Assembler;
      Asm
        ClD
        Mov Cx, Length
        Mov Dx, Bank
        JCxZ @Exit
        Push Ds
        LEs Di, Destination
        Mov Al, Data
        Push Cx
        Add Cx, Di
        Pop Cx
        JNC @Short_Store
        @Loop1:
        StoSB
        Test Di, Di
        JNZ @Over1
        Mov Al, MVideo_Read_Window
        Inc Dx
        Cmp Al, MVideo_Write_Window
        Mov Ax, $4F05
        JE @Over10
        Mov Bx, 1
        Int $10
        Mov Ax, $4F05
        @Over10:
        Mov Bx, 0
        Int $10
        Mov Al, Data
        @Over1:
        Loop @Loop1
        Jmp @Finished
        @Short_Store:
        ShR Cx, 1
        JNC @Skip_Byte
        StoSB
        @Skip_Byte:
        JCxZ @Finished
        Mov Ah, Al
        Rep
          StoSW
        @Finished:
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'VESA_Screen_Type.Store';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
        FillChar( Destination, Length, Data );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

(*************************************************

  Procedure:  VESA screen type - put destination.

    This procedure moves the data from the source
    to the destination using the VESA screen.

*************************************************)

    Procedure VESA_Screen_Type.Put_Destination( Var Source, Destination; Length,
                                                Bank: Word_Type; MVideo_Write_Window: Byte );
     {$IfDef Intel16}
      Assembler;
      Var
        Bank_Switch: Boolean;
      Asm
        ClD
        Mov Cx, Length
        Mov Bank_Switch, False
        JCxZ @Exit
        Mov Dx, Bank
        Push Ds
        LEs Di, Destination
        LDs Si, Source
        Push Cx
        Add Cx, Di
        Pop Cx
        JNC @Short_Put
        @My_Loop:
        MovSB
        Test Di, Di
        JNZ @Over1
        Inc Dx
        Mov Bh, 0
        Mov Bl, MVideo_Write_Window
        Mov Ax, $4F05
        Int $10
        Mov Bank_Switch, True
        @Over1:
        Loop @My_Loop
        Cmp Bank_Switch, False
        JE @Over2
        Mov Dx, Bank
        Mov Bh, 0
        Mov Bl, MVideo_Write_Window
        Mov Ax, $4F05
        Int $10
        @Over2:
        Jmp @Finished
        @Short_Put:
        ShR Cx, 1
        JNC @Skip_Byte
        MovSB
        @Skip_Byte:
        JCxZ @Finished
        Rep
          MovSW
        @Finished:
        Pop Ds
        LEs Di, Self
        Mov [ Es:Di ].VESA_Screen_Type.Screen_Window_Bank, Dx
        @Exit:
      End;
     {$Else}
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'VESA_Screen_Type.Put_Destination';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{ Note: This code doesn't switch banks }
        Move( Source, Destination, Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}

{$IfDef MSDOS}

(*************************************************

  Procedure:  VESA screen type - Internal put pixel.

    This procedure takes care of the task of
    putting a pixel of the specified color in the
    location defined by the supplied coordinates.

*************************************************)

    Procedure VESA_Screen_Type.Internal_Put_Pixel( X, Y, Color: LongInt );
      Const
        Title = 'VESA_Screen_Type.Internal_Put_Pixel';
      Var
        Where: Pointer;
        Bank: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Y < Y_Area ) and ( X < X_Area ) and ( Y >= 0 ) and ( X >= 0 )
          then
            Begin
              Where := Get_Address( Y, X, Bank );
              Put_Destination( Color, Where^, 1, Bank, Video_Write_Window );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{$EndIf} {MSDOS}

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'VESA8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'VESA8.Txt', 'Unit starting' );
   {$EndIf}
    If SizeOf( Pointer_Remap ) <> SizeOf( Pointer )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'VESA8: Pointer_Remap size mis-match!' );
         {$EndIf}
         {$IfDef Trace}
          TWriteLn( Trace_File, 'VESA8: Pointer_Remap size matchup error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'VESA8: Pointer_Remap size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'VESA8 started' );
   {$EndIf}
  End.



