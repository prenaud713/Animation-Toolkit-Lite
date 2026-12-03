(*****************************************************************************

  OS2 Support
    Unit version 3.05

  This unit acts as a go between between the OS/2 operating system and
    the various compilers.  Any type of system calls that the compiler
    doesn't support, are included here and are accessable only by special
    functions.  In this manner the functions themselves can handle any special
    requirements that the operating system needs to call them.

  It also initializes the pointer system to operate under OS/2.

  Purpose:
    This unit adds support to the other units under OS/2.
    It opens the pointer system ( Mouse ) and closes it.
    This unit was developed while I was a beta-tester for SpeedPascal/2
    before the standard OS/2 units were completed.  It's not really necessary
    anymore, but I still include it for completeness

  Features:
    Automatically attempts to load in the function calls for the program so
      that further action is unnecessary.
    Automatically takes care of the mouse pointer for the session.

  Limitations:
    Limited error checking.
    Attempting to capture scroll wheel events through the mouse system is
      futile.  It appears that mouse driver puts that event directly in the
      kbd queue.

  Versions:
    1.00 - Initial code module.
    1.10 - Added additional routines.
    1.20 - Added additional graphic support routines.
    1.30 - Updated code for Sibyl.
    1.40 - Added code for multiple tries.
    2.00 - Updated code to support mouse in FullScreen mode.
    2.10 - Fixed a few errors.
    2.20 - Updated code for virtual pascal.
    2.30 - Updated code to support FreePascal
             Free Pascal has some goofy syntax that requires the complete
             routines headers to be declared in both the interface and
             implementation sections.
    3.00 - Updated code to pass error codes back through the calls.
    3.01 - Updated code to compile with newer Free Pascal compilers.
    3.02 - Added minor improvements.
    3.03 - Updated code for tracing.
    3.04 - Minor updates.
    3.05 - Changes for the mouse system.

  Compilers:
    Speed Pascal/2 version 1.5x
    Visual Pascal version 2.1+
    Sibyl version 2.0+
    Free Pascal version 1.0.6+

  Systems:
    IBM OS/2, EComStation

  Copyright 2020-2024, 2015, 2002-2003, 1996 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
  IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit OS2Supp;

 { Determine which compiler is building. }
  {$I Compiler}

  Interface

   {$IfNDef OS2}
    For OS/2 or EComStation only.
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Const
     { Defines the maximum number of devices available per driver query. }
      Max_Query_Amount = 100;
     { Defines limits to loops }
      Maximum_Tries = 1000;

     { This sets the mouse reporting mask }
      ResetMask = True;

     { This displays the mouse as the mouse system starts }
      Actuallize_Mouse = False;

     {$IfNDef SpeedPascal}
      ApplicationType: LongInt = 0;
     {$EndIf}

    Type
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$EndIf}

     { These structures are used internally - DO NOT CHANGE! }
      Data_Type = packed Array [ 1..16 ] of Char;
      Name_Type = packed Array [ 1..32 ] of Char;
      Description_Type = packed Array [ 1..64 ] of Char;
     { This struction holds the information returned from a device query.
       Note that in the cooresponding arrays, the information matches each other. }
      Device_Query_Type = packed Record
                            Names: packed Array [ 1..Max_Query_Amount ] of Name_Type;
                            Description: packed Array [ 1..Max_Query_Amount ] of Description_Type;
                            Data: packed Array [ 1..Max_Query_Amount ] of Data_Type;
                          End;

     { This record holds data used by a couple of the video routines. }
      Mode_Information_Type = packed Record
                                Record_Length: Word;
                                Type_Mask: Byte;
                               { Bit 0 set = Monochrome/Other }
                               { Bit 1 set = Graphics/Text }
                               { Bit 2 set = Color Burst/Off }
                               { Bit 3 set = Native Mode/VGA comp }
                                Bits_Per_Pixel: Byte; { Note 0 = Text }
                                Text_Columns,
                                Text_Rows,
                                Horizontal_Resolution,
                                Vertical_Resolution: Word;
                                Attribute_Format,
                                Attribute_Number: Byte;
                                Buffer_Address: Pointer;
                                Buffer_Length,
                                Full_Buffer_Size,
                                Partual_Buffer_Size: LongWord;
                                Extended_Pointer: Pointer;
                              End;

    Var
     { This flag is set to true if the mouse is available for use. }
      Mouse_Available: Boolean;

     { This variable holds the total number of available mouse buttons. }
      Mouse_Buttons: Word;

