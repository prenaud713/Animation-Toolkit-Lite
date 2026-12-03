(*****************************************************************************

  Pascal Programming Toolkit CRT
    Unit version 2.20

  This unit replaces part of the CRT unit in the animation system as some of
    the code wasn't compatable across the platforms.

  How it works:
    This function handles some of the imput and output previously handled by
    the CRT unit, but is designed to use the old CRT code when the program
    runs in the Text Mode and takes over on it's own when the program runs in
    GUI mode.

  Features:
    Multi-threaded enabled and secure.

  Limitations:
    This unit does not poll the keyboard for input on it's own, it relies
      on other units to feed it.
    Under Windows, the Free Pascal's CRT unit doesn't allow GUI mode.

  Warnings!
    ReadKey will block if the buffer is empty when it is called, therefore a
      second thread should be responsible for sending input to the buffer.

  Versions
    1.00 - Original version.
    1.01 - Updated code to work with BeOS.
    1.10 - Updated code to work with new Sempahore routines.
    1.11 - Updated code to support Linux.
    1.20 - Updated code for Delphi and Windows64.
    2.00 - Added support for glimping at the keyboard status.
    2.10 - Updated PPT_MaxAvail to give complete size in 64 bit modes.
    2.11 - Updated code for tracing.
    2.20 - Updated code with new method.

  Compilers:
    Speed Pascal/2 version 1.5+
    Virtual Pascal version 2.1+
    Turbo Pascal version 6+
    Free Pascal versions 1.0.4+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  Copyright 2018-2022, 2016, 2002-2003 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and it's
  documentation for any purpose is hereby granted without fee, provided that
  the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
  AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
  AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit PPTCrt;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set unit up for overlay & numeric coprocessor }
   {$EndIf}

    Type
     { Defines the delay type }
     {$IfDef Delphi}
      Delay_Type = Word;
     {$Else}
      Delay_Type = LongInt;
     {$EndIf}

     { Defines type used for returning values }
     {$IfDef CPU64}
      Maximum_Size = Int64;
     {$Else}
      Maximum_Size = LongInt;
     {$EndIf}

(***************************************

    Variable Function:  KeyPressed.

      This function checks the buffer
      for keycodes and returns true if
      there is something inside, other-
      wise it return false.

***************************************)

    Var
      KeyPressed: Function: Boolean;

(***************************************

    Variable Function:  ReadKey.

      This function reads a single key-
      code out of the buffer.  Caution,
      the function will block the thread
      if the buffer is empty until it
      has something to return.

***************************************)

    Var
      ReadKey: Function: Char;

(***************************************

    Variable Procedure:  Delay.

      This function waits for the
      specified amount of time before
      returning.

***************************************)

    Var
      Delay: Procedure( MS: Delay_Type );

(***************************************

    Function:  PPT MaxAvail.

      This function returns the maximum
      size block that can be allocated
      at the time it is called.

***************************************)

    Function PPT_MaxAvail: Maximum_Size;

(***************************************

    Procedure:  Sound.

      This procedure plays a sound for
      the given  duration.  It will not
      return until the sound is done
      playing.

***************************************)

    Procedure Sound( Frequency, Duration: LongInt );

(***************************************

    Procedure:  Add keycode.

      This procedure is responsible for
      sending input to the keycode
      buffer.

***************************************)

    Procedure Add_KeyCode( New_Code: Char );

(***************************************

    Procedure:  KeyBuffer Set Up.

      This procedure is responsible for
      setting up the override input
      system for use.

***************************************)

    Procedure KeyBuffer_Set_Up;

(***************************************

    Procedure:  Get Keyboard Status.

      This procedure gets the current
      status of each element of the
      keyboard.

***************************************)

    Procedure Get_KeyBoard_Status( Var Shift, Control, Alternate, Insert, CapLock, ScroLock, Numlock: Boolean );

(***************************************

    Procedure:  Set Keyboard Status.

      This procedure sets the current
      status of each element of the
      Keyboard.

***************************************)

    Procedure Set_KeyBoard_Status( Shift, Control, Alternate, Insert, CapLock, ScroLock, NumLock: Boolean );

