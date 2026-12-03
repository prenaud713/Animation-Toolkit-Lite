(*****************************************************************************

  Dialog System Core
    Unit version 1.20

  This unit holds common elements for DlgCore8 and DlgCoreT.

  How it works:
    This unit is quite complex and performs most drawing internally in such
    a way that it attempts to minimize the amount of screen access and time
    needed to refresh itself.  This makes its memory requirements increase.
    It's designed to give the system a very flexable degree of control in how
    to implement it's appearance and signaling mechanism.

  Features:
    Flexible dialog system makes various methods easy to expand.
    Allows for solid color, dithering and textured mapped elements throughout
      the system for all elements.
    Supports mouse movements and clicking.
    Supports keystroke capturing.
    Multiple modes ensure the system can use minimal amount of memory if
      needed.
    Supplies it's own internal cursor pointer when necessary.
    Contains a wealth of predefined definitions and easily accepts new ones.

  Limitations:
    Currently requires in-depth knowledge in order to use it effectively.
    Currently does not support animated textures.

  Warnings:
    This unit is very complex and has little support for tracing error
      conditions across the unit controls.

  Versions
    1.00 - Original version seperated from DlgCore8 and DlgCoreT units.
    1.10 - Updated code for better error handling.
    1.11 - Updated code for tracing.
    1.12 - Minor change to reduce code size.
    1.20 - Changes for scroll wheel support and some consolidation.

  Authors:
    Paul Renaud - 2016-2024, 2003, 2002, 2000, 1999, 1993, 1989.

  Dedication:
    In memory of St. Francis.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit DlgCore;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      PointSys,
      Semaphor;

    Const
     { These constants define the event codes passed back through the
       system calls. }
      Event_None = 0;
      Event_Finished = 1;
      Event_Abandon = 2;
      Event_Button_Pressed = 3;
      Event_Button_Held = 4;
      Event_Button_Released = 5;
      Event_Selection_Altered = 6;
      Event_Dialog_Moved = 7;
      Event_Redraw = 8;

      Event_Up = 9;
      Event_Down = 10;
      Event_Left = 11;
      Event_Right = 12;

      Event_PageUp = 13;
      Event_PageDown = 14;
      Event_PageLeft = 15;
      Event_PageRight = 16;

      Event_Scroll_Up = 17;
      Event_Scroll_Down = 18;
      Event_Scroll_Left = 19;
      Event_Scroll_Right = 20;

      Event_Reposition = 21;

     { Defines the application type for compilers }
     {$IfDef MSDOS}
      ApplicationType = 0;
     {$EndIf}
     {$IfDef WindowsAll}
      ApplicationType = 1;
     {$EndIf}

     { These are the legitimate values for word separators. }
      Word_Separators: Set of Char = [ ' ', '.', ':', ',', '(', ')', '{', '}', '[', ']',
                                       '<', '>', '?', '/', ';', '!', '@', '^', '&', '*',
                                       '-', '+', '\', '~', '`', '=', '|', '''' ];

     { Defines some of the keycodes }
      Nul_Code = #3;
      Tab_Code = #9;
      Space_Code = #32;
      Escape_Code = #27;
      Shift_Tab_Code = #15;
      Enter_Code = #13;
     { Defines the Alt codes }
      Alt_Q_Code = #16;
      Alt_W_Code = #17;
      Alt_E_Code = #18;
      Alt_R_Code = #19;
      Alt_T_Code = #20;
      Alt_Y_Code = #21;
      Alt_U_Code = #22;
      Alt_I_Code = #23;
      Alt_O_Code = #24;
      Alt_P_Code = #25;
      Alt_A_Code = #30;
      Alt_S_Code = #31;
      Alt_D_Code = #32;
      Alt_F_Code = #33;
      Alt_G_Code = #34;
      Alt_H_Code = #35;
      Alt_J_Code = #36;
      Alt_K_Code = #37;
      Alt_L_Code = #38;
      Alt_Z_Code = #44;
      Alt_X_Code = #45;
      Alt_C_Code = #46;
      Alt_V_Code = #47;
      Alt_B_Code = #48;
      Alt_N_Code = #49;
      Alt_M_Code = #50;
     { Defines the function key codes }
      F1_Code = #59;
      F2_Code = #60;
      F3_Code = #61;
      F4_Code = #62;
      F5_Code = #63;
      F6_Code = #64;
      F7_Code = #65;
      F8_Code = #66;
      F9_Code = #67;
      F10_Code = #68;
      End_Code = #79;
      Home_Code = #71;
      PageUp_Code = #73;
      Insert_Code = #82;
      Delete_Code = #83;
      PageDown_Code = #81;
      Up_Arrow_Code = #72;
      Down_Arrow_Code = #80;
      Left_Arrow_Code = #75;
      Right_Arrow_Code = #77;
     { Defined the control key codes }
      Control_A_Code = #1;
      Control_B_Code = #2;
      Control_C_Code = #3;
      Control_D_Code = #4;
      Control_E_Code = #5;
      Control_F_Code = #6;
      Control_G_Code = #7;
      Control_H_Code = #8;
      Control_I_Code = #9;
      Control_J_Code = #10;
      Control_K_Code = #11;
      Control_L_Code = #12;
      Control_M_Code = #13;
      Control_N_Code = #14;
      Control_O_Code = #15;
      Control_P_Code = #16;
      Control_Q_Code = #17;
      Control_R_Code = #18;
      Control_S_Code = #19;
      Control_T_Code = #20;
      Control_U_Code = #21;
      Control_V_Code = #22;
      Control_W_Code = #23;
      Control_X_Code = #24;
      Control_Y_Code = #25;
      Control_Z_Code = #26;
      Control_End_Code = #117;
      Control_Home_Code = #119;
      Control_PageUp_Code = #132;
      Control_PageDown_Code = #118;
      Control_Left_Arrow_Code = #115;
      Control_Right_Arrow_Code = #116;

(*************************************************

  These types are used internally by the dialog
    system.  They are defined here for use by
    outside resources to expand and alter the
    dialog system.

*************************************************)

    Type
     { Defines the various states of the dialog elements }
      Flag_Type = Set of ( Pressed, Displayed, Selectable, Selected,
                           Needs_Reconstruction, Stick, Always_Redraw, Take_Double );

     { Defines the various dialog element styles }
      Draw_Style_Type = ( Draw_Solid,
                          Draw_Textured,
                          Draw_Dithered_Vertical,
                          Draw_Dithered_Horizontal );

     { Defines the base dialog element }
      ECore_Type = Object( Semaphore_Object_Type )
                     X,
                     Y: LongInt;
                     Width,
                     Height: Word;
                     Flags: Flag_Type;
                     Draw_Style: Draw_Style_Type;
                     Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                    {$IfDef FreePascal}
                     Destructor Finish; virtual;
                    {$Else}
                     Destructor Finish( Var My_Result: Integer_Type ); virtual;
                    {$EndIf}
                     Procedure Accept_Doubleclicks;
                     Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                       My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                     Procedure Alter_Stickiness( Turn_On: Boolean );
                     Function  Change_Position( Change_X, Change_Y: LongInt ): Integer_Type;
                     Procedure Clear_Selections; virtual;
                     Function  Display: Integer_Type;
                     Function  Get_Height: Word;
                     Function  Get_Width: Word;
                     Function  Hide: Integer_Type;
                     Procedure Internal_Change_Position( Change_X, Change_Y: LongInt );
                     Procedure Internal_Display; virtual;
                     Procedure Internal_Hide; virtual;
                     Procedure Internal_Reset_Rebuild_Path; virtual;
                     Function  Make_Selectable: Integer_Type;
                     Procedure Post_Action( Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); virtual;
                     Procedure Reject_Doubleclicks;
                     Function  Set_Draw_Style( New_Style: Draw_Style_Type ): Integer_Type;
                     Function  Set_Position( New_X, New_Y: LongInt ): Integer_Type;
                     Procedure Task( Var Event_Code, Acting_Element: LongInt ); virtual;
                   End;

(***************************************

  Procedure:  Truncate string.

    This procedure takes the given
    string and clips it at the given
    boundaries.  If the string extends
    out of the boundaries, then the
    string is padded with blanks.

***************************************)

    Procedure Truncate_String( Var Data: String; Start: Byte );

(***************************************

  Procedure:  My default action.

    This procedure defines the default
    action of the button element type.

***************************************)

    Procedure My_Default_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );

{----------------------------------------------------------------------------}

  Implementation

   { This switch allows the compiler to generate additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Element Core Type - Start.

    This method starts and initializes the Element
    Core type.

*************************************************)

    Constructor ECore_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'ECore_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base element }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Initialize error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the internal variables }
        X := 0;
        Y := 0;
        Width := New_Width;
        Height := New_Height;
        Draw_Style := Draw_Solid;
        Flags := [ Needs_Reconstruction, Stick, Take_Double ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Element Core Type - Finish.

    This method releases the element and it's
    internal resources.  If returns zero if it's
    successful, otherwise an error code.

*************************************************)

    Destructor ECore_Type.Finish;
      Const
        Title = 'ECore_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { First finish the object }
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
        My_Result := Semaphore_Object_Type.Get_Error_Code;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Semaphore_Object_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Semaphore_Object_Type.Finish error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element Core Type - Internal reset rebuilding path.

    This procedure is defined to be overriden.

***********************************************************)

    Procedure ECore_Type.Internal_Reset_Rebuild_Path;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Internal_Reset_Rebuild_Path called' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Set draw style.

    This function sets the drawing style for the
    element and sets the rebuilding flag.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function ECore_Type.Set_Draw_Style( New_Style: Draw_Style_Type ): Integer_Type;
      Const
        Title = 'ECore_Type.Set_Draw_Style';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Draw_Style := My_Result;
              Exit;
            End;
       { Set the draw style and rebuild }
        Draw_Style := New_Style;
        Internal_Reset_Rebuild_Path;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Draw_Style := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Set position.

    This function sets the position of the element
    internally to it's parent and set the rebuild
    flag.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function ECore_Type.Set_Position( New_X, New_Y: LongInt ): Integer_Type;
      Const
        Title = 'ECore_Type.Set_Position';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Position := My_Result;
              Exit;
            End;
       { Set the position and rebuild }
        X := New_X;
        Y := New_Y;
        Internal_Reset_Rebuild_Path;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element Core Type - Internal change position.

    This procedure alters the current location by the given
    values and set the rebuild flags.  This is useful for
    moveable dialog boxes.

***********************************************************)

    Procedure ECore_Type.Internal_Change_Position( Change_X, Change_Y: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'ECore_Type.Internal_Change_Position';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Inc( X, Change_X );
        Inc( Y, Change_Y );
        Internal_Reset_Rebuild_Path;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Change position.

    This function changes the position of the
    current element and sets the rebuild flag.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function ECore_Type.Change_Position( Change_X, Change_Y: LongInt ): Integer_Type;
      Const
        Title = 'ECore_Type.Change_Position';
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
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Change_Position := My_Result;
              Exit;
            End;
       { Change the position }
        Internal_Change_Position( Change_X, Change_Y );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Change_Position := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Get width.

    This function returns the width of the
    element.

*************************************************)

    Function ECore_Type.Get_Width: Word;
      Const
        Title = 'ECore_Type.Get_Width';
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
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Width := 0;
              Exit;
            End;
       { Get the data }
        Get_Width := Width;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Get height.

    This function returns the height of the
    element.

*************************************************)

    Function ECore_Type.Get_Height: Word;
      Const
        Title = 'ECore_Type.Get_Height';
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
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Height := 0;
              Exit;
            End;
       { Get the data }
        Get_Height := Height;
       { Release the structure }
        My_Result:= Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Element Core Type - Make selectable.

    This function makes the element selectable for
    the dialog system.  It also sets the rebuild
    flags.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function ECore_Type.Make_Selectable: Integer_Type;
      Const
        Title = 'ECore_Type.Make_Selectable';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Make_Selectable := My_Result;
              Exit;
            End;
       { Change the flags and rebuild }
        Flags := Flags + [ Selectable ];
        Internal_Reset_Rebuild_Path;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Make_Selectable := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Element Core Type - Action.

    This function is called when the
    user clicks on the element or
    presses enter when it's selected.
    It sets up the element structure to
    display or animate the action.
    My_Result returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function ECore_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'ECore_Type.Action';
      Var
        New_Action: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        New_Action := False;
        If Data.Button1 or Data.Button2 or Data.Button3
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Button action produced' );
             {$EndIf}
              New_Action := not ( Pressed in Flags );
              Flags := Flags + [ Pressed ];
              If ( Selectable in Flags ) and not ( Selected in Flags )
                then
                  Begin
                    Clear_Selections;
                    Flags := Flags + [ Selected ];
                  End;
              If New_Action
                then
                  Begin
                    Event_Code := Event_Button_Pressed;
                    Internal_Reset_Rebuild_Path;
                  End
                else
                  Event_Code := Event_Button_Held;
            End
          else
            If Data.VWheel <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Vertical scroll action produced' );
                 {$EndIf}
                  If Data.VWheel < 0
                    then
                      Event_Code := Event_Scroll_Down
                    else
                      Event_Code := Event_Scroll_Up;
                  New_Action := True;
                End
              else
                If Data.HWheel <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Horizontal scroll action produced' );
                     {$EndIf}
                      If Data.HWheel < 0
                        then
                          Event_Code := Event_Scroll_Left
                        else
                          Event_Code := Event_Scroll_Right;
                      New_Action := True;
                    End
                  else
                    Begin
                      New_Action := Pressed in Flags;
                      Flags := Flags - [ Pressed ];
                      If New_Action
                        then
                          Begin
                            Event_Code := Event_Button_Released;
                            Internal_Reset_Rebuild_Path;
                          End;
                    End;
       { Set the return value }
        Action := New_Action;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element Core Type - Clear selections.

    This procedure is defined to be overriden.

*************************************************)

    Procedure ECore_Type.Clear_Selections;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Clear_Selection called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element Core Type - Internal display.

    This procedure is defined to be overriden.

*************************************************)

    Procedure ECore_Type.Internal_Display;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Internal_Display called' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element Core Type - Internal hide.

    This procedure is defined to be overriden.

*************************************************)

    Procedure ECore_Type.Internal_Hide;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Internal_Hide called' );
       {$EndIf}
      End;

(***************************************

  Function:  Element Core Type - Display.

    This function shows the element on
    the screen.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function ECore_Type.Display: Integer_Type;
      Const
        Title = 'ECore_Type.Display';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Display := My_Result;
              Exit;
            End;
       { Perform the operation }
        Internal_Display;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Display := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Element Core Type - Hide.

    This function removes the element
    from the screen. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function ECore_Type.Hide: Integer_Type;
      Const
        Title = 'ECore_Type.Hide';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Hide := My_Result;
              Exit;
            End;
       { Perform the operation }
        Internal_Hide;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Hide := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element Core Type - Alter stickiness.

    This procedure changes the stickiness action
    for the current element.

*************************************************)

    Procedure ECore_Type.Alter_Stickiness( Turn_On: Boolean );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'ECore_Type.Alter_Stickiness';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Turn_On
          then
            Flags := Flags - [ Stick ]
          else
            Flags := Flags + [ Stick ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element Core Type - Accept double-clicks.

    This routine alters the element to accept double-clicks.

***********************************************************)

    Procedure ECore_Type.Accept_Doubleclicks;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'ECore_Type.Accept_Doubleclicks';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Flags := Flags + [ Take_Double ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element Core Type - reject double-clicks.

    This routine alters the element to not accept double-clicks.

***********************************************************)

    Procedure ECore_Type.Reject_Doubleclicks;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'ECore_Type.Reject_Doubleclicks';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Flags := Flags - [ Take_Double ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element Core type - Post action.

    This is the default routine for Post action.
    It does nothing but may be over-ridden.

*************************************************)

    Procedure ECore_Type.Post_Action( Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Post_Action called' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Element Core type - Task.

    This is the default routine for
    Task.  It does nothing, but may be
    overridden if needed.

***************************************)

    Procedure ECore_Type.Task( Var Event_Code, Acting_Element: LongInt );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ECore_Type.Task called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Truncate string.

    As previously defined.

***************************************)

    Procedure Truncate_String( Var Data: String; Start: Byte );
      Var
        Out_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Truncate_String starting' );
       {$EndIf}
        Out_String := Copy( Data, Start, Succ( Length( Data ) - Start ) );
        Data := Out_String;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Truncate_String finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  My default action.

    As previously defined.

***************************************)

    Procedure My_Default_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Default_Action called' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'DLgCore.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DlgCore initialized' );
   {$EndIf}
  End.