(***************************************

  Function:  Video write cell.

    This function attempts to write the
    data on the screen.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function VideoWriteCell( Var CellData; Length: LongWord; Row, Column: LongWord ): LongInt;

(***************************************

  Function:  Video read cell.

    This function attempts to read the
    data on the screen.  It returns the
    error code if it fails, otherwise
    zero is returned.

***************************************)

    Function VideoReadCell( Var CellData; Length: Word; Row, Column: LongWord ): LongInt;

(***************************************

  Function:  Video scroll up.

    This function attempts to scroll the
    specified screen region upwards.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function VideoScrollUp( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;

(***************************************

  Function:  Video scroll down.

    This function attempts to scroll the
    specified screen region downwards.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function VideoScrollDown( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;

(***************************************

  Function:  Video scroll left.

    This function attempts to scroll the
    specified screen region leftwards.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function VideoScrollLeft( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;

(***************************************

  Function:  Video scroll right.

    This function attempts to scroll the
    specified screen region rightwards.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function VideoScrollRight( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;

(***************************************

  Function:  Video write attribute.

    This function attempts to change the
    specified attributes on the screen.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function VideoWriteAttribute( Var Attribute: Byte; Length: LongWord; Row, Column: LongWord ): LongInt;

(***************************************

  Function:  Video get mode.

    This function polls the video system
    for information about the current
    video mode.

***************************************)

    Function Video_Get_Mode( Var Mode_Information: Mode_Information_Type ): Boolean;

(***************************************

  Function:  Video set mode.

    This function sets the video system
    as specified.

***************************************)

    Function Video_Set_Mode( Var Mode_Information: Mode_Information_Type ): Boolean;

(***************************************

  Function:  Video set color register.

    This function sets the requested
    color register for the video system.
    It returns zero if successful, an
    error code otherwise.

***************************************)

    Function Video_Set_Color_Register( Index: Word; Red, Blue, Green: Byte ): LongInt;

(***************************************

  Function:  Mouse poll position.

    This function returns the current
    location of the pointer on the
    screen.  It will also scroll the
    windowed screen to the pointer
    location if it's not directly on.
    It returns true if successful, an
    error code otherwise.

***************************************)

    Function Mouse_Poll_Position( Var Row, Column: Word ): LongInt;

(***************************************

  Function:  Mouse set position.

    This function sets the current
    location of the pointer on the
    screen.  It will also scroll the
    windowed screen to the pointer
    location if it's not directly on.
    It returns true if successful,
    otherwise an error code.

***************************************)

    Function Mouse_Set_Position( Row, Column: Word ): LongInt;

(***************************************

  Procedure:  Mouse set all.

    This procedure sets the current
    location of the pointer on the
    screen.  It will also scroll the
    windowed screen to the pointer
    location if it's not directly on.
    It returns zero if successful,
    otherwise an error code.

****************************************)

    Function Mouse_Set_All( Row, Column: Word; Button1, Button2, Button3: Boolean ): LongInt;

(***************************************

  Function:  Mouse poll queue.

    This function returns the current
    information from the mouse queue.
    It's the preferred method of polling
    the mouse system.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Mouse_Poll_Queue( Var Row, Column: Word; Var Button1, Button2, Button3: Boolean ): LongInt;

(***************************************

  Function:  Mouse hide pointer.

    This function surpresses the mouse
    pointer drawing routine.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Mouse_Hide_Pointer: LongInt;

(***************************************

  Function:  Mouse display pointer.

    This function allows the mouse
    pointer to be drawn on the screen.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Mouse_Display_Pointer: LongInt;

(***************************************

  Function:  Mouse reset.

    This routine resets the mouse to the
    current display coordinates as
    given.  It returns zero if success-
    ful, otherwise an error message.

***************************************)

    Function Mouse_Reset( Left, Top, Right, Bottom: Word ): LongInt;

(***************************************

  Procedure:  Change error handling.

    This procedure alters the method the
    operating system handles the error
    reporting.  Be very careful when
    changing this.

***************************************)

    Procedure Change_Error_Handling( Exception_Popups, Fail_Popups: Boolean );

(***************************************

  Function:  Suspend other threads.

    This function suspends all other
    threads in the current session until
    it's cooresponding counterpart is
    called.  Use this only for critical
    situations. It returns false on
    overflow.

***************************************)

    Function Suspend_Other_Threads: Boolean;

(***************************************

  Function:  Resume other threads.

    This function resumes the suspension
    caused by it's counterpart Suspend
    other threads.  Returns false if a
    problem occurs.

***************************************)

    Function Resume_Other_Threads: Boolean;

(***************************************

  Function:  Get thread number.

    This function returns a number
    identifying the current thread.

***************************************)

    Function Get_Thread_Number: LongWord;

(***************************************

  Procedure:  Beep.

    This routine produces a system
    sound. It may not be the sound you
    expect.

***************************************)

   {$IfDef VirtualPascal}
    Procedure Beep( Frequency, Duration: LongInt );
   {$EndIf}

(***************************************

  Procedure:  Dump mode information.

    This routine writes out a list of
    the mode information into the given
    file.

***************************************)

    Procedure Dump_Mode_Information( Var Output_File: Text; Data: Mode_Information_Type );

{----------------------------------------------------------------------------}

  Implementation

   { Defines direct DLL links - This was necessary for earlier versions of SpeedPascal/2 }
    {$UnDef DirectLinks}
    {$Define noDirectLinks}

   { Generates tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional tracing code }
    {$UnDef Trace2}
    {$Define noTrace2}

   { Generates additional code for debugging. }
    {$UnDef Debug}
    {$Define noDebug}

   { When active generates additional debugging code }
    {$Define ErrorDialog}

   { turn off ErrorDialog if using SpeedPascal - Circular unit references }
    {$IfDef SpeedPascal}
     {$UnDef ErrorDialog}
    {$EndIf}

    Uses
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfNDef DirectLinks}
      DOS,
     {$IfDef SpeedPascal}
      BseDos,
      BseSub,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      VPSysLow,
      OS2Base,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      DosCalls,
      MouCalls,
      VioCalls,
     {$EndIf} {FP}
     {$EndIf} {DirectLinks}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

    Const
      Mouse_Top: Word = 0;
      Mouse_Left: Word = 0;
      Mouse_Right: Word = 79;
      Mouse_Bottom: Word = 24;
      Video_Handle: LongWord = 0;

     { These define OS/2 error codes }
      No_Device = 385;
      Mouse_Detached = 466;
      No_Console = 501;
      Extended_SG = 505;
      Invalid_Parameter = 387;
      No_Data = 393;
      Semaphore_TimeOut = 121;
      Invalid_Pointer = 390;

    Type
     { The following structures are used internally - DO NOT CHANGE! }

     { This record defines the pointer location type for the pointer location system calls. }
      Pointer_Location_Type = packed Record
                                Row,
                                Col: Word;
                              End;

     { This record defines the control beginning for the pointer shape system calls. }
      Pointer_Shape_Type = packed Record
                             Total_Length,
                             Column,
                             Row,
                             Column_Offset,
                             Row_Offset: Word;
                           End;

     { This record defines the data structure for the mouse event queue poll procedures. }
      Mouse_Event_Information_Type = packed Record
                                       FS: Word;
                                       Time: LongWord;
                                       Row,
                                       Col: Word;
                                     End;

     { This record defines the data structure for the mouse queue information poll procedure. }
      Mouse_Queue_Information_Type = packed Record
                                       Number_Of_Queue_Elements,
                                       Maximum_Number_Of_Queue_Elements: Word;
                                     End;

     { This record defines the data structure for the mouse pointer drawing clipping routine. }
      Pointer_Exclude_Rectangle_Type = packed Record
                                         Top,
                                         Left,
                                         Bottom,
                                         Right: Word;
                                       End;

     { This record defines the data structure for the video configuration polling procedure. }
      Configuration_Data_Type = packed Record
                                  Record_Length,
                                  Adaptor_Type,
                                  Display_Type: Word;
                                  Adaptor_Memory: LongWord;
                                  Configuration_Number,
                                  VDH_Version,
                                  Flags: Word;
                                  Extra: packed Array[ 1..100 ] of byte;
                                End;

     { This defines a character/attribute cell }
      Cell_Type = packed Record
                    Character: Char;
                    Attribute: Byte;
                  End;

     { Used with VioGetState for reading color registers }
      Color_Register_Type = packed Record
                              Red,
                              Green,
                              Blue: Byte;
                            End;
      Color_Register_Array_Type = packed Array[ 0..255 ] of Color_Register_Type;
      Video_Color_Register_Type = packed Record
                                    Record_Length,
                                    aType,
                                    FirstColorReg,
                                    NumColorRegs: Word;
                                    ColorRegAddr: Pointer;
                                  End;

     {$IfDef Sibyl}
      PTiB = ^TIB;
      PTiB2 = ^TIB2;
      PPiB = ^PIB;
      TIB = packed Record
              tib_pexchain,
              tib_pstack,
              tib_pstacklimit: Pointer;
              tib_ptib2: PTIB2;
              tib_version,
              tib_ordinal: LongWord;
            End;
      TIB2 = packed Record
               tib2_ultid,
               tib2_ulpri,
               tib2_version: LongWord;
               tib2_usMCCount,
               tib2_fMCForceFlag: Word;
             End;
      PIB = packed Record
              pib_ulpid,
              pib_ulppid,
              pib_hmte: LongWord;
              pib_pchcmd,
              pib_pchenv: PChar;
              pib_flstatus,
              pib_ultype: LongWord;
            End;
     {$EndIf}

   {$IfDef DirectLinks}
   {$IfDef SpeedPascal}
    Imports

     { Reads the given data cells from the screen. }
      Function VioReadCellStr( Var CellData; Var Length: Word; Row, Column: LongWord; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 36;

     { Writes the given cell data on the screen. }
      Function VioWrtCellStr( Var CellData; Length: LongWord; Row, Column: LongWord; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 38;

     { Scrolls the specified screen region downwards. }
      Function VioScrollDn( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 40;

     { Scrolls the specified screen region upwards. }
      Function VioScrollUp( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 41;

     { Scrolls the specified screen region leftwards. }
      Function VioScrollLf( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 42;

     { Scrolls the specified screen region rightwards. }
      Function VioScrollRt( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 43;

     { Writes the specified attribute to the screen a number of times. }
      Function VioWrtNAttr( Var Attribute: Byte; Amount, Row, Column: LongWord; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 44;

     { Gets the video mode information from the system.}
      Function VioGetMode( Var Mode_Information: Mode_Information_Type; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 33;

     { Sets the video mode of the video system. }
      Function VioSetMode( Var Mode_Information: Mode_Information_Type; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 34;

     Function VioSetState( Var State: Video_Color_Register_Type; Video_Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 70;

     { Gets the current row and column coordinates of the mouse pointer. }
      Function MouGetPtrPos( Var PointerPosition: Pointer_Location_Type; DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 74;

     { Sets the current row and column coordinates for the mouse pointer. }
      Function MouSetPtrPos( Var PointerPosition: Pointer_Location_Type; DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 75;

     { Returns the number of buttons on the current mouse device. }
      Function MouGetNumButtons( Var NumberOfButtons: Word; DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 79;

     { Gets information off the mouse event queue. }
      Function MouReadEventQue( Var MouseEvent: Mouse_Event_Information_Type; Var ReadType: Word; DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 81;

     { Opens the mouse device for the current session. }
      { Using a DriveName address of Nul ( 0 ) will use the default driver. }
      Function MouOpen( DriverName: CString; Var DeviceHandle: LongWord ): Word;
        APIEntry; KBDVIO32 index 87;

     { Closes mouse device for the current session. }
      Function MouClose( DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 88;

     { Notifies the mouse system that the defined window area is unavailable. }
      Function MouRemovePtr( Var PointerArea: Pointer_Exclude_Rectangle_Type; DeviceHandle: Word ): Word;
        APIEntry; KBDVIO32 index 89;

     { Notifies the mouse system that the window is available. }
      Function MouDrawPtr( Handle: Word ): Word;
        APIEntry; KBDVIO32 index 90;

     { Sets the mouse event mask }
      Function MouSetEventMask( Var EventMask: Word; Handle: Word ): Word;
        APIEntry; KBDVIO32 index 84;

      Function MouSetDevStatus( Var Status: Word; Handle: LongWord ): Word;
        APIEntry; KBDVIO32 index 91;

     { Alters method of error notification. }
      Function DosErrorAPI( Error: LongWord ): LongWord;
        APIEntry; DOSCalls index 212;

      Function DosEnterCritSec: LongInt;
        APIEntry; DOSCalls index 232;

      Function DosExitCritSec: LongInt;
        APIEntry; DOSCalls index 233;

      Function DosGetInfoBlocks( Var Address1, Address2 ): LongWord;
        APIEntry; DOSCalls index 312;

    End;
   {$Else}
   { Reads the given data cells from the screen. }
    Function VioReadCellStr( Var CellData; Var Length: Word; Row, Column: LongWord; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 36;

   { Writes the given cell data on the screen. }
    Function VioWrtCellStr( CellData: Pointer; Length: LongWord; Row, Column: LongWord; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 38;

   { Scrolls the specified screen region downwards. }
    Function VioScrollDn( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 40;

   { Scrolls the specified screen region upwards. }
    Function VioScrollUp( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 41;

   { Scrolls the specified screen region leftwards. }
    Function VioScrollLf( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 42;

   { Scrolls the specified screen region rightwards. }
    Function VioScrollRt( Top, Left, Bottom, Right, ScrollAmount: LongWord; Var Cell; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 43;

   { Writes the specified attribute to the screen a number of times. }
    Function VioWrtNAttr( Var Attribute: Byte; Amount, Row, Column: LongWord; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 44;

   { Gets the video mode information from the system.}
    Function VioGetMode( Var Mode_Information: Mode_Information_Type; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 33;

   { Sets the video mode of the video system. }
    Function VioSetMode( Var Mode_Information: Mode_Information_Type; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 34;

    Function VioSetState( Var State: Video_Color_Register_Type; Video_Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 70;

   { Gets the current row and column coordinates of the mouse pointer. }
    Function MouGetPtrPos( Var PointerPosition: Pointer_Location_Type; DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 74;

   { Sets the current row and column coordinates for the mouse pointer. }
    Function MouSetPtrPos( Var PointerPosition: Pointer_Location_Type; DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 75;

   { Returns the number of buttons on the current mouse device. }
    Function MouGetNumButtons( Var NumberOfButtons: Word; DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 79;

   { Gets information off the mouse event queue. }
    Function MouReadEventQue( Var MouseEvent: Mouse_Event_Information_Type; Var ReadType: Word; DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 81;

   { Opens the mouse device for the current session. }
    { Using a DriveName address of Nul ( 0 ) will use the default driver. }
    Function MouOpen( DriverName: PChar; Var DeviceHandle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 87;

   { Closes mouse device for the current session. }
    Function MouClose( DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 88;

   { Notifies the mouse system that the defined window area is unavailable. }
    Function MouRemovePtr( Var PointerArea: Pointer_Exclude_Rectangle_Type; DeviceHandle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 89;

   { Notifies the mouse system that the window is available. }
    Function MouDrawPtr( Handle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 90;

   { Sets the mouse event mask }
    Function MouSetEventMask( Var EventMask: Word; Handle: Word ): Word;
      Cdecl; External 'KBDVIO32' index 84;

    Function MouSetDevStatus( Var Status: Word; Handle: LongWord ): Word;
      Cdecl; External 'KBDVIO32' index 91;

   { Alters method of error notification. }
    Function DosError( Error: LongWord ): LongWord;
      Cdecl; External 'DOSCalls' index 212;

    Function DosEnterCritSec: LongInt;
      Cdecl; External 'DOSCalls' index 232;

    Function DosExitCritSec: LongInt;
      Cdecl; External 'DOSCalls' index 233;

    Function DosGetInfoBlocks( Address1, Address2: Pointer ): LongWord;
      Cdecl; External 'DOSCalls' index 312;
   {$EndIf} {SP}
   {$EndIf} {DirectLinks}

    Var
     { Holds a pointer to the exit chain. }
      Old_Exit_Procedure: Pointer;

     { Used to hold previous mouse information data. }
     {$IfDef DirectLinks}
      Previous_Data: Mouse_Event_Information_Type;
     {$Else}
      Previous_Data: MouEventInfo;
     {$EndIf}

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     { Holds the mouse handle for this unit. }
     {$IfDef SpeedPascal}
      Mouse_Handle: LongWord;
     {$Else}
      Mouse_Handle: Word;
     {$EndIf}

{----------------------------------------------------------------------------}
{$IfDef VirtualPascal}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Beep.

    As previously defined.

***************************************)

    Procedure Beep;
      Begin
       { Play a sound }
        SysBeep;
      End;

{----------------------------------------------------------------------------}
{$EndIf} {VP}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dump mode information.

    This routine writes out a list of
    the mode information into the given
    file.

***************************************)

    Procedure Dump_Mode_Information( Var Output_File: Text; Data: Mode_Information_Type );
      Begin
        WriteLn( Output_File, ' Record_Length is ', Data.Record_Length );
        WriteLn( Output_File, ' Type Mask is ', Data.Type_Mask );
        If ( Data.Type_Mask and 1 ) = 0
          then
            WriteLn( Output_File, ' - Monochrome compatable mode' )
          else
            WriteLn( Output_File, ' - other compatable mode' );
        If ( Data.Type_Mask and 2 ) = 0
          then
            WriteLn( Output_File, ' - Text mode' )
          else
            WriteLn( Output_File, ' - Graphic mode' );
        If ( Data.Type_Mask and 4 ) = 0
          then
            WriteLn( Output_File, ' - Color Burst enabled' )
          else
            WriteLn( Output_File, ' - Color Burst disabled' );
        If ( Data.Type_Mask and 8 ) = 0
          then
            WriteLn( Output_File, ' - VGA compatable mode' )
          else
            WriteLn( Output_File, ' - native video mode' );
        WriteLn( Output_File, ' bits per pixel is ', Data.Bits_Per_Pixel );
        WriteLn( Output_File, ' Text columns is ', Data.Text_Columns );
        WriteLn( Output_File, ' Text rows is ', Data.Text_Rows );
        WriteLn( Output_File, ' Horizontal resolution is ', Data.Horizontal_Resolution );
        WriteLn( Output_File, ' Vertical resolution is ', Data.Vertical_Resolution );
        WriteLn( Output_File, ' Attribute format is ', Data.Attribute_Format );
        WriteLn( Output_File, ' Attribute number is ', Data.Attribute_Number );
        WriteLn( Output_File, ' Buffer address is ', LongInt( Data.Buffer_Address ) );
        WriteLn( Output_File, ' Buffer length is ', Data.Buffer_Length );
        WriteLn( Output_File, ' Full buffer size is ', Data.Full_Buffer_Size );
        WriteLn( Output_File, ' Partual buffer size is ', Data.Partual_Buffer_Size );
        WriteLn( Output_File, ' Extended pointer is ', LongInt( Data.Extended_Pointer ) );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Poll Position.

    As previously defined.

***************************************)

    Function Mouse_Poll_Position( Var Row, Column: Word ): LongInt;
      Const
        Title = 'Mouse_Poll_Position';
      Var
        My_Result: LongInt;
       {$IfDef DirectLinks }
        Pointer_Position: Pointer_Location_Type;
       {$Else}
        Pointer_Position: PtrLoc;
       {$EndIf}
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
        FillChar( Pointer_Position, SizeOf( Pointer_Position ), #0 );
       {$EndIf}
        My_Result := MouGetPtrPos( Pointer_Position, Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouGetPtrPos result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
        Case My_Result of
          0:
            Other_Error := False;
          No_Device,
          No_Console,
          Extended_SG,
          Mouse_Detached:
            Other_Error := True;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouGetPtrPos error', My_Result );
             {$EndIf}
              Mouse_Poll_Position := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouGetPtrPos error', My_Result );
             {$EndIf}
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
        Row := Pointer_Position.Row;
        Column := Pointer_Position.Col;
        Mouse_Available := not Other_Error;
       { Set the return code }
        Mouse_Poll_Position := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Set Position.

    As previously defined.

***************************************)

    Function Mouse_Set_Position( Row, Column: Word ): LongInt;
      Const
        Title = 'Mouse_Set_Position';
      Var
        My_Result: LongInt;
       {$IfDef DirectLinks}
        Pointer_Position: Pointer_Location_Type;
       {$Else}
        Pointer_Position: PtrLoc;
       {$EndIf}
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Clip the rows }
        If Row > Mouse_Bottom
          then
            Row := Mouse_Bottom;
        If Row < Mouse_Top
          then
            Row := Mouse_Top;
       { Clip the columns }
        If Column > Mouse_Right
          then
            Column := Mouse_Right;
        If Column < Mouse_Left
          then
            Column := Mouse_Left;
       {$IfDef Debug}
        FillChar( Pointer_Position, SizeOf( Pointer_Position ), #0 );
       {$EndIf}
       { Set up the structure to set the position }
        Pointer_Position.Row := Row;
        Pointer_Position.Col := Column;
       { Set the position }
        My_Result := MouSetPtrPos( Pointer_Position, Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouSetPtrPos result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
       { Check for errors }
        Case My_Result of
          0:
            Other_Error := False;
          No_Device,
          No_Console,
          Mouse_Detached,
          Invalid_Parameter:
            Other_Error := True;
          Extended_SG:
            Other_Error := False; { extended Sg }
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouSetPtrPos error', My_Result );
             {$EndIf}
              Mouse_Set_Position := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouSetPtrPos error', My_Result );
             {$EndIf}
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
       { Set the previous values }
        If not Other_Error
          then
            Begin
             { Set the location }
              Previous_Data.Row := Row;
              Previous_Data.Col := Column;
             { Set the time }
              Previous_Data.Time := 1;
            End;
       { Set the return code }
        Mouse_Set_Position := My_Result;
        Mouse_Available := not Other_Error;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Set All.

    As previously defined.

***************************************)

    Function Mouse_Set_All( Row, Column: Word; Button1, Button2, Button3: Boolean ): LongInt;
      Const
        Title = 'Mouse_Set_All';
      Var
        My_Result: LongInt;
       {$IfDef DirectLinks}
        Pointer_Position: Pointer_Location_Type;
       {$Else}
        Pointer_Position: PtrLoc;
       {$EndIf}
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Clip the rows }
        If Row > Mouse_Bottom
          then
            Row := Mouse_Bottom;
        If Row < Mouse_Top
          then
            Row := Mouse_Top;
       { Clip the columns }
        If Column > Mouse_Right
          then
            Column := Mouse_Right;
        If Column < Mouse_Left
          then
            Column := Mouse_Left;
       {$IfDef Debug}
        FillChar( Pointer_Position, SizeOf( Pointer_Position ), #0 );
       {$EndIf}
       { Set up the structure to set the position }
        Pointer_Position.Row := Row;
        Pointer_Position.Col := Column;
       { Set the position }
        My_Result := MouSetPtrPos( Pointer_Position, Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouSetPtrPos result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
       { Check for errors }
        Case My_Result of
          0:
            Other_Error := False;
          No_Device,
          No_Console,
          Mouse_Detached,
          Invalid_Parameter:
            Other_Error := True;
          Extended_SG:
            Other_Error := False; { extended Sg }
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouSetPtrPos error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouSetPtrPos error', My_Result );
             {$EndIf}
              Mouse_Set_All := My_Result;
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
       { Set the previous values }
        If not Other_Error
          then
            Begin
             { Set the location }
              Previous_Data.Row := Row;
              Previous_Data.Col := Column;
             { Set the time }
              Previous_Data.Time := 1;
             { Set the Buttons }
              Previous_Data.FS := 0;
              If Button1
                then
                  Previous_Data.FS := Previous_Data.FS or 6;
              If Button2
                then
                  Previous_Data.FS := Previous_Data.FS or 24;
              If Button3
                then
                  Previous_Data.FS := Previous_Data.FS or 96;
            End;
       { Set the return code }
        Mouse_Set_All := My_Result;
        Mouse_Available := not Other_Error;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Poll Queue.

    As previously defined.

***************************************)

    Function Mouse_Poll_Queue( Var Row, Column: Word; Var Button1, Button2, Button3: Boolean ): LongInt;
      Const
        Title = 'Mouse_Poll_Queue';
      Var
       {$IfDef Sibyl}
        Hold,
        My_Result: LongWord;
       {$Else}
        My_Result: LongInt;
       {$EndIf}
        Read_Type: Word;
       {$IfDef DirectLinks}
        Data: Mouse_Event_Information_Type;
       {$Else}
        Data: MouEventInfo;
       {$EndIf}
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Read_Type := 0; {No waiting}
       {$IfDef Debug}
        FillChar( Data, SizeOf( Data ), #0 );
       {$EndIf}
        My_Result := MouReadEventQue( Data, Read_Type, Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouReadEventQue result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
        Case My_Result of
          0:
            Other_Error := False;
          No_Data,
          No_Device,
          No_Console,
          Mouse_Detached,
          Invalid_Parameter,
          Semaphore_TimeOut:
            Other_Error := True;
          Extended_SG:
            Begin  { Extended Sg. }
              Other_Error := True;
              Data := Previous_Data;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouReadEventQue error', My_Result );
             {$EndIf}
              Mouse_Poll_Queue := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouReadEventQue error', My_Result );
             {$EndIf}
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
       { Set the return code }
        Mouse_Poll_Queue := My_Result;
        If Data.Time = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': No event in queue!' );
             {$EndIf}
             { Get the last mouse position }
             {$IfDef Debug}
              FillChar( Previous_Data, SizeOf( Previous_Data ), #0 );
             {$EndIf}
             {$IfNDef FreePascal}
              My_Result := Mouse_Poll_Position( Previous_Data.Row, Previous_Data.Col );
             {$Else}
              My_Result := Mouse_Poll_Position( Word( Previous_Data.Row ), Word( Previous_Data.Col ) );
             {$EndIf} {FP}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Mouse_Poll_Position result is ', My_Result );
             {$EndIf}
              Data := Previous_Data;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Event is in queue!' );
             {$EndIf}
             { Save this information for later }
              Previous_Data := Data;
            End;
       { Set the row and column }
        Row := Data.Row;
        Column := Data.Col;
       { Set the buttons }
       {$IfDef Sibyl}
        Hold := Data.FS;
        Button1 := ( Hold and 6 ) <> 0;
        Button2 := ( Hold and 24 ) <> 0;
        Button3 := ( Hold and 96 ) <> 0;
       {$Else}
        Button1 := ( Data.FS and 6 ) <> 0;
        Button2 := ( Data.FS and 24 ) <> 0;
        Button3 := ( Data.FS and 96 ) <> 0;
       {$EndIf} {S}
{$IfDef Trace}
 TWriteLnInt( Trace_File, Title + ': Data.FS ', Data.FS );
{$EndIf}
        Mouse_Available := not Other_Error;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Display Pointer.

    As previously defined.

***************************************)

    Function Mouse_Display_Pointer: LongInt;
      Const
        Title = 'Mouse_Display_Pointer';
      Var
        My_Result: LongInt;
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := MouDrawPtr( Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouDrawPtr result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
        Case My_Result of
          0:
            Other_Error := False;
          No_Device,
          No_Console,
          Extended_SG,
          Mouse_Detached:
            Other_Error := True;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouDrawPtr error', My_Result );
             {$EndIf}
              Mouse_Display_Pointer := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouDrawPtr error', My_Result );
             {$EndIf}
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
       { Set the return code }
        Mouse_Display_Pointer := My_Result;
        Mouse_Available := not Other_Error;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse Hide Pointer.

    As previously defined.

***************************************)

    Function Mouse_Hide_Pointer: LongInt;
      Const
        Title = 'Mouse_Hide_Pointer';
      Var
        My_Result: LongInt;
       {$IfDef DirectLinks}
        Data: Pointer_Exclude_Rectangle_Type;
       {$Else}
        Data: NoPtrRect;
       {$EndIf}
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
        FillChar( Data, SizeOf( Data ), #0 );
       {$EndIf}
       {$IfDef DirectLinks}
        Data.Top := Mouse_Top;
        Data.Left := Mouse_Left;
        Data.Right := Mouse_Right;
        Data.Bottom := Mouse_Bottom;
       {$Else}
        Data.Row := Mouse_Top;
        Data.Col := Mouse_Left;
        Data.CRow := Mouse_Bottom;
        Data.CCol := Mouse_Right;
       {$EndIf} {DirectLinks}
        My_Result := MouRemovePtr( Data, Mouse_Handle );
       {$IfDef Trace}
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ': MouRemovePtr result is', My_Result );
       {$EndIf} {Trace2}
       {$EndIf} {Trace}
        Case My_Result of
          0:
            Other_Error := False;
          No_Device,
          No_Console,
          Mouse_Detached:
            Other_Error := True;
          Extended_SG:
            Begin
              Other_Error := False; { Extended Sg. }
              My_Result := 0;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': MouRemovePtr error ', My_Result );
             {$EndIf}
              Mouse_Hide_Pointer := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'OS2Supp.' + Title + ': MouRemovePtr error', My_Result );
             {$EndIf}
              Mouse_Available := False;
              Exit;
            End;
        End; {Case}
       { Set the return code }
        Mouse_Hide_Pointer := My_Result;
        Mouse_Available := not Other_Error;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video write cell.

    As previously defined.

***************************************)

    Function VideoWriteCell( Var CellData; Length: LongWord; Row, Column: LongWord ): LongInt;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoWriteCell starting' );
       {$EndIf}
       {$IfDef SpeedPascal}
        My_Result := VioWrtCellStr( CellData, Length, Row, Column, Video_Handle );
       {$Else}
       {$IfDef VirtualPascal}
        My_Result := VioWrtCellStr( @CellData, Length, Row, Column, Video_Handle );
       {$Else}
       {$IfDef FreePascal}
        My_Result := VioWrtCellStr( @CellData, Length, Row, Column, Video_Handle );
       {$Else}
        My_Result := VioWrtCellStr( CellData, Length, Row, Column, Video_Handle );
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
       { Set the return code }
        VideoWriteCell := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoWriteCell finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video read cell.

    As previously defined.

***************************************)

    Function VideoReadCell( Var CellData; Length: Word; Row, Column: LongWord ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoReadCell starting' );
       {$EndIf}
        My_Result := VioReadCellStr( CellData, Length, Row, Column, Video_Handle );
       { Set the return code }
        VideoReadCell := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoReadCell finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video scroll down.

    As previously defined.

***************************************)

    Function VideoScrollDown( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoScrollDown starting' );
       {$EndIf}
        My_Result := VioScrollDn( Top, Left, Bottom, Right, ScrollAmount,
                                 {$IfDef SpeedPascal}
                                  Cell,
                                 {$Else}
                                  Word( Cell ),
                                 {$EndIf}
                                  Video_Handle );
       { Set the return code }
        VideoScrollDown := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoScrollDown finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video scroll up.

    As previously defined.

***************************************)

    Function VideoScrollUp( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoScrollUp starting' );
       {$EndIf}
        My_Result := VioScrollUp( Top, Left, Bottom, Right, ScrollAmount,
                                 {$IfDef SpeedPascal}
                                  Cell,
                                 {$Else}
                                  Word( Cell ),
                                 {$EndIf}
                                  Video_Handle );
       { Set the return code }
        VideoScrollUp := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoScrollUp finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video scroll left.

    As previously defined.

***************************************)

    Function VideoScrollLeft( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoScrollLeft starting' );
       {$EndIf}
        My_Result := VioScrollLf( Top, Left, Bottom, Right, ScrollAmount,
                                 {$IfDef SpeedPascal}
                                  Cell,
                                 {$Else}
                                  Word( Cell ),
                                 {$EndIf}
                                  Video_Handle );
       { Set the return code }
        VideoScrollLeft := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoScrollLeft finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video scroll Right.

    As previously defined.

***************************************)

    Function VideoScrollRight( Left, Top, Right, Bottom, ScrollAmount: LongWord; Var Cell ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoScrollRight starting' );
       {$EndIf}
        My_Result := VioScrollRt( Top, Left, Bottom, Right, ScrollAmount,
                                 {$IfDef SpeedPascal}
                                  Cell,
                                 {$Else}
                                  Word( Cell ),
                                 {$EndIf}
                                  Video_Handle );
       { Set the return code }
        VideoScrollRight := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoScrollRight finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video write attribute.

    As previously defined.

***************************************)

    Function VideoWriteAttribute( Var Attribute: Byte; Length: LongWord; Row, Column: LongWord ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'VideoWriteAttribute starting' );
       {$EndIf}
        My_Result := VioWrtNAttr( Attribute, Length, Row, Column, Video_Handle );
       { Set the return code }
        VideoWriteAttribute := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'VideoWriteAttribute finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Change error handling.

    As previously defined.

***************************************)

    Procedure Change_Error_Handling( Exception_Popups, Fail_Popups: Boolean );
      Const
        Title = 'Change_Error_Handling';
      Var
        State,
        My_Result: LongWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        State := 0;
        If not Exception_Popups
          then
            State := State or 2;  { FErr_DisableExceptions }
        If Fail_Popups
          then
            State := State or 1;  { FErr_EnableHardErr }
       {$IfDef SpeedPascal}
        My_Result := DosErrorAPI( State );
       {$Else}
       {$IfDef VirtualPascal}
        My_Result := DosError( State );
       {$Else}
       {$IfDef FreePascal}
        My_Result := DosError( State );
       {$Else}
        Not yet finished.
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Suspend other threads.

    As previously defined.

***************************************)

    Function Suspend_Other_Threads: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       { Lock the system }
        My_Result := DosEnterCritSec;
       { Set the return code }
        Suspend_Other_Threads := My_Result = 0;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Resume other threads.

    As previously defined.

***************************************)

    Function Resume_Other_Threads: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
      Begin
       { Release the system }
        My_Result := DosExitCritSec;
       { Set the return code }
        Resume_Other_Threads := My_Result = 0;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread number.

    As previously defined.

***************************************)

    Function Get_Thread_Number: LongWord;
      Const
        Title = 'Get_Thread_Number';
      Var
        My_Result: LongInt;
       {$IfDef FreePascal}
        Thread_Information_Block: PThreadInfoBlock;
        Process_Information_Block: PProcessInfoBlock;
       {$Else}
        Thread_Information_Block: PTib;
        Process_Information_Block: PPib;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Thread_Information_Block := Nil;
        Process_Information_Block := Nil;
       {$IfNDef FreePascal}
        My_Result := DosGetInfoBlocks( Thread_Information_Block, Process_Information_Block );
       {$Else}
       {$IfDef Ver10}
        DosGetInfoBlocks( @Thread_Information_Block, @Process_Information_Block );
       {$Else}
        DosGetInfoBlocks( Thread_Information_Block, Process_Information_Block );
       {$EndIf} {Ver10}
        My_Result := 0;
       {$EndIf} {FP}
        If ( My_Result <> 0 ) or ( Thread_Information_Block = Nil ) or ( Process_Information_Block = Nil )
          then
            Get_Thread_Number := 0
          else
            Begin
             {$IfNDef FreePascal}
              Get_Thread_Number := Thread_Information_Block^.TIB_Ordinal;
             {$Else}
              Get_Thread_Number := Thread_Information_Block^.Ordinal;
             {$EndIf} {FP}
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' Information retreived' );
             {$IfNDef FreePascal}
              TWriteLnInt( Trace_File, Title + '   Exception chain pointer',
                           LongInt( Thread_Information_Block^.Tib_PExChain ) );
              TWriteLnInt( Trace_File, Title + '   Stack base pointer', LongInt( Thread_Information_Block^.Tib_PStack ) );
              TWriteLnInt( Trace_File, Title + '   Stack end pointer',
                           LongInt( Thread_Information_Block^.Tib_PStackLimit ) );
              TWriteLnInt( Trace_File, Title + '   TIB2 pointer', LongInt( Thread_Information_Block^.Tib_PTib2 ) );
              TWriteLnInt( Trace_File, Title + '   TIB version', Thread_Information_Block^.Tib_Version );
              TWriteLnInt( Trace_File, Title + '   Thread Ordinal Number', Thread_Information_Block^.TIB_Ordinal );
              TWriteLnInt( Trace_File, Title + '   Process identifier', Process_Information_Block^.Pib_ULPid );
              TWriteLnInt( Trace_File, Title + '   Parent process identifier', Process_Information_Block^.Pib_ULpPid );
              TWriteLnInt( Trace_File, Title + '   Executable handle module', Process_Information_Block^.Pib_Hmte );
              TWriteLnInt( Trace_File, Title + '   Command line pointer',
                           LongInt( Process_Information_Block^.Pib_PChCmd^ ) );
              TWriteLnInt( Trace_File, Title + '   Environment pointer', LongInt( Process_Information_Block^.Pib_PChEnv^ ) );
              TWriteLnInt( Trace_File, Title + '   Process status bits', Process_Information_Block^.Pib_FlStatus );
              TWriteLnInt( Trace_File, Title + '   Process type code', Process_Information_Block^.Pib_UlType );
             {$Else}
              TWriteLnInt( Trace_File, Title + '   Exception chain pointer', 1 { Can't figure this one out } );
              TWriteLnInt( Trace_File, Title + '   Stack base pointer', LongInt( Thread_Information_Block^.Stack ) );
              TWriteLnInt( Trace_File, Title + '   Stack end pointer', LongInt( Thread_Information_Block^.StackLimit ) );
              TWriteLnInt( Trace_File, Title + '   TIB2 pointer', LongInt( Thread_Information_Block^.Tib2 ) );
              TWriteLnInt( Trace_File, Title + '   TIB version', Thread_Information_Block^.Version );
              TWriteLnInt( Trace_File, Title + '   Thread Ordinal Number', Thread_Information_Block^.Ordinal );
              TWriteLnInt( Trace_File, Title + '   Process identifier', Process_Information_Block^.PId );
              TWriteLnInt( Trace_File, Title + '   Parent process identifier', 1 { Can't figure this one out } );
              TWriteLnInt( Trace_File, Title + '   Executable handle module', Process_Information_Block^.Hmte );
              TWriteLnInt( Trace_File, Title + '   Command line pointer', LongInt( Process_Information_Block^.Cmd ) );
              TWriteLnInt( Trace_File, Title + '   Environment pointer', LongInt( Process_Information_Block^.Env ) );
              TWriteLnInt( Trace_File, Title + '   Process status bits', Process_Information_Block^.FlStatus );
              TWriteLnInt( Trace_File, Title + '   Process type code', 1 { Can't figure this one out either } );
             {$EndIf} {FP}
             {$EndIf} {Trace}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video get mode.

    As previously defined.

***************************************)

    Function Video_Get_Mode( Var Mode_Information: Mode_Information_Type ): Boolean;
      Const
        Title = 'Video_Get_Mode';
      Var
        My_Result: LongInt;
        Tries: Integer;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
        FillChar( Mode_Information, SizeOf( Mode_Information_Type ), #0 );
       {$EndIf}
        Mode_Information.Record_Length := SizeOf( Mode_Information_Type );
        Tries := Maximum_Tries;
        Repeat
          If ApplicationType <> 1
            then
             {$IfDef DirectLinks}
              My_Result := VioGetMode( Mode_Information, Video_Handle )
             {$Else}
              My_Result := VioGetMode( VioModeInfo( Mode_Information ), Video_Handle )
             {$EndIf}
            else
              My_Result := 436;
          Okay := My_Result = 0;
          Dec( Tries );
        Until ( Tries < 0 ) or Okay or ( My_Result = 436 );
       { Set the return value }
        Video_Get_Mode := Okay;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Video set mode.

    As previously defined.

***************************************)

    Function Video_Set_Mode( Var Mode_Information: Mode_Information_Type ): Boolean;
      Const
        Title = 'Video_Set_Mode';
      Var
        My_Result: LongInt;
        Tries: Integer;
        Data: Word;
        Okay,
        Disable_Mouse_Draw: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Disable_Mouse_Draw := False;
        Mode_Information.Record_Length := SizeOf( Mode_Information_Type );
        If ( Mode_Information.Type_Mask and 2 ) <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Disabling Mouse system!' );
             {$EndIf}
              Data := $100;
              My_Result := MouSetDevStatus( Data, Mouse_Handle );
              Disable_Mouse_Draw := My_Result = 0;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Disabling Mouse system complete result is', My_Result );
             {$EndIf}
            End;
        Tries := Maximum_Tries;
        Repeat
          If ApplicationType <> 1
            then
             {$IfDef DirectLinks}
              My_Result := VioSetMode( Mode_Information, Video_Handle )
             {$Else}
              My_Result := VioSetMode( VioModeInfo( Mode_Information ), Video_Handle )
             {$EndIf}
            else
              My_Result := 436;
          Okay := My_Result = 0;
          Dec( Tries );
        Until ( Tries < 0 ) or Okay or ( My_Result = 436 );
        If ( Mode_Information.Type_Mask and 2 ) = 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Disabling Mouse system' );
             {$EndIf}
              Data := $100;
              My_Result := MouSetDevStatus( Data, Mouse_Handle );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Disabling Mouse system complete result is', My_Result );
             {$EndIf}
            End;
        If Disable_Mouse_Draw and ( ApplicationType <> 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Reenabling Mouse draw' );
             {$EndIf}
              Disable_Mouse_Draw := False;
            End;
       { Set the return value }
        Video_Set_Mode := Okay;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfNDef VirtualPascal}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Flat to Sel.

    This procedure converts a flat
    32 bit address into a selector 16
    bit segment and 16 bit offset
    address.

***************************************)

    Procedure FlatToSel( Var P: Pointer );
      Assembler;
      Asm
        Mov EDi, P           { EDi -> P }
        Mov Ax, [ EDi + 2 ]  { Ax := High( P ) }
        ShL Ax, 3            { Multiple Ax by 8 }
        Add Ax, 7            { Add 7 to Ax }
        Mov [ EDi + 2 ], Ax  { Store the result }
      End;

{----------------------------------------------------------------------------}
{$EndIf} {VP}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Video set color register.

    As previously defined.

***************************************)

    Function Video_Set_Color_Register( Index: Word; Red, Blue, Green: Byte ): LongInt;
      Const
        Title = 'Video_Set_Color_Register';
      Var
        My_Result: LongInt;
        Tries: Integer;
        Data: Video_Color_Register_Type;
        Colors: packed Record
                  Red,
                  Green,
                  Blue: Byte;
                End;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
        FillChar( Data, SizeOf( Data ), #0 );
       {$EndIf}
       { Set up the call record }
        Data.Record_Length := SizeOf( Video_Color_Register_Type );
        Data.AType := 3;
        Data.FirstColorReg := Index;
        Data.NumColorRegs := 1;
        Data.ColorRegAddr := Addr( Colors );
        FlatToSel( Data.ColorRegAddr );
       { Set up the color record }
        Colors.Red := Red;
        Colors.Blue := Blue;
        Colors.Green := Green;
       { Attempt to change the VGA color registers }
        Tries := Maximum_Tries;
        Repeat
          My_Result := VioSetState( Data, 0 );  {VioColorReg}
          Dec( Tries );
        Until ( Tries < 0 ) or ( My_Result = 0 );
       { Set the return value }
        Video_Set_Color_Register := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Initialize Mouse.

    This function is responsible for
    initializing the mouse system.

***************************************)

    Function Initialize_Mouse: LongInt;
      Const
        Title = 'Initialize_Mouse';
      Var
        My_Result: LongInt;
        Tries: Integer;
        Mask: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ApplicationType = 1
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ApplicationType is 1, GUI mode' );
             {$EndIf}
              Mouse_Available := True;
              Mouse_Buttons := 3;
              Mouse_Bottom := 1000;
              Mouse_Right := 2000;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': ApplicationType is 0, Console mode' );
             {$EndIf}
              Tries := Maximum_Tries;
              Repeat
                My_Result := MouOpen( Nil, Mouse_Handle );
               {$IfDef Trace}
               {$IfDef Trace2}
                TWriteLnInt( Trace_File, Title + ': MouOpen result is', My_Result );
               {$EndIf} {Trace2}
               {$EndIf} {Trace}
                Dec( Tries );
              Until ( Tries < 0 ) or ( My_Result = 0 ) or ( My_Result = Extended_SG );
              Case My_Result of
                0:
                  Mouse_Available := True;  { Everything is fine. }
                No_Device,
                No_Console,
                Extended_SG,
                Mouse_Detached,
                Invalid_Pointer:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Mouse unavailable' );
                   {$EndIf}
                    Mouse_Available := False;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': MouOpen error', My_Result );
                   {$EndIf}
                    Mouse_Available := False;
                    Initialize_Mouse := My_Result;
                    Exit;
                  End;
              End; {Case}
              If Mouse_Available
                then
                  Begin
                    Mouse_Buttons := 0;
                    Tries := Maximum_Tries;
                    Repeat
                      My_Result := MouGetNumButtons( Mouse_Buttons, Mouse_Handle );
                     {$IfDef Trace}
                     {$IfDef Trace2}
                      TWriteLnInt( Trace_File, Title + ': MouGetNumButtons result is', My_Result );
                     {$EndIf} {Trace2}
                     {$EndIf} {Trace}
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLnInt( Trace_File, Title + ': Mouse buttons is', Mouse_Buttons )
                      else
                        TWriteLnInt( Trace_File, Title + ': Mouse buttons failure, result is', My_Result );
                   {$EndIf}
                    Mouse_Available := My_Result = 0;
                  End;
              If Mouse_Available and ResetMask
                then
                  Begin
                    Mask := $7F;
                    Tries := Maximum_Tries;
                    Repeat
                      My_Result := MouSetEventMask( Mask, Mouse_Handle );
                     {$IfDef Trace}
                     {$IfDef Trace2}
                      TWriteLnInt( Trace_File, Title + ': MouSetEventMask result is', My_Result );
                     {$EndIf} {Trace2}
                     {$EndIf} {Trace}
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLn( Trace_File, Title + ': Mouse mask reset was successful.' )
                      else
                        TWriteLnInt( Trace_File, Title + ': Mouse set event mask failure, result is', My_Result );
                   {$EndIf}
                    Mouse_Available := My_Result = 0;
                  End;
              If Mouse_Available and Actuallize_Mouse
                then
                  Begin
                    Tries := Maximum_Tries;
                    Repeat
                      My_Result := MouDrawPtr( Mouse_Handle );
                     {$IfDef Trace}
                     {$IfDef Trace2}
                      TWriteLnInt( Trace_File, Title + ': MouDrawPtr result is', My_Result );
                     {$EndIf} {Trace2}
                     {$EndIf} {Trace}
                      Dec( Tries );
                    Until ( Tries < 0 ) or ( My_Result = 0 );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLn( Trace_File, Title + ': Mouse draw pointer was successful.' )
                      else
                        TWriteLnInt( Trace_File, Title + ': Mouse draw pointer failure, result is', My_Result );
                   {$EndIf}
                    Mouse_Available := My_Result = 0;
                  End;
              If Mouse_Available
                then
                  Begin
                    My_Result := MouFlushQue( Mouse_Handle );
                   {$IfDef Trace}
                    If My_Result = 0
                      then
                        TWriteLn( Trace_File, Title + ': Mouse flush successful.' )
                      else
                        TWriteLnInt( Trace_File, Title + ': Mouse flush failure, result is', My_Result );
                   {$EndIf}

                  End;
            End;
       { Set the return value }
        If Mouse_Available
          then
            Initialize_Mouse := 0
          else
            Initialize_Mouse := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mouse reset.

    As previously defined.

***************************************)

    Function Mouse_Reset( Left, Top, Right, Bottom: Word ): LongInt;
      Var
        My_Result: LongInt;
        Other_Error: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Mouse_Reset starting' );
       {$EndIf}
        My_Result := Mouse_Hide_Pointer;
        If My_Result = 0
          then
            Begin
              My_Result := MouClose( Mouse_Handle );
             {$IfDef Trace}
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, 'Mouse_Reset: MouClose result is', My_Result );
             {$EndIf} {Trace2}
             {$EndIf} {Trace}
              Case My_Result of
                0:
                  Other_Error := False;
                Extended_SG:
                  Begin
                    Other_Error := False;
                    My_Result := 0;
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Mouse_Reset: MouClose error', My_Result );
                   {$EndIf}
                    Mouse_Reset := My_Result;
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'OS2Supp.Mouse_Reset: MouClose error', My_Result );
                   {$EndIf}
                    Mouse_Available := False;
                    Exit;
                  End;
              End; {case}
            End;
        If My_Result = 0
          then
            Begin
              Mouse_Top := Top;
              Mouse_Left := Left;
              Mouse_Right := Right;
              Mouse_Bottom := Bottom;
              My_Result := Initialize_Mouse;
            End;
       { Set the return value }
        Mouse_Reset := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Mouse_Reset finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize Application Type.

    Since some pascal compilers don't
    have ApplicationType built in, we
    simulate it here

***************************************)

    Procedure Initialize_AppType;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        My_Result: LongInt;
        Info: VioModeInfo;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize_AppType starting' );
       {$EndIf}

       {$IfNDef SpeedPascal}
        My_Result := VIOGetMode( Info, 0 );
        If My_Result = 436
          then
            ApplicationType := 1;
       {$Else}
        My_Result := 0;
       {$EndIf} {SP}

       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Initialize_AppType finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure shuts down the mouse
    system.

***************************************)

    Procedure Exit_Procedure;
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'OS2Supp.Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Exit_Procedure starting' );
       {$EndIf}
       { Close the mouse system }
        My_Result := MouClose( Mouse_Handle );
       { Ignore any error, the program is stopping anyway. }
       {$IfDef Trace}
        TDoneInt( Trace_File, 'Exit_Procedure finished, result is', My_Result );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'OS2Supp.Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the unit
    structures.

***************************************)

    Procedure Initialize;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       {$IfNDef SpeedPascal}
        Initialize_AppType;
       {$EndIf}
       { Next we initialize the mouse routines }
        Initialize_Mouse;
       { Finally we set up the error handler routine }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Sets up the mouse system..

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'OS2Supp starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'OS2Supp.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'OS2Supp started' );
   {$EndIf}
  End.