(***************************************

    Procedure:  Set Keyboard...

      These procedures set the current
      status of the individual elements
      of the keyboard.  A value of false
      will set it to off, a value of
      true will set it on.

***************************************)

    Procedure Set_KeyBoard_Shift( Shift: Boolean );

    Procedure Set_KeyBoard_Control( Control: Boolean );

    Procedure Set_KeyBoard_Alternate( Alternate: Boolean );

    Procedure Set_KeyBoard_Insert( Insert: Boolean );

    Procedure Set_KeyBoard_CapLock( CapLock: Boolean );

    Procedure Set_KeyBoard_ScroLock( ScroLock: Boolean );

    Procedure Set_KeyBoard_NumLock( NumLock: Boolean );

(***************************************

    Functions:  Get Keyboard...

      These functions get the current
      status of the individual elements
      of the keyboard.  A value of false
      means it's off, while a value of
      true means it's on.

***************************************)

    Function Get_KeyBoard_Shift: Boolean;

    Function Get_KeyBoard_Control: Boolean;

    Function Get_KeyBoard_Alternate: Boolean;

    Function Get_KeyBoard_Insert: Boolean;

    Function Get_KeyBoard_CapLock: Boolean;

    Function Get_KeyBoard_ScroLock: Boolean;

    Function Get_KeyBoard_NumLock: Boolean;

(***************************************

    Procedure:  Add keycodes.

      This procedure is responsible for
      sending input to the keycode
      buffer.

***************************************)

    Procedure Add_KeyCodes( First_Code, Second_Code: Char );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$UnDef ErrorDialog}
    {$Define noErrorDialog}

    Uses
     {$IfDef BeOS}
      CRT,
      BeKernel,
     {$EndIf}
     {$IfDef Linux}
      CRT, {Temporary}
     {$EndIf}
     {$IfDef MSDOS}
      CRT,
     {$EndIf}
     {$IfDef OS2}
      CRT,
     {$IfDef SpeedPascal}
      BseDos,
     {$EndIf}
     {$IfDef VirtualPascal}
      OS2Supp,
      OS2Base,
     {$EndIf}
     {$IfDef FreePascal}
      DosCalls,
     {$EndIf} {FP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfNDef FreePascal} { Note: Free Pascal's GUI Window programs can't use CRT }
     {$IfNDef Delphi} { Note: Delphi's GUI windows programs can't use CRT either }
      CRT,
     {$EndIf} {D}
     {$EndIf} {FP}
     {$IfDef SpeedPascal}
      WinBase,
     {$Else}
     {$IfDef VirtualPascal}
      Use16, { restore use of the 16 bit integer }
     {$EndIf} {VP}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ECodes,
      Semaphor;

    Const
     { Defines the maximum number of elements in the buffer }
      Buffer_Limit = 8;

    Type
     { Defines the range of the buffer }
      Buffer_Range = 0 .. Buffer_Limit;

     { Defines the keyboard buffer object type }
      KeyBuffer_Object_Type = Object( Semaphore_Object_Type )
                                Buffer: Packed array[ Buffer_Range ] of char;
                                Buffer_Start,
                                Buffer_Finish: Buffer_Range;
                                Constructor Start( Var My_Result: Integer_Type );
                                Destructor Finish;
                                Function Get_Next_Location( Value: Buffer_Range ): Buffer_Range;
                                Function Add_Character( New_Character: Char ): Boolean;
                                Function Add_Characters( Character1, Character2: Char ): Boolean;
                                Function Look_For_Character: Boolean;
                                Function Get_Character: Char;
                              End;

    Var
     {$IfDef Trace}
     { Holds the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     { Holds the keyboard buffer }
      KeyBoard_Buffer: KeyBuffer_Object_Type;

     { System status storage locations. }
     {$IfDef MSDOS}
      Keyboard_Status_Byte1: Byte absolute $0040:$0017;
      Keyboard_Status_Byte2: Byte absolute $0040:$0018;
     {$Else}
      Shift_On,
      Insert_On,
      NumLock_On,
      Control_On,
      CapLock_On,
      ScroLock_On,
      Alternate_On: Boolean;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Default delay.

    This procuedre blocks the calling
    thread for the specified amount of
    time before returning.

***************************************)

    Procedure Default_Delay( MS: Delay_Type ); Far;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_Delay starting' );
       {$EndIf}
        Semaphor.Delay( MS );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_Delay finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  KeyBuffer object type - Start.

    This routine sets up the keybuffer to accept
    input.

************************************************)

    Constructor KeyBuffer_Object_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'KeyBuffer_Object_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize core object }
        Semaphore_Object_Type.Initialize( My_Result );
       { Initialize variables }
        Buffer_Start := 0;
        Buffer_Finish := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

(************************************************

  Destructor:  KeyBuffer object type - Finish.

    this routines disposes of the keybuffer.

************************************************)

    Destructor KeyBuffer_Object_Type.Finish;
      Const
        Title = 'KeyBuffer_Object_Type.Finish';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish core object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Semaphore_Object_Type.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Semaphore_Object_Type.Finish error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Reinitialize variables }
        Buffer_Start := 0;
        Buffer_Finish := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Keybuffer object type - Get next location.

    This function returns the next index of the given value
    within the range.

***********************************************************)

    Function KeyBuffer_Object_Type.Get_Next_Location( Value: Buffer_Range ): Buffer_Range;
      Const
        Title = 'KeyBuffer_Object_Type.Get_Next_Location';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Value;
        Inc( My_Result );
        If My_Result > Buffer_Limit
          then
            My_Result := 0;
       { Set the return value }
        Get_Next_Location := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Keybuffer object type - Add character.

    this function adds a character code to the
    buffer.  It returns True if successful,
    otherwise False.

************************************************)

    Function KeyBuffer_Object_Type.Add_Character( New_Character: Char ): Boolean;
      Const
        Title = 'KeyBuffer_Object_Type.Add_Character';
      Var
        My_Result: Integer_Type;
        My_Index: Buffer_Range;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Add the character to the buffer }
        My_Index := Get_Next_Location( Buffer_Finish );
        Okay := My_Index <> Buffer_Start;
        If Okay
          then
            Begin
              Buffer[ Buffer_Finish ] := New_Character;
              Buffer_Finish := My_Index;
            End;
       { Set the return value }
        Add_Character := Okay;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Keybuffer object type - Add characters.

    this function adds two character codes to the
    buffer.  It returns True if successful,
    otherwise False.

************************************************)

    Function KeyBuffer_Object_Type.Add_Characters( Character1, Character2: Char ): Boolean;
      Const
        Title = 'KeyBuffer_Object_Type.Add_Characters';
      Var
        My_Result: Integer_Type;
        My_Index: Buffer_Range;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Add first character to the buffer }
        My_Index := Get_Next_Location( Buffer_Finish );
        Okay := My_Index <> Buffer_Start;
        If Okay
          then
            Begin
              Buffer[ Buffer_Finish ] := Character1;
              Buffer_Finish := My_Index;
              My_Index := Get_Next_Location( Buffer_Finish );
              Okay := My_Index <> Buffer_Start;
              If Okay
                then
                  Begin
                    Buffer[ Buffer_Finish ] := Character2;
                    Buffer_Finish := My_Index;
                  End;
            End;
       { Set the return value }
        Add_Characters := Okay;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Release_Fast error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Keybuffer object type - look for character.

    This function returns true if there is a character code
    in the buffer, otherwise it returns false.

***********************************************************)

    Function KeyBuffer_Object_Type.Look_For_Character: Boolean;
      Const
        Title = 'KeyBuffer_Object_Type.Look_For_Character';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef VirtualPascal}
        Default_Delay( 0 );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Check the buffer }
        Look_For_Character := Buffer_Start <> Buffer_Finish;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Keybuffer object type - Get character.

    This function takes a character code off of the buffer
    if there is one on it, otherwise it waits for a
    character to be put in the  buffer.

***********************************************************)

    Function KeyBuffer_Object_Type.Get_Character: Char;
      Const
        Title = 'KeyBuffer_Object_Type.Get_Character';
      Var
        My_Result: Integer_Type;
        New_Character: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Wait for the buffer to fill outside the lock }
        While Buffer_Start = Buffer_Finish do
          PPTCrt.Delay( 100 );
       { Lock the buffer }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Read the character }
        New_Character := Buffer[ Buffer_Start ];
        Buffer_Start := Get_Next_Location( Buffer_Start );
       { Set the return value }
        Get_Character := New_Character;
       { Release the buffer }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  PPT Maximum Available.

    As previously defined.

***************************************)

    Function PPT_MaxAvail: Maximum_Size;
      Var
        Hold: Maximum_Size;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'PPT_MaxAvail starting' );
       {$EndIf}
       { Get the available memory }
        Hold := BlockAvail;
       { Set the return value }
        PPT_MaxAvail := Hold;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'PPT_MaxAvail finished, result is', Hold );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sound.

    As previously defined.

***************************************)

    Procedure Sound( Frequency, Duration: LongInt );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound starting' );
       {$EndIf}
       {$IfDef BeOS}
        CRT.Sound( Frequency );
        CRT.Delay( Duration );
        CRT.NoSound;
       {$Else}
       {$IfDef Linux}
       {$IfDef FreePascal}
        CRT.Sound( Frequency );
        CRT.Delay( Duration );
        CRT.NoSound;
       {$EndIf} {FP}
       {$Else}
       {$IfDef MSDOS}
        CRT.Sound( Frequency );
        CRT.Delay( Duration );
        CRT.NoSound;
       {$Else}
       {$IfDef OS2}
        My_Result := DosBeep( Frequency, Duration );
       {$Else}
       {$IfDef WindowsAll}
        Beep( Frequency, Duration );
       {$Else}
        Not yet implemented.
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {MSDOS}
       {$EndIf} {Lnx}
       {$EndIf} {BeOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Sound finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Default keypressed.

    This function returns true if there
    is a keycode in the buffer, other-
    wise it returns false.

***************************************)

    Function Default_KeyPressed: Boolean; Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_KeyPressed starting' );
       {$EndIf}
        Default_KeyPressed := KeyBoard_Buffer.Look_For_Character;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_KeyPressed finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Default readkey.

    This function takes a keycode out of
    the buffer or waits until a keycode
    is put in and returns that if the
    buffer is empty when it's initially
    called.

***************************************)

    Function Default_ReadKey: Char; Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_ReadKey starting' );
       {$EndIf}
        Default_ReadKey := KeyBoard_Buffer.Get_Character;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Default_ReadKey finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Add keycode.

    As previously defined.

***************************************)

    Procedure Add_KeyCode( New_Code: Char );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_KeyCode starting' );
       {$EndIf}
        If not KeyBoard_Buffer.Add_Character( New_Code )
          then
            Sound( 1000, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_KeyCode finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Keybuffer set up.

    As previously defined.

***************************************)

    Procedure KeyBuffer_Set_Up;
      Const
        Title = 'KeyBuffer_Set_Up';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the object }
        My_Result := 0;
        KeyBoard_Buffer.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': KeyBoard_Buffer.Start error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PPTCrt.' + Title + ': KeyBoard_Buffer.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfDef FreePascal}
        PPTCrt.KeyPressed := @Default_KeyPressed;
        PPTCrt.ReadKey := @Default_ReadKey;
        PPTCrt.Delay := @Default_Delay;
       {$Else}
        PPTCrt.KeyPressed := Default_KeyPressed;
        PPTCrt.ReadKey := Default_ReadKey;
        PPTCrt.Delay := Default_Delay;
       {$EndIf} {FP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Delphi}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Override Delay.

    This procedure delays the program
    for a fraction of a second.

***************************************)

    Procedure Override_Delay( MS: Integer ); Far;
      Begin
        Semaphor.Delay( MS );
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Delphi}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get Keyboard status.

    As previously defined.

***************************************)

    Procedure Get_KeyBoard_Status( Var Shift, Control, Alternate, Insert, CapLock, ScroLock, Numlock: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Status starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Alternate :=  ( Keyboard_Status_Byte1 and $08 ) <> 0;
        Control :=  ( Keyboard_Status_Byte1 and $04 ) <> 0;
        Shift :=  ( Keyboard_Status_Byte1 and $02 ) + ( Keyboard_Status_Byte1 and $01 ) <> 0;
        Insert := ( Keyboard_Status_Byte2 and $80 ) <> 0;
        CapLock := ( Keyboard_Status_Byte2 and $40 ) <> 0;
        NumLock := ( Keyboard_Status_Byte2 and $20 ) <> 0;
        ScroLock := ( Keyboard_Status_Byte2 and $10 ) <> 0;
       {$Else}
        Shift := Shift_On;
        Control := Control_On;
        Alternate := Alternate_On;
        Insert := Insert_On;
        CapLock := CapLock_On;
        NumLock := NumLock_On;
        ScroLock := ScroLock_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Status finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set Keyboard status.

    As previously defined.

***************************************)

    Procedure Set_KeyBoard_Status( Shift, Control, Alternate, Insert, CapLock, ScroLock, NumLock: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Status starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Shift_On := Shift;
        Control_On := Control;
        Alternate_On := Alternate;
        Insert_On := Insert;
        Caplock_On := CapLock;
        ScroLock_On := ScroLock;
        NumLock_On := NumLock;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Status finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set Keyboard ...

    As previously defined.

***************************************)

    Procedure Set_KeyBoard_Shift( Shift: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Shift starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Shift_On := Shift;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Shift finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_Control( Control: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Control starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Control_On := Control;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Control finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_Alternate( Alternate: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Alternate starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Alternate_On := Alternate;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Alternate finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_Insert( Insert: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Insert starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Insert_On := Insert;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_Insert finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_CapLock( CapLock: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_CapLock starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Caplock_On := CapLock;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_CapLock finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_ScroLock( ScroLock: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_ScroLock starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        ScroLock_On := ScroLock;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_ScroLock finished' );
       {$EndIf}
      End;

    Procedure Set_KeyBoard_NumLock( NumLock: Boolean );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_NumLock starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        NumLock_On := NumLock;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_KeyBoard_NumLock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Keyboard ...

    As previously defined.

***************************************)

    Function Get_KeyBoard_Shift: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Shift starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_Shift := ( Keyboard_Status_Byte1 and $02 ) + ( Keyboard_Status_Byte1 and $01 ) <> 0;
       {$Else}
        Get_KeyBoard_Shift := Shift_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Shift finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_Control: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Control starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_Control := ( Keyboard_Status_Byte1 and $04 ) <> 0;
       {$Else}
        Get_KeyBoard_Control := Control_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Control finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_Alternate: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Alternate starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_Alternate :=  ( Keyboard_Status_Byte1 and $08 ) <> 0;
       {$Else}
        Get_KeyBoard_Alternate := Alternate_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Alternate finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_Insert: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Insert starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_Insert := ( Keyboard_Status_Byte2 and $80 ) <> 0;
       {$Else}
        Get_KeyBoard_Insert := Insert_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_Insert finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_CapLock: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_CapLock starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_CapLock := ( Keyboard_Status_Byte2 and $40 ) <> 0;
       {$Else}
        Get_KeyBoard_CapLock := CapLock_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_CapLock finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_ScroLock: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_ScroLock starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_ScroLock := ( Keyboard_Status_Byte2 and $10 ) <> 0;
       {$Else}
        Get_KeyBoard_ScroLock := ScroLock_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_ScroLock finished' );
       {$EndIf}
      End;

    Function Get_KeyBoard_NumLock: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_NumLock starting' );
       {$EndIf}
       {$IfDef MSDOS}
       { Poll the status }
        Get_KeyBoard_NumLock := ( Keyboard_Status_Byte2 and $20 ) <> 0;
       {$Else}
        Get_KeyBoard_NumLock := NumLock_On;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_KeyBoard_NumLock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

{new}

(***************************************

  Procedure:  Add keycodes.

    As previously defined.

***************************************)

    Procedure Add_KeyCodes( First_Code, Second_Code: Char );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_KeyCode starting' );
       {$EndIf}
        If not KeyBoard_Buffer.Add_Characters( First_Code, Second_Code )
          then
            Sound( 1000, 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_KeyCode finished' );
       {$EndIf}
      End;

{new}

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the functions.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PPTCrt starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'PPTCrt.Txt', 'Unit starting' );
   {$EndIf}
   {$IfNDef TurboPascal}
    PPTCrt.Delay := Nil;
    PPTCrt.ReadKey := Nil;
    PPTCrt.KeyPressed := Nil;
   {$EndIf} {TP}
   {$IfNDef Delphi}
   {$IfNDef FreePascal}
   {$IfNDef MSDOS}
    PPTCrt.Delay := CRT.Delay;
   {$Else}
    PPTCrt.Delay := Semaphor.Delay; {or Default_Delay}
   {$EndIf} {MSDOS}
    PPTCrt.ReadKey := CRT.ReadKey;
    PPTCrt.KeyPressed := CRT.KeyPressed;
   {$Else}
   {$IfNDef WindowsAll}
   {$IfDef FreePascal}
    PPTCrt.Delay := @Semaphor.Delay;
   {$Else}
    PPTCrt.Delay := @CRT.Delay;
   {$EndIf} {FP}
    PPTCrt.ReadKey := @CRT.ReadKey;
    PPTCrt.KeyPressed := @CRT.KeyPressed;
   {$EndIf} {Win}
   {$EndIf} {FP}
   {$Else}
    PPTCrt.Delay := @OverRide_Delay;
   {$EndIf} {Delphi}
   {$IfNDef MSDOS}
    Shift_On := False;
    Insert_On := False;
    NumLock_On := False;
    Control_On := False;
    CapLock_On := False;
    ScroLock_On := False;
    Alternate_On := False;
   {$EndIf} {MSDOS}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PPTCrt started' );
   {$EndIf}
  End.


