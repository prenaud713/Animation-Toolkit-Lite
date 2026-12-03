(*****************************************************************************

  Dialog System 8
    Unit version 2.20

  This unit is designed to allow easy creating and using Dialog boxes within
    the PPToolkit animation system.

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
    not yet finished.
    Currently requires in-depth knowledge in order to use it effectively.
    Currently does not support animated textures.

  Warnings:
    This unit is very complex and has little support for tracing error
      conditions across the unit controls.

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Virtual Pascal.
    1.20 - Altered code to support additional screenbuff features.
    1.30 - Updated code after unit split.
    1.40 - Updated code to reduce code size.
    1.50 - Updated code to support Free Pascal compiler.
    1.60 - Updated code to use Trace unit and other enhancements.
    1.61 - Updated code for Delphi and Windows64.
    2.00 - Updated code to mirror changes with DlgSysT
    2.10 - Added new color change buttons.
    2.11 - Updated code to fix default toggle label size problem.
    2.12 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.13 - Updated code for updated DlgCore.
    2.14 - Updated code for tracing.
    2.15 - Various code changes for consolidation.
    2.20 - Alterations for Scroll wheel support.

  Authors:
    Paul Renaud - 2016-2024, 2003-1999, 1993, 1989.

  Dedication:
    To my greatnephew Quillen.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EcomStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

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

Unit DlgSys8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+,N+}  { Set unit up for overlays & Numeric co-processor }
   {$EndIf}

    Uses
      DlgCore8,
      Images8,
      ListCore,
      MiscBase,
      PointSys;

    Const
     { These constants define the drawing styles used in Set_Draw_Style. }
      Draw_Bitmap = 0;
      Draw_Single_Color = 1;
      Draw_Varied_Vertical = 2;
      Draw_Varied_Horizontal = 3;

     { These characters define the look of the editing cursor. }
      Cursor_Normal = '_';
      Cursor_Overwrite = #220;

(***************************************

  These types are used internally by the
    dialog system.  They are defined
    here for use by outside resources to
    expand and alter the dialog system.

***************************************)

    Type
      Element_Type_Pointer = ^Element_Type;

     { This defines the text element type }
      Text_Element_Type_Pointer = ^Text_Element_Type;
      Text_Element_Type = Object( Element_Type )
                            Text_X,
                            Text_Y: Integer;
                            Text_Data: String;
                            Text_Color: Byte;
                            Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                            Procedure Internal_Draw; virtual;
                            Function  Internal_Get_String: String; virtual;
                            Procedure Set_Text( New_X, New_Y: Integer; New_Text: String; New_Text_Color: Byte );
                          End;

     { This defines the button element type }
      Button_Procedure_Type = Procedure( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );
      Button_Element_Type_Pointer = ^Button_Element_Type;
      Button_Element_Type = Object( Text_Element_Type )
                              Button_Action: Button_Procedure_Type;
                              Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                              Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                              Procedure Internal_Draw; virtual;
                             Private
                              Procedure Set_Action( My_Action: Button_Procedure_Type );
                            End;

     { This defines the dialog element type }
      Dialog_Type_Pointer = ^Dialog_Type;
      Dialog_Type = Text_Element_Type;

     { This defines the bar button element type }
      Bar_Button_Element_Type_Pointer = ^Bar_Button_Element_Type;
      Bar_Button_Element_Type = Object( Button_Element_Type )
                                  Procedure Internal_Draw; virtual;
                                End;

     { This defines the box menu element type }
      Box_Menu_Type = packed Record
                        Total: LongInt;
                        List: List_Type;
                      End;

     { This defines the toggle element type }
      Toggle_String = String[ 10 ];
      Toggle_Element_Type_Pointer = ^Toggle_Element_Type;
      Toggle_Element_Type = Object( Text_Element_Type )
                              Toggle: ^Boolean;
                              True_String,
                              False_String: Toggle_String;
                              True_Color,
                              False_Color: Byte;
                              Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                              Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                              Procedure Alter_Button( On_String: String; On_Color: Byte; Off_String: String; Off_Color: Byte );
                              Function  Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                                     Var Event_Code, Acting_Element, My_Result: LongInt;
                                                     Extra: Pointer ): Boolean; virtual;
                              Procedure Internal_Draw; virtual;
                            End;

(***************************************

  Function:  Make dialog box.

    This function attempts to create a
    dialog box of the given dimensions
    and puts a title bar across the top
    with the given text string in it.
    It returns nil if it fails.

***************************************)

    Function Make_Dialog_Box( Width, Height: Word; Dialog_Title: String ): Dialog_Type_Pointer;

(***************************************

  Function:  Make button.

    This function attempts to create a
    dialog box button of the given
    dimenstions.  The button may have a
    string or a bitmap or both
    associated with it.  My_Action is
    an optional procedure that is
    called when the button is pressed.
    It returns nil if it fails.

***************************************)

    Function Make_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                          My_Action: Button_Procedure_Type ): Button_Element_Type_Pointer;

(***************************************

  Function:  Make vertical slider.

    This function attempts to create a
    slider element of the given
    dimensions.  The slider has two
    colors associated with it that are
    drawn based on the value passed with
    Data.

    Note that Data is used during the
      duration of the life of this
      element so it should not be
      discarded before this element is
      destroyed.

    It returns nil if it fails.

***************************************)

    Function Make_Vertical_Slider( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                   Var Data: Word; Index: Word ): Element_Type_Pointer;

(***************************************

  Function:  Make menu bar.

    This function attempts to create a
    bar type menu of the given with.  It
    returns nil if it fails.

***************************************)

    Function Make_Menu_Bar( Width: Word ): Element_Type_Pointer;

(***************************************

  Function:  Make bar button.

    This function attemtps to create a
    button for the bar type menu.  It
    can use both text or bitmap elements
    and has an optional action procedure
    that can be of great use in creating
    sub-menus (drop down).  It returns
    nil if it fails.

***************************************)

    Function Make_Bar_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                              My_Action: Button_Procedure_Type ): Bar_Button_Element_Type_Pointer;

(***************************************

  Function:  Make drop down menu.

    This function attempts to create a
    drop down type menu of the given
    dimensions.  It returns nil if it
    fails.

***************************************)

    Function Make_Drop_Down_Menu( Width, Height: Word ): Element_Type_Pointer;

(***************************************

  Function:  Make drop down menu button.

    This function attemtps to create a
    drop down menu button of the given
    dimensions.  It can contain either
    text or a bitmap or both and can
    also handle an action procedure
    that's activated when it's pressed.
    It returns nil if it fails.

***************************************)

    Function Make_Drop_Down_Menu_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                                         My_Action: Button_Procedure_Type ): Bar_Button_Element_Type_Pointer;

(***************************************

  Function:  Make color box.

    This function attemtps to make a
    color box of the given colors.  It
    returns nil if it fails.

***************************************)

    Function Make_Color_Box( Width, Height: Word; Var My_Red, My_Blue, My_Green: Word ): Element_Type_Pointer;

(***************************************

  Function:  Make menu box.

    This function attemtps to make a
    menu box of the given dimensions.
    Supplying True for Vertical or
    Horizontal scroll bar will create
    the coorsponding scroll bar on the
    box menu.  The menu should be
    predefined before it gets sent to
    this function.  It will return nil
    if it fails.

***************************************)

    Function Make_Menu_Box( Width, Height: Word; Vertical_Scroll_Bar, Horizontal_Scroll_Bar: Boolean;
                            Var Menu: Box_Menu_Type ): Element_Type_Pointer;

(***************************************

  Function:  Get element number.

    This function returns the unique
    element number assigned to a given
    element after it's create.  This is
    necessary for using the return
    method to determine what choice was
    taken.

***************************************)

    Function Get_Element_Number( Var Element: Element_Type ): LongInt;

(***************************************

  Procedure:  Dispose resources.

    This procedure will dispose of all
    the elements and sub-elements of the
    given object.  After this routine is
    called, the entire object and it's
    sub-objects will be invalid.

***************************************)

    Procedure Dispose_Resources( Var My_Object );

(***************************************

  Procedure:  Initialize the box menu.

    This procedure must be called before
    adding any item to the box menu.  It
    initializes the box menu variable
    for later use.

***************************************)

    Procedure Initialize_Box_Menu( Var Menu: Box_Menu_Type );

(*************************************************

  Function:  Insert choice on top of the box menu.

    This function accepts a string holding the
    choice to be displayed on the screen and a
    code which will be returned to the program in
    the event that this choice is selected.
    Insertion functions only allocate the minimum
    amount of memory necessary to store the data
    to prevent waste.  The previous top item is
    moved down the list.  If it fails, it returns
    false.

*************************************************)

    Function Insert_Top_Box_Menu( Var Menu: Box_Menu_Type; New_String: String; New_Code: Word ): Boolean;

(***********************************************************

  Function:  Insert choice on bottom of the box menu.

    This function accepts a string holding the choice to be
    displayed on the screen and a code which will be
    returned to the program in the event that this choice is
    selected.  The previous bottom item is moved up the
    list.  If it fails, it returns false.

***********************************************************)

    Function Insert_Bottom_Box_Menu( Var Menu: Box_Menu_Type; New_String: String; New_Code: Word ): Boolean;

(*************************************************

  Procedure:  Dispose of the allocated box menu.

    This procedure will deallocate all the memory
    taken up by the given menu and return it for
    program use.  It then will reinitialize the
    menu.

*************************************************)

    Procedure Dispose_Box_Menu( Var Menu: Box_Menu_Type );

(***********************************************************

  Procedure:  Remove the top choice on the box menu.

    This procedure will remove and deallocate the memory of
    the top choice on the menu.  All succeeding choices are
    moved upward.

***********************************************************)

    Procedure Remove_Top_Box_Menu( Var Menu: Box_Menu_Type );

(***********************************************************

  Procedure:  Remove the bottom choice on the box menu.

    This procedure will remove and deallocate the memory of
    the bottom choice on the menu.  All preceding choices
    remain the same.

***********************************************************)

    Procedure Remove_Bottom_Box_Menu( Var Menu: Box_Menu_Type );

(*************************************************

  Function:  Get from the top of the box menu.

    This function is designed to return the string
    at the top of the box menu.

*************************************************)

    Function Get_Top_Box_Menu( Var Menu: Box_Menu_Type ): String;

(***********************************************************

  Function:  Get the last item selected of the box menu.

    This function is designed to return the string at the
    last selection spot in the box menu.

***********************************************************)

    Function Get_Last_Box_Menu( Var Menu: Box_Menu_Type ): String;

(*************************************************

  Function:  Get from the bottom of the box menu.

    This function is designed to return the string
    at the bottom of the box menu.

*************************************************)

    Function Get_Bottom_Box_Menu( Var Menu: Box_Menu_Type ): String;

(***************************************

  Function:  Alter Memory mode.

    This function alters the memory
    usage mode.  When True, it releases
    the memory it doesn't need to save
    space, otherwise it retains it to
    save time.

***************************************)

    Procedure Alter_Memory_Mode( Save_Memory: Boolean );

(***************************************

  Function:  Set draw style.

   This function attempts to change the
   draw style.  It returns zero if
   successful, otherwise an error code.

***************************************)

    Function Set_Draw_Style( Var Element: Element_Type; Style: Byte ): Integer_Type;

(***************************************

  Function:  Make vertical progress bar.

    This function attempts to create a
    vertical progress element.  The bar
    has two colors associated with it
    that are drawn based on the value
    passed with Data.  Note that Data is
    used during the duration of the life
    of this element so it should not be
    discarded before this element is
    destroyed.  It returns nil if it
    fails.

***************************************)

    Function Make_Vertical_Progress_Bar( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                         Var Data: Word; Stop_On_Full: Boolean ): Element_Type_Pointer;

(*************************************************

  Function:  Make Horizontal progress bar.

    This function attempts to create a Horizontal
    progress element.  The bar has two colors
    associated with it that are drawn based on the
    value passed with Data.  Note that Data is
    used during the duration of the life of this
    element so it should not be discarded before
    this element is destroyed.  It returns nil if
    it fails.

*************************************************)

    Function Make_Horizontal_Progress_Bar( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                           Var Data: Word; Stop_On_Full: Boolean ): Element_Type_Pointer;

(***************************************

  Function:  Make String edit box.

    This function attempts to create a
    string editing box in which the user
    can edit a string using the standard
    editing functions.  It returns nil
    if it fails.

***************************************)

    Function Make_String_Edit_Box( Width, Height: Word; Var Data: String; Allow_Selection: Boolean ): Element_Type_Pointer;

(***************************************

  Function:  Make Toggle button.

    This function attempts to create a
    toggle button with which the user is
    able to change a toggle button from
    true to false to turn on and off a
    feature.  It returns nil if it
    fails.

***************************************)

    Function Make_Toggle_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                                 Var Toggle_Variable: Boolean ): Toggle_Element_Type_Pointer;

(***************************************

  Function:  Make Text box.

    This function attempts to create a
    text box.  A Width or Height value
    of zero will enable the routine to
    calculate the optimal size, other-
    wise the supplied size is used.  It
    returns nil if it fails.

***************************************)

    Function Make_Text_Box( Width, Height: Word; Data: String; Text_Color: Byte ): Element_Type_Pointer;

(***************************************

  Function:  Make Real edit box.

    This function attempts to create a
    real number edit box with which the
    user can alter a number's value.
    The box turns green for a valid
    number, otherwise it turns red.  The
    last valid number is retained as the
    return number.  It returns nil if it
    fails.

***************************************)

    Function Make_Real_Edit_Box( Width, Height: Word; Var Number: Extended; Allow_Selection: Boolean ): Element_Type_Pointer;

(***************************************

  Function:  Make Integer edit box.

    This function attempts to create a
    Integer number edit box with which
    the user can alter a number's value.
    The box turns green for a valid
    number, otherwise it turns red.  The
    last valid number is retained as the
    return number.  It returns nil if it
    fails.

***************************************)

    Function Make_Integer_Edit_Box( Width, Height: Word; Var Number: LongInt; Allow_Selection: Boolean ): Element_Type_Pointer;

(***************************************

  Function:  Make Color change button.

    This function attempts to create a
    color change button with which the
    user can alter the color values to
    the button's color when the user
    presses on it.  It returns nil if it
    fails.

***************************************)

    Function Make_Color_Change_Button( Width, Height: Word; My_Text: String; Var My_Red,
                                       My_Blue, My_Green: Word ): Button_Element_Type_Pointer;

{----------------------------------------------------------------------------}

  Implementation

   { This switch enables the compiler to generate additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      DlgCore,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfNDef SpeedPascal}
      ImgCore8,
     {$IfDef OS2}
      OS2Supp,
     {$EndIf} {OS2}
     {$EndIf} {SP}
      MemLock,
      PPTCrt,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Const
     { Defines the size of the normal buttons }
      Button_Width = 10;
      Button_Height = 12;

     { Defines the row limit for the box menu }
      Row_Limit = 250;

     { Defines the height of the box menu element }
      Text_Height = 10;

     { Defines the height of the bar element }
      Bar_Height = Text_Height;

     { Defines the width of text character }
      Character_Width = 8;

     { This constant defines if the clipboard is altered with a block move }
      Copy_To_Clipboard_On_Move = True;

     { This defines the default toggle string }
      Toggle_Default_True: Toggle_String = '[X]';
      Toggle_Default_False: Toggle_String = '[ ]';

    Type
     { This defines the orientation }
      Orientation_Type = ( Horizontal, Vertical, Both );

     { This defines the title bar type }
      Title_Bar_Element_Type_Pointer = ^Title_Bar_Element_Type;
      Title_Bar_Element_Type = Object( Text_Element_Type )
                                 Last_Data: Pointer_Data_Type;
                                 Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                 Function Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                  My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                               End;

     { This defines the slide bar type }
      Slide_Bar_Element_Type_Pointer = ^Slide_Bar_Element_Type;
      Slide_Bar_Element_Type = Object( Element_Type )
                                 Slide_Data: ^Word;
                                 Old_Slide_Data,
                                 Slide_Index_Amount: Word;
                                 Which_Way: Orientation_Type;
                                 Stop_On_Full: Boolean;
                                 Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                 Function Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                  My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                                 Procedure Internal_Draw; virtual;
                                 Procedure Set_Up( Var New_Data: Word; Index_Amount: Word );
                                 Procedure Task( Var Event_Code, Acting_Element: LongInt ); virtual;
                               End;

     { This defines the extended button type }
      Extended_Button_Element_Type_Pointer = ^Extended_Button_Element_Type;
      Extended_Button_Element_Type = Object( Button_Element_Type )
                                       Extended_Data: ^Word;
                                       Extended_Index_Amount: Word;
                                       Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                       Function  Action( Var Data: Pointer_Data_Type;
                                                         Var Event_Code, Acting_Element, My_Result: LongInt;
                                                         Extra: Pointer ): Boolean; virtual;
                                       Procedure Set_Up( Var New_Data: Word; New_Index: Word );
                                     End;

     { This defines the color box type }
      Color_Box_Type_Pointer = ^Color_Box_Type;
      Color_Box_Type = Object( Element_Type )
                         Red_Data_Pointer,
                         Blue_Data_Pointer,
                         Green_Data_Pointer: ^Word;
                         Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                         Procedure Internal_Draw; virtual;
                         Procedure SetUp( Var New_Red, New_Blue, New_Green: Word );
                       End;

     { This defines the position element }
      Position_Type = packed Record
                        Supervisor: Element_Type_Pointer;
                        Vertical,
                        Horizontal: Word;
                      End;

     { This defines the menu box type }
      Menu_Box_Type_Pointer = ^Menu_Box_Type;
      Menu_Box_Type = Object( Element_Type )
                        Menu: ^Box_Menu_Type;
                        Frame_Top,
                        Frame_Bottom: Pointer;
                        Start_Row,
                        Frame_Height,
                        Final_Height: Integer;
                        Text_Color,
                        HighLight_Color,
                        HighLight_Text_Color: Byte;
                        VPosition,
                        HPosition: Position_Type;
                        Constructor Start( New_Width, New_Height: Word; Var New_Menu: Box_Menu_Type;
                                           Var My_Result: Integer_Type );
                        Function  Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                               Var Event_Code, Acting_Element, My_Result: LongInt;
                                               Extra: Pointer ): Boolean; virtual;
                        Procedure Internal_Draw; virtual;
                        Procedure Post_Action( Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); virtual;
                       Private
                        Function  Button_Reposition: LongInt;
                        Function  Button_Up_Arrow: LongInt; virtual;
                        Function  Button_Down_Arrow: LongInt; virtual;
                        Function  Button_Left_Arrow: LongInt; virtual;
                        Function  Button_Right_Arrow: LongInt; virtual;
                        Function  Button_Page_Up: LongInt; virtual;
                        Function  Button_Page_Down: LongInt; virtual;
                        Function  Button_Page_Left: LongInt; virtual;
                        Function  Button_Page_Right: LongInt; virtual;
                        Function  Calculate_Scroll_Vertical: Word;
                        Function  Calculate_Scroll_Horizontal: Word;
                      End;

     { This defines the moveable button type }
      Moveable_Button_Element_Type_Pointer = ^Moveable_Button_Element_Type;
      Moveable_Button_Element_Type = Object( Element_Type )
                                       Last_Data: Pointer_Data_Type;
                                       Position: ^Position_Type;
                                       Maximum_X,
                                       Maximum_Y: Word;
                                       Orientation: Orientation_Type;
                                       Constructor Start( New_Width, New_Height, VMovement,
                                                          HMovement: Word; Var My_Result: Integer_Type );
                                       Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                         My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                                       Procedure Internal_Draw; virtual;
                                       Procedure Set_Up( Var Where: Position_Type; Var Supervisor: Element_Type );
                                      Private
                                       Procedure Horizontal_Movement( New_X: LongInt );
                                       Procedure Vertical_Movement( New_Y: LongInt );
                                     End;

     { This defines the slide element type }
      Slide_Element_Type_Pointer = ^Slide_Element_Type;
      Slide_Element_Type = Object( Element_Type )
                             Point_X,
                             Point_Y: LongInt;
                             Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                             Function Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                              My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                             Function Inside( P_X, P_Y: LongInt; Var P_Data: Pointer_Data_Type;
                                              Var Action_Taken: Boolean; Var Event_Code, Acting_Element,
                                              My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                           End;

     { This defines the clipboard type }
      Clipboard_Type = Object( Semaphore_Object_Type )
                         Data: String;
                       End;

     { Definition of the editable string element }
      Text_Edit_Element_Type_Pointer = ^Text_Edit_Element_Type;
      Text_Edit_Element_Type = Object( Text_Element_Type )
                                 Text_Pointer: ^String;
                                 Where_X,
                                 Where_Y,
                                 Cursor_Color: LongInt;
                                 Original: String;
                                 Frame_Start,
                                 Frame_Finish,
                                 Cursor_Location,
                                 Selection_Start,
                                 Selection_Finish: Byte;
                                 Previous_Key,
                                 Normal_Cursor_Character,
                                 Overwrite_Cursor_Character: Char;
                                 Overwrite,
                                 Allow_Selection: Boolean;
                                 Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                 Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                   My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                                 Function  Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                                        Var Event_Code, Acting_Element, My_Result: LongInt;
                                                        Extra: Pointer ): Boolean; virtual;
                                 Function  Inside( Pointer_X, Pointer_Y: LongInt; Var Data: Pointer_Data_Type;
                                                   Var Action_Taken: Boolean; Var Event_Code, Acting_Element,
                                                   My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                                 Procedure Internal_Draw; virtual;
                                 Procedure Set_Cursor( New_Cursor_Color: Byte; Overwrite_Mode: Boolean;
                                                       Normal_Char, Overwrite_Char: Char );
                                 Procedure Set_Selection( Selection_On: Boolean );
                                 Procedure Set_Text( New_X, New_Y: Integer; Var New_Text: String; New_Text_Color: Byte );
                                Private
                                 Procedure Fix_Selections;
                               End;

     { This defines the editable real element }
      Real_Edit_Element_Type_Pointer = ^Real_Edit_Element_Type;
      Real_Edit_Element_Type = Object( Text_Edit_Element_Type )
                                 Number_Pointer: ^Extended;
                                 Real_Text: String;
                                 Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                 Procedure Internal_Draw; virtual;
                                 Procedure Set_Number( New_X, New_Y: Integer; Var New_Number: Extended;
                                                       New_Number_Color: Byte );
                               End;

     { This defines the editable integer element }
      Integer_Edit_Element_Type_Pointer = ^Integer_Edit_Element_Type;
      Integer_Edit_Element_Type = Object( Text_Edit_Element_Type )
                                    Number_Pointer: ^LongInt;
                                    Integer_Text: String;
                                    Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                    Procedure Internal_Draw; virtual;
                                    Procedure Set_Number( New_X, New_Y: Integer; Var New_Number: LongInt;
                                                          New_Number_Color: Byte );
                                  End;

     { This defines the changeable color element }
      Color_Change_Button_Type_Pointer = ^Color_Change_Button_Type;
      Color_Change_Button_Type = Object( Button_Element_Type )
                                   Red_Pointer,
                                   Blue_Pointer,
                                   Green_Pointer: ^Word;
                                   Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                                   Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                     My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                                   Procedure Set_Pointers( New_Red_Pointer, New_Blue_Pointer, New_Green_Pointer: Pointer );
                                 End;

    Var
     { Hold the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { These are used for default functions }
      Position_Default: Position_Type;
      Default_Slide_Bar_Value: Word;

     {$IfDef Trace}
     { Defines the Trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     { Set up the shared clipboard for the dialog system }
      My_Clipboard: Clipboard_Type;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Up button action.

    This procedure takes over the action
    for when the up button is pressed
    and returns the up event code.

***************************************)

    Procedure Up_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Const
        Title = 'Up_Button_Action';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Event_Code := Event_Up;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Down button action.

    This procedure takes over the action
    for when the down button is pressed
    and returns the down event code.

***************************************)

    Procedure Down_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Down_Button_Action starting' );
       {$EndIf}
        Event_Code := Event_Down;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Down_Button_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Page Up button action.

    This procedure overrides the page up
    botton and returns the appropriate
    value if the button is triggered.

***************************************)

    Procedure Page_Up_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Const
        Title = 'Page_Up_Button_Action';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Event_Code := Event_PageUp;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Page down button action.

    This procedure overrides the page
    down button and returns the
    appropriate action value if the
    button is pressed.

***************************************)

    Procedure Page_Down_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Page_Down_Button_Action starting' );
       {$EndIf}
        Event_Code := Event_PageDown;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Page_Down_Button_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Left button action.

    This procedure overrides the left
    button and returns the appropriate
    action value if the button is
    pressed.

***************************************)

    Procedure Left_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Left_Button_Action starting' );
       {$EndIf}
        Event_Code := Event_Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Left_Button_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Right button action.

    This procedure overrides the Right
    button and returns the appropriate
    action value if the button is
    pressed.

***************************************)

    Procedure Right_Button_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ); Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Right_Button_Action starting' );
       {$EndIf}
        Event_Code := Event_Right;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Right_Button_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal create element.

    This function attempts to create an
    element for the dialog sub-system.
    It returns nil if it fails.

***************************************)

    Function Internal_Create_Element( New_Width, New_Height: Word; Var My_Result: Integer_Type ): Element_Type_Pointer;
      Const
        Title = 'Internal_Create_Element';
      Var
        New_Element: Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Internal_Create_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check memory allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize variables }
        My_Result := 0;
       { Initialize element }
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create title bar element.

    This function attempts to create a title bar
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Title_Bar_Element( New_Width, New_Height: Word;
                                                Var My_Result: Integer_Type ): Title_Bar_Element_Type_Pointer;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Internal_Create_Title_Bar_Element';
      Var
        New_Element: Title_Bar_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return values }
        Internal_Create_Title_Bar_Element := Nil;
       { Check availabe memory }
        If BlockAvail < SizeOf( Title_Bar_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check for valid allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Title_Bar_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create button element.

    This function attempts to create a button
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Button_Element( New_Width, New_Height: Word;
                                             Var My_Result: Integer_Type ): Button_Element_Type_Pointer;
      Const
        Title = 'Internal_Create_Button_Element';
      Var
        New_Element: Button_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return values }
        Internal_Create_Button_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Button_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check for valid allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Button_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create dialog element.

    This function attempts to create a dialog box
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Dialog_Element( New_Width, New_Height: Word; Var My_Result: Integer_Type ): Dialog_Type_Pointer;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Internal_Create_Dialog_Element';
      Var
        New_Element: Dialog_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return values }
        Internal_Create_Dialog_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Dialog_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check for valid allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result = 0
          then
            New_Element^.Reject_Doubleclicks
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Dialog_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create text element.

    This function attempts to create a text
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Text_Element( New_Width, New_Height: Word;
                                           Var My_Result: Integer_Type ): Text_Element_Type_Pointer;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Internal_Create_Text_Element';
      Var
        New_Element: Text_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return values }
        Internal_Create_Text_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Text_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Text_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create slide bar element.

    This function attempts to create a slide bar
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Slide_Bar_Element( New_Width, New_Height: Word;
                                                Var My_Result: Integer_Type ): Slide_Bar_Element_Type_Pointer;
      Const
        Title = 'Internal_Create_Slide_Bar_Element';
      Var
        New_Element: Slide_Bar_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return value }
        Internal_Create_Slide_Bar_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Slide_Bar_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Slide_Bar_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create bar button element.

    This function attempts to create a bar button
    element for the dialog sub-system.  It returns
    nil if it fails.

*************************************************)

    Function Internal_Create_Bar_Button_Element( New_Width, New_Height: Word;
                                                 Var My_Result: Integer_Type ): Bar_Button_Element_Type_Pointer;
      Const
        Title = 'Internal_Create_Bar_Button_Element';
      Var
        New_Element: Bar_Button_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize return value }
        Internal_Create_Bar_Button_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Bar_Button_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Bar_Button_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create extended button element.

    This function attempts to create an extended
    button element for the dialog sub-system.  It
    returns nil if it fails.

*************************************************)

    Function Internal_Create_Extended_Button_Element( New_Width, New_Height: Word;
                                                      Var My_Result: Integer_Type ): Extended_Button_Element_Type_Pointer;
      Const
        Title = 'Internal_Create_Extended_Button_Element';
      Var
        New_Element: Extended_Button_Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set return value }
        Internal_Create_Extended_Button_Element := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Extended_Button_Element_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate the element }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check the allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Extended_Button_Element := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal create color box.

    This function attempts to create a
    color box for the dialog sub-system.
    It returns nil if it fails.

***************************************)

    Function Internal_Create_Color_Box( New_Width, New_Height: Word; Var My_Result: Integer_Type ): Color_Box_Type_Pointer;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Internal_Create_Color_Box';
      Var
        New_Element: Color_Box_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Internal_Create_Color_Box := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Color_Box_Type )
          then
            New_Element := Nil
          else
            Begin
             { Allocate the memory }
              Memory_Lock;
              New( New_Element );
              Memory_Unlock;
            End;
       { Check memory allocation }
        If New_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the new element }
        My_Result := 0;
        New_Element^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Color_Box := New_Element;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal create Menu box.

    This function attempts to create a
    Menu box for the dialog sub-system.
    It returns nil if it fails.

***************************************)

    Function Internal_Create_Menu_Box( New_Width, New_Height: Word; Vertical_Scroll_Bar, Horizontal_Scroll_Bar: Boolean;
                                       Var Menu: Box_Menu_Type; Var My_Result: Integer_Type ): Menu_Box_Type_Pointer;
      Const
        Title = 'Internal_Create_Menu_Box';
      Var
        Bar: Slide_Element_Type_Pointer;
        Button: Hidden_Element_Type_Pointer;
        Menu_Box: Menu_Box_Type_Pointer;
        Up_Button,
        Left_Button,
        Down_Button,
        Right_Button: Button_Element_Type_Pointer;
        Moveable_Button: Moveable_Button_Element_Type_Pointer;
        Location,
        Scroll_Width,
        Scroll_Height,
        Button_Start_Y,
        Button_Position: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the result first }
        Internal_Create_Menu_Box := Nil;
       { Check available memory }
        If BlockAvail < SizeOf( Menu_Box_Type )
          then
            Menu_Box := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( Menu_Box );
              Memory_Unlock;
            End;
       { Verify allocation }
        If Menu_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              My_Result := Out_Of_Memory;
              Exit;
            End;
       { Initialize the new element }
        My_Result := 0;
        Menu_Box^.Start( New_Width, New_Height, Menu, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the return value }
        Internal_Create_Menu_Box := Menu_Box;
       {Initialize variables}
        Location := 0;
        Button_Start_Y := 0;
        Button := Nil;
        Up_Button := Nil;
        Down_Button := Nil;
        Left_Button := Nil;
        Right_Button := Nil;
        Button_Position := New_Width;
       { Start making sub-elements }
        If Vertical_Scroll_Bar
          then
            Begin
              Button_Position := New_Width - Button_Width;
             { Make the top up button }
              Up_Button := Internal_Create_Button_Element( Button_Width, Button_Height, My_Result );
              If ( My_Result <> 0 ) or ( Up_Button = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up top up button }
              My_Result := Up_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Up_Button^.Set_Text( 2, 2, #24, Images8.Green );
              My_Result := Up_Button^.Set_Position( Button_Position, 2 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             {$IfDef FreePascal}
              Up_Button^.Set_Action( @Up_Button_Action );
             {$Else}
              Up_Button^.Set_Action( Up_Button_Action );
             {$EndIf}
              Up_Button^.Alter_Stickiness( False );
              My_Result := Menu_Box^.Add_Sub_Element( Up_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Make the bottom down button }
              Down_Button := Internal_Create_Button_Element( Button_Width, Button_Height, My_Result );
              If ( My_Result <> 0 ) or ( Down_Button = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up bottom down button }
              My_Result := Down_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Down_Button^.Set_Text( 2, 2, #25, Images8.Green );
              My_Result := Down_Button^.Set_Position( Button_Position, New_Height - Button_Height );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             {$IfDef FreePascal}
              Down_Button^.Set_Action( @Down_Button_Action );
             {$Else}
              Down_Button^.Set_Action( Down_Button_Action );
             {$EndIf}
              Down_Button^.Alter_Stickiness( False );
              My_Result := Menu_Box^.Add_Sub_Element( Down_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Make the bar between the up and down buttons }
              Scroll_Height := New_Height - ( Button_Height * 2 );
              If Scroll_Height > 0
                then
                  Begin
                   { Allocate Memory }
                    Bar := Nil;
                    Memory_Lock;
                    New( Bar );
                    Memory_Unlock;
                   { Start the bar element }
                    If Bar <> Nil
                      then
                        Bar^.Start( Button_Width, Scroll_Height, My_Result );
                    If ( My_Result <> 0 ) or ( Bar = Nil )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Internal_Create_Element error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Element error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   { Set up the bar }
                    My_Result := Bar^.Set_Colors( Images8.White, Images8.White, Nil );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    My_Result := Bar^.Set_Position( Button_Position, Succ( Button_Height ) );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   { Make the scroll button }
                    Memory_Lock;
                    New( Moveable_Button );
                    Memory_Unlock;
                    If Moveable_Button <> Nil
                      then
                        Moveable_Button^.Start( Button_Width, Button_Height,
                                                Abs( Scroll_Height - Button_Height ), 0, My_Result );
                    If ( My_Result = 0 ) and ( Moveable_Button <> Nil )
                      then
                        Begin
                         { Set up the movable button }
                          My_Result := Moveable_Button^.Set_Position( 1, 1 );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Moveable_Button^.Set_Colors( Images8.Light_Grey, Images8.Yellow, Nil );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          Moveable_Button^.Set_Up( Menu_Box^.VPosition, Bar^ );
                          My_Result := Bar^.Add_Sub_Element( Moveable_Button );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End;
                   { Add the scroll bar to the menu box }
                    My_Result := Menu_Box^.Add_Sub_Element( Bar );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                  End;
            End;
        If Horizontal_Scroll_Bar
          then
            Begin
             { Make the Left scroll button }
              Left_Button := Internal_Create_Button_Element( Button_Width, Button_Height, My_Result );
              If ( My_Result <> 0 ) or ( Left_Button = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up the left scroll button }
              My_Result := Left_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Left_Button^.Set_Text( 2, 2, #27, Images8.Green );
              My_Result := Left_Button^.Set_Position( 2, New_Height - Button_Height );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             {$IfDef FreePascal}
              Left_Button^.Set_Action( @Left_Button_Action );
             {$Else}
              Left_Button^.Set_Action( Left_Button_Action );
             {$EndIf}
              Left_Button^.Alter_Stickiness( False );
              My_Result := Menu_Box^.Add_Sub_Element( Left_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Make the Right Scroll button }
              Right_Button := Internal_Create_Button_Element( Button_Width, Button_Height, My_Result );
              If ( My_Result <> 0 ) or ( Right_Button = Nil )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up the right scroll button }
              My_Result := Right_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Right_Button^.Set_Text( 2, 2, #26, Images8.Green );
              My_Result := Right_Button^.Set_Position( New_Width - ( Button_Width * 2 ), New_Height - Button_Height );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             {$IfDef FreePascal}
              Right_Button^.Set_Action( @Right_Button_Action );
             {$Else}
              Right_Button^.Set_Action( Right_Button_Action );
             {$EndIf}
              Right_Button^.Alter_Stickiness( False );
              My_Result := Menu_Box^.Add_Sub_Element( Right_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Make the bar between the left and right buttons }
              Scroll_Width := New_Width - ( Button_Width * 3 );
              If Scroll_Width > 0
                then
                  Begin
                   { Allocate memory }
                    Bar := Nil;
                    Memory_Lock;
                    New( Bar );
                    Memory_Unlock;
                   { Initialize the bar }
                    If Bar <> Nil
                      then
                        Bar^.Start( Scroll_Width, Button_Height, My_Result );
                    If ( My_Result <> 0 ) or ( Bar = Nil )
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Internal_Create_Element error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Element error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    My_Result := Bar^.Set_Colors( Images8.White, Images8.White, Nil );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    My_Result := Bar^.Set_Position( Succ( Button_Width ),  New_Height - Button_Height );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   { Allocate memory }
                    Moveable_Button := Nil;
                    Memory_Lock;
                    New( Moveable_Button );
                    Memory_Unlock;
                   { Initialize element }
                    If Moveable_Button <> Nil
                      then
                        Moveable_Button^.Start( Button_Width, Button_Height, 0,
                                                Abs( Scroll_Width - Button_Width ), My_Result );
                    If ( My_Result = 0 ) and ( Moveable_Button <> Nil )
                      then
                        Begin
                         { Set up the moveable button }
                          My_Result := Moveable_Button^.Set_Position( 1, 1 );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Moveable_Button^.Set_Colors( Images8.Light_Grey, Images8.Yellow, Nil );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          Moveable_Button^.Set_Up( Menu_Box^.HPosition, Bar^ );
                          My_Result := Bar^.Add_Sub_Element( Moveable_Button );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End;
                    Dec( New_Height, Button_Height );
                   { Add the scroll bar to the menu box }
                    My_Result := Menu_Box^.Add_Sub_Element( Bar );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                  End;
            End;
       { Here we make internal but invisible buttons }
        Button_Start_Y := 1;
        Location := 1;
        Repeat
         { Check available memory }
          If BlockAvail < SizeOf( Hidden_Element_Type )
            then
              Button := Nil
            else
              Begin
               { Allocate the memory }
                Memory_Lock;
                New( Button );
                Memory_Unlock;
              End;
         { Check allocation }
          If Button = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Button allocation error at', Location );
               {$EndIf}
                My_Result := Out_Of_Memory;
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgSys8.' + Title + ': Button allocation error', My_Result );
               {$EndIf}
                Exit;
              End;
         { Initialize the button }
          Button^.Start( Button_Position, Text_Height, Location, My_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, Button.Start error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgSys8.' + Title + ': Button.Start error', My_Result );
               {$EndIf}
                Exit;
              End;
         { Set the position }
          My_Result := Button^.Set_Position( 1, Button_Start_Y );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
               {$EndIf}
                Exit;
              End;
         { Put the button in the menu }
          My_Result := Menu_Box^.Add_Sub_Element( Button );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
               {$EndIf}
                Exit;
              End;
         { Set up for next button }
          Inc( Location );
          Inc( Button_Start_Y, Text_Height );
        Until Button_Start_Y > New_Height;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Internal create color change button.

    This function attempts to create a color
    change button for the dialog sub-system.  It
    returns nil if it fails.

*************************************************)

    Function Internal_Create_Color_Change_Button( New_Width, New_Height: Word;
                                                  Var My_Result: Integer_Type ): Color_Change_Button_Type_Pointer;
      Const
        Title = 'Internal_Create_Color_Change_Button';
      Var
        New_Button: Color_Change_Button_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set initial return value }
        Internal_Create_Color_Change_Button := Nil;
       { Check memory }
        If BlockAvail < SizeOf( Color_Change_Button_Type )
          then
            New_Button := Nil
          else
            Begin
             { Allocate memory }
              Memory_Lock;
              New( New_Button );
              Memory_Unlock;
            End;
       { Check allocation }
        If New_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              My_Result := Out_Of_Memory;
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Memory allocation error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize structure }
        My_Result := 0;
        New_Button^.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Internal_Create_Color_Change_Button := New_Button;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Text element type - Start.

    This method sets up the text element
    structure and initializes it.

************************************************)

    Constructor Text_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Text_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the object }
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Element_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Element_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize additional variables }
        Text_Data := '';
        Text_X := 0;
        Text_Y := 0;
        Text_Color := Images8.Black;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Text element type - Set text.

    This procedure sets up the text in the text
    element and it's draw location.

************************************************)

    Procedure Text_Element_Type.Set_Text( New_X, New_Y: Integer; New_Text: String; New_Text_Color: Byte );
      Const
        Title = 'Text_Element_Type.Set_Text';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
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
              Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the data }
        Text_X := New_X;
        Text_Y := New_Y;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Location updated okay' );
       {$EndIf}
        If New_Text <> ''
          then
            Text_Data := New_Text;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ': Text set okay' );
       {$EndIf}
        Text_Color := New_Text_Color;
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
              Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Function:  Text element type - Internal get string.

    This function returns the current text from
    the text element type.

************************************************)

    Function Text_Element_Type.Internal_Get_String: String;
      Const
        Title = 'Text_Element_Type.Internal_Get_String';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Internal_Get_String := Text_Data;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Text element type - Internal draw.

    This procedure draws the text element type
    and it's string.

************************************************)

    Procedure Text_Element_Type.Internal_Draw;
      Const
        Title = 'Text_Element_Type.Internal_Draw';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Element_Type.Internal_Draw;
        If Text_Data <> ''
          then
            If not Image_Put_String( Image, Text_X, Text_Y, Text_Data, Text_Color )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Image_Put_String failed' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'DlgSys8.' + Title + ' : Image_Put_String error', 1 );
                 {$EndIf}
                End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Title bar element type - Start.

    This method sets up the title bar and
    intializes it's internal values.

************************************************)

    Constructor Title_Bar_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Title_Bar_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the object }
        Text_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Text_Element_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Text_Element_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize additional variables }
        Last_Data.X := 0;
        Last_Data.Y := 0;
        Last_Data.Button1 := False;
        Last_Data.Button2 := False;
        Last_Data.Button3 := False;
        Last_Data.HWheel := 0;
        Last_Data.VWheel := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Function:  Title bar element type - Action.

    This action function allows the user to
    drag the window across the screen as he/she
    moves the cursor.

************************************************)

    Function Title_Bar_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                            My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Title_Bar_Element_Type.Action';
      Var
        Hold: Element_Type_Pointer;
        Change_X,
        Change_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
       { Initialize variables }
        Change_X := 0;
        Change_Y := 0;
       { Set hold to point to main dialog box }
        Hold := Parent;
        If Hold <> Nil
          then
            While Hold^.Parent <> Nil do
              Hold := Hold^.Parent
          else
            Hold := Addr( Self );
       { Poll until the button is released }
        While Data.Button1 or Data.Button2 or Data.Button3 do
          Begin
            Last_Data := Data;
            Read_Pointer( Data );
           { Must do these in two lines to avoid conversion error with compiler }
            Change_X := Data.X;                  { Convert word to LongInt }
            Change_X := Change_X - Last_Data.X;  { Subtract word from LongInt }
            Change_Y := Data.Y;                  { Convert word to LongInt }
            Change_Y := Change_Y - Last_Data.Y;  { Subtract word from LongInt }
            If ( Change_X <> 0 ) or ( Change_Y <> 0 )
              then
                With Hold^ do
                  Begin
                    Internal_Hide;
                    Internal_Change_Position( Change_X, Change_Y );
                    Internal_Display;
                  End;
            Event_Code := Event_Dialog_Moved;
          End;
        Last_Data := Data;
        Action := False;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Button element type - Start.

    This method sets up the button element type.

************************************************)

    Constructor Button_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Button_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base element }
        Text_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Text_Element_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Text_Element_Type.Start error', My_Result );
             {$EndIf}
            End;
       { Initialize additional variables }
       {$IfDef FreePascal}
        Button_Action := @My_Default_Action;
       {$Else}
        Button_Action := My_Default_Action;
       {$EndIf}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Button element type - Internal draw.

    This procedure draws the button element and
    it's appropriate status clue lines.

************************************************)

    Procedure Button_Element_Type.Internal_Draw;
      Const
        Title = 'Button_Element_Type.Internal_Draw';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, object number', Element_Number );
       {$EndIf}
       { Draw the button }
        Text_Element_Type.Internal_Draw;
        If Pressed in Flags
          then
            Internal_Draw_Border( Images8.Grey, Images8.White )  { Draw a down border }
          else
            Internal_Draw_Border( Images8.White, Images8.Grey );  { Draw a normal border }
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Button elemen type - Action.

    This function takes over the the
    button capturing and triggers the
    button action routine.

***************************************)

    Function Button_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                         My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Button_Element_Type.Action';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Action := Text_Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
        If Event_Code = Event_Button_Pressed
          then
            Button_Action( Event_Code, Acting_Element, My_Result, Extra );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Button element type - Set action.

    This procedure sets the action routine for
    the button type element.

************************************************)

    Procedure Button_Element_Type.Set_Action( My_Action: Button_Procedure_Type );
      Const
        Title = 'Button_Element_Type.Set_Action';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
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
              Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the result }
        Button_Action := My_Action;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Slide bar element type - Start.

    This function initializes the slide element
    type and set's up the default value location.

************************************************)

    Constructor Slide_Bar_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Slide_Bar_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base element }
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Element_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Element_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Slide_Data := Addr( Default_Slide_Bar_Value );
        Which_Way := Vertical;
        Stop_On_Full := False;
        Old_Slide_Data := 0;
        Slide_Index_Amount := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Slide bar element type - Set up.

    This procedure overrides the default slide
    value location and provides a new one.
    Warning: This value must be valid during
    the life of this element.

************************************************)

    Procedure Slide_Bar_Element_Type.Set_Up( Var New_Data: Word; Index_Amount: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Slide_Bar_Element_Type.Set_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Slide_Data := Addr( New_Data );
        Slide_Index_Amount := Index_Amount;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Slide bar element type - Internal draw.

    This method draws the slide bar element which
    depends on the slide bar variable.

************************************************)

    Procedure Slide_Bar_Element_Type.Internal_Draw;
      Const
        Title = 'Slide_Bar_Element_Type.Internal_Draw';
      Var
        My_Amount,
        Convert_Amount: LongInt;
        Filler: Filler_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, object number', Element_Number );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Draw the base }
        Element_Type.Internal_Draw;
       { Set up the filler }
        If not Fill_Start( Filler )
          then
            Begin
              My_Result := Filler.Get_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Fill_Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Draw the bar }
        Case Which_Way of
          Vertical:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Vertical' );
             {$EndIf}
              My_Amount := $FFFF - Slide_Data^;
              If Fill_Set_Color( Filler, Color2 )
                then
                  Begin
                    Convert_Amount := ( My_Amount * Height ) div $FFFF;
                    Image_Draw_Filled_Rectangle( Image, 1, 1, Width, Convert_Amount, Filler );
                  End
                else
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Fill_Set_Color error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Fill_Set_Color error', My_Result );
                   {$EndIf}
                  End;
            End;
          Horizontal:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Horizontal' );
             {$EndIf}
              My_Amount := Slide_Data^;
              If Fill_Set_Color( Filler, Color2 )
                then
                  Begin
                    Convert_Amount := ( My_Amount * Width ) div $FFFF;
                    Image_Draw_Filled_Rectangle( Image, 1, 1, Convert_Amount, Height, Filler );
                  End
                else
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Fill_Set_Color(2) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Fill_Set_Color(2) error', My_Result );
                   {$EndIf}
                  End;
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing other' );
             {$EndIf}
            End;
        End; {case}
       { Dispose of the filler }
        If not Fill_Finish( Filler )
          then
            Begin
              My_Result := Filler.Get_Error_Code;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Fill_Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Fill_Finish error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Slide bar element type - Task.

    This method overrides the default method and
    changes Event_Code to Event_Finished if the
    value reaches the top limit and the
    Stop_On_Full flag is set.  It looks for
    changes to the value and signals for a redraw
    only when the value changes.

************************************************)

    Procedure Slide_Bar_Element_Type.Task( Var Event_Code, Acting_Element: LongInt );
      Const
        Title = 'Slide_Bar_Element_Type.Task';
      Var
        Hold: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Slide_Data <> Nil
          then
            Begin
              Hold := Slide_Data^;
              If Old_Slide_Data <> Hold
                then
                  Begin
                    Event_Code := Event_Redraw;
                    Acting_Element := Element_Number;
                    Internal_Force_Rebuild_Path;
                  End;
              If Stop_On_Full and ( Hold = $FFFF )
                then
                  Begin
                    Event_Code := Event_Finished;
                    Acting_Element := Element_Number;
                  End;
              Old_Slide_Data := Hold;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Slide bar element type - Action.

    This override method does the action for
    the element when the button is pressed.

************************************************)

    Function Slide_Bar_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                            My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Slide_Bar_Element_Type.Action';
      Var
        New_Value: LongInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Processing base actions }
        Okay := Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
       { Processing new extentions }
        If Slide_Data <> Nil
          then
            New_Value := Slide_Data^
          else
            New_Value := 0;
       { Determine orientation }
        Case Which_Way of
          Vertical:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Vertical' );
             {$EndIf}
              Case Event_Code of
                Event_Scroll_Up:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Processing scroll up' );
                   {$EndIf}
                    If ( New_Value + Slide_Index_Amount ) < $FFFF
                      then
                        Inc( Slide_Data^, Slide_Index_Amount )
                      else
                        Slide_Data^ := $FFFF;
                    If Parent <> Nil
                      then
                        Parent^.Internal_Force_Rebuild_Path;
                  End;
                Event_Scroll_Down:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Processing scroll down' );
                   {$EndIf}
                    If ( New_Value - Slide_Index_Amount ) > 0
                      then
                        Dec( Slide_Data^, Slide_Index_Amount )
                      else
                        Slide_Data^ := 0;
                    If Parent <> Nil
                      then
                        Parent^.Internal_Force_Rebuild_Path;
                  End;
              End; {case}
            End;
          Horizontal:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Horizontal' );
             {$EndIf}
              Case Event_Code of
                Event_Scroll_Left:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Processing scroll left' );
                   {$EndIf}
Sound( 1000, 100 );
                    If ( New_Value - Slide_Index_Amount ) > 0
                      then
                        Dec( Slide_Data^, Slide_Index_Amount )
                      else
                        Slide_Data^ := 0;
                    If Parent <> Nil
                      then
                        Parent^.Internal_Force_Rebuild_Path;
                  End;
                Event_Scroll_Right:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Processing scroll right' );
                   {$EndIf}
Sound( 2000, 100 );
                    If ( New_Value + Slide_Index_Amount ) < $FFFF
                      then
                        Inc( Slide_Data^, Slide_Index_Amount )
                      else
                        Slide_Data^ := $FFFF;
                    If Parent <> Nil
                      then
                        Parent^.Internal_Force_Rebuild_Path;
                  End;
              End; {case}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing other' );
             {$EndIf}
            End;
        End; {case}
       { Set the return value }
        Action := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Bar button element type - Internal draw.

    This method draws the default bar button element.

***********************************************************)

    Procedure Bar_Button_Element_Type.Internal_Draw;
      Const
        Title = 'Bar_Button_Element_Type.Internal_Draw';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, object number', Element_Number );
       {$EndIf}
        Text_Element_Type.Internal_Draw;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Constructor:  Extended button element type - Start.

    This method starts the extended button element and sets
    the internal values to their default settings.

***********************************************************)

    Constructor Extended_Button_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Extended_Button_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the element }
        My_Result := 0;
        Button_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Extended_Data := Addr( Default_Slide_Bar_Value );
        Extended_Index_Amount := 1;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Extended button element type - Set up.

    This procedure sets the element values to
    the given ones.

************************************************)

    Procedure Extended_Button_Element_Type.Set_Up( Var New_Data: Word; New_Index: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Extended_Button_Element_Type.Set_Up';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, object number', Element_Number );
       {$EndIf}
        Extended_Data := Addr( New_Data );
        Extended_Index_Amount := New_Index;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Function:  Extended button element type - Action.

    This method over-rides the default action for
    the element and handles additional event
    codes.

************************************************)

    Function Extended_Button_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                  My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Extended_Button_Element_Type.Action';
      Var
        New_Value: LongInt;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, object number', Element_Number );
       {$EndIf}
       { Process base action }
        Okay := Button_Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
        If Extended_Data <> Nil
          then
            New_Value := Extended_Data^
          else
            New_Value := 0;
       { Process new extentions }
        Case Event_Code of
          Event_Up,
          Event_Left:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Event_Up' );
             {$EndIf}
              If ( New_Value + Extended_Index_Amount ) < $FFFF
                then
                  Inc( Extended_Data^, Extended_Index_Amount )
                else
                  Extended_Data^ := $FFFF;
              If Parent <> Nil
                then
                  Parent^.Internal_Force_Rebuild_Path;
            End;
          Event_Down,
          Event_Right:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Processing Event_Down' );
             {$EndIf}
              If ( New_Value - Extended_Index_Amount ) > 0
                then
                  Dec( Extended_Data^, Extended_Index_Amount )
                else
                  Extended_Data^ := 0;
              If Parent <> Nil
                then
                  Parent^.Internal_Force_Rebuild_Path;
            End;
        End; {case}
       { Set the return value }
        Action := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Color box type - Start.

    This method sets up the color box
    type element.

***************************************)

    Constructor Color_Box_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Color_Box_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base element }
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Red_Data_Pointer := Addr( Default_Slide_Bar_Value );
        Blue_Data_Pointer := Addr( Default_Slide_Bar_Value );
        Green_Data_Pointer := Addr( Default_Slide_Bar_Value );
        Flags := Flags + [ Always_Redraw ];
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + 'finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Procedure:  Color box type - Setup.

    This method sets up the color box
    type values.

***************************************)

    Procedure Color_Box_Type.SetUp( Var New_Red, New_Blue, New_Green: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Color_Box_Type.SetUp';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Red_Data_Pointer := Addr( New_Red );
        Blue_Data_Pointer := Addr( New_Blue );
        Green_Data_Pointer := Addr( New_Green );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Color box type - Internal draw.

    This method draws the color box type and
    the color box to the current value.

************************************************)

    Procedure Color_Box_Type.Internal_Draw;
      Const
        Title = 'Color_Box_Type.Internal_Draw';
      Var
        My_Color: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Color := Map_Color( Hi( Red_Data_Pointer^ ), Hi( Blue_Data_Pointer^ ), Hi( Green_Data_Pointer^ ) );
        Color1 := My_Color;
        Color2 := My_Color;
        Element_Type.Internal_Draw;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Menu box type - Start.

    This method sets up the Menu box
    and initializes everything to it's
    default settings.

***************************************)

    Constructor Menu_Box_Type.Start( New_Width, New_Height: Word; Var New_Menu: Box_Menu_Type; Var My_Result: Integer_Type );
      Const
        Title = 'Menu_Box_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the root element }
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ' Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize extended elements }
        Menu := @New_Menu;
        Text_Color := Images8.Green;
        Highlight_Color := Images8.Blue;
        Highlight_Text_Color := Images8.Light_Gray;
        Frame_Top := Menu^.List.Top;
        Final_Height := 0;
        Frame_Bottom := Frame_Top;
        Start_Row := 1;
        VPosition.Vertical := 0;
        VPosition.Horizontal := 0;
        VPosition.Supervisor := Nil;
        HPosition := VPosition;
        My_Result := Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ' Make_Selectable error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(************************************************

  Procedure:  Menu box type - Internal draw.

    This override method draws the menu box type
    and the entire menu for it inside it.

************************************************)

    Procedure Menu_Box_Type.Internal_Draw;
      Const
        Title = 'Menu_Box_Type.Internal_Draw';
      Var
        My_Menu_Pointer: Pointer;
        My_Result: Integer_Type;
        My_X,
        My_Y,
        Work_Height: Integer;
        Filler: Filler_Type;
        My_Text: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
        My_X := 2;
        My_Y := 2;
        My_Text := '';
       { Start with drawing base box }
        Element_Type.Internal_Draw;
       { Draw the menu text }
        Frame_Height := 0;
        My_Menu_Pointer := Frame_Top;
        Work_Height := Height;
       { See if there's a horizontal scroll bar and adjust if necessary }
        If HPosition.Supervisor <> Nil
          then
            Dec( Work_Height, Text_Height );
       { Draw the menu text one line at a time }
        While ( My_Menu_Pointer <> Nil ) and ( My_Y < Work_Height ) do
          Begin
            If My_Menu_Pointer <> Menu^.List.Last
              then
                Begin
                 { Draw the text }
                  My_Text := Get_Data( My_Menu_Pointer );
                  Truncate_String( My_Text, Start_Row );
                  If My_Text <> ''
                    then
                      If not Image_Put_String( Image, My_X, My_Y, My_Text, Text_Color )
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Image_Put_String error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 1 );
                           {$EndIf}
                          End;
                End
              else
                Begin
                 { Fill the remainder of the box }
                  If not Fill_Start( Filler )
                    then
                      Begin
                        My_Result := Filler.Get_Error_Code;
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgSys8.' + Title + ': Fill_Start error', My_Result );
                       {$EndIf}
                        Exit;
                      End;
                  If Fill_Set_Color( Filler, Highlight_Color )
                    then
                      Image_Draw_Filled_Rectangle( Image, My_X, My_Y, Width, My_Y + Pred( Text_Height ), Filler )
                    else
                      Begin
                        My_Result := Filler.Get_Error_Code;
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ': Fill_Set_Color error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgSys8.' + Title + ': Fill_Set_Color error', My_Result );
                       {$EndIf}
                      End;
                  If not Fill_Finish( Filler )
                    then
                      Begin
                        My_Result := Filler.Get_Error_Code;
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Fill_Finish error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgSys8.' + Title + ': Fill_Finish error', My_Result );
                       {$EndIf}
                        Exit;
                      End;
                 { Draw the text }
                  My_Text := Get_Data( My_Menu_Pointer );
                  Truncate_String( My_Text, Start_Row );
                  If My_Text <> ''
                    then
                      If not Image_Put_String( Image, My_X, My_Y, My_Text, HighLight_Text_Color )
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Image_Put_String error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 2 );
                           {$EndIf}
                          End;
                End;
           { Set up for next element }
            Inc( Frame_Height );
            Inc( My_Y, Text_Height );
            Frame_Bottom := My_Menu_Pointer;
            My_Menu_Pointer := Get_Next( My_Menu_Pointer );
          End;
        If Final_Height = 0
          then
            Final_Height := Frame_Height;
       { Draw box outline }
        Internal_Draw_Border( Images8.Grey, Images8.White );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Menu box type - Calculate scroll vertical.

    This function calculates the vertical scroll amount.

***********************************************************)

    Function Menu_Box_Type.Calculate_Scroll_Vertical: Word;
      Const
        Title = 'Menu_Box_Type.Calculate_Scroll_Vertical';
      Var
        My_Pointer: Pointer;
        Scroll_Amount: LongInt;
        Total,
        Counter: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Calculate how many elements to the top of the menu }
        Counter := 0;
        My_Pointer := Frame_Top;
        While My_Pointer <> Nil do
          Begin
            Inc( Counter );
            My_Pointer := Get_Previous( My_Pointer );
          End;
       { Convert the determined value to a word between 1 and $FFFF }
        Total := Menu^.Total;
        If Total < 1
          then
            Total := 1;
        Scroll_Amount := Word( ( Counter * $FFFF ) div Total );
        If Scroll_Amount < 1
          then
            Calculate_Scroll_Vertical := 1
          else
            If Scroll_Amount > $FFFF
              then
                Calculate_Scroll_Vertical := $FFFF
              else
                Calculate_Scroll_Vertical := Scroll_Amount;
       { Signal that the scroll button should be redrawn }
        If VPosition.Supervisor <> Nil
          then
            VPosition.Supervisor^.Internal_Force_Rebuild_Path;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Menu box type - Calculate scroll horizontal.

    This function calculates the horizontal scroll amount.

***********************************************************)

    Function Menu_Box_Type.Calculate_Scroll_Horizontal: Word;
      Const
        Title = 'Menu_Box_Type.Calculate_Scroll_Horizontal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Calculate_Scroll_Horizontal := Word( ( Start_Row * $FFFF ) div Row_Limit );
        If HPosition.Supervisor <> Nil
          then
            HPosition.Supervisor^.Internal_Force_Rebuild_Path;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Up Arrow.

    This function processes an up arrow press.

*************************************************)

    Function Menu_Box_Type.Button_Up_Arrow: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Up_Arrow';
      Var
        My_Pointer: Pointer;
        Move_Frame: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { See if we must move the frame }
        Move_Frame := Frame_Top = Menu^.List.Last;
       { Move the selector if possible }
        My_Pointer := Get_Previous( Menu^.List.Last );
        If My_Pointer <> Nil
          then
            Menu^.List.Last := My_Pointer;
       { Move the frame if needed }
        If Move_Frame
          then
            Begin
             { Move the frame top }
              My_Pointer := Get_Previous( Frame_Top );
              If My_Pointer <> Nil
                then
                  Frame_Top := My_Pointer;
             { Adjust scroll button position }
              VPosition.Vertical := Calculate_Scroll_Vertical;
            End;
        Button_Up_Arrow := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Down Arrow.

    This function processes a down arrow press.

*************************************************)

    Function Menu_Box_Type.Button_Down_Arrow: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Down_Arrow';
      Var
        My_Pointer: Pointer;
        Move_Frame: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { See if we must move the frame }
        Move_Frame := Frame_Bottom = Menu^.List.Last;
       { Move the selector if possible }
        My_Pointer := Get_Next( Menu^.List.Last );
        If My_Pointer <> Nil
          then
            Menu^.List.Last := My_Pointer;
       { Move the frame if needed }
        If Move_Frame
          then
            Begin
             { Move the frame top }
              My_Pointer := Get_Next( Frame_Top );
              If My_Pointer <> Nil
                then
                  Frame_Top := My_Pointer;
             { Adjust scoll button position }
              VPosition.Vertical := Calculate_Scroll_Vertical;
            End;
        Button_Down_Arrow := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Left Arrow

    This function processes a left arrow press.

*************************************************)

    Function Menu_Box_Type.Button_Left_Arrow: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Left_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Decrement the start row if possible }
        If Start_Row > 1
          then
            Begin
              Dec( Start_Row );
             { Adjust scroll button position }
              HPosition.Horizontal := Calculate_Scroll_Horizontal;
            End;
       { Signal that the action was handled }
        Button_Left_Arrow := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Right Arrow

    This function processes a right arrow press.

*************************************************)

    Function Menu_Box_Type.Button_Right_Arrow: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Right_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Increment the start row if possible }
        If Start_Row < Row_Limit
          then
            Begin
              Inc( Start_Row );
             { Adjust scroll button position}
              HPosition.Horizontal := Calculate_Scroll_Horizontal;
            End;
       { Signal that the action was handled }
        Button_Right_Arrow := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Page Up.

    This function processes a page up press.

*************************************************)

    Function Menu_Box_Type.Button_Page_Up: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Page_Up';
      Var
        My_Pointer: Pointer;
        Counter: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { See if we must move the frame }
        If Frame_Top = Menu^.List.Last
          then
            Begin
             { Move the frame as needed }
              Counter := Final_Height;
              Repeat
                My_Pointer := Get_Previous( Frame_Top );
                If My_Pointer <> Nil
                  then
                    Frame_Top := My_Pointer;
                Dec( Counter );
              Until Counter <= 0;
             { Adjust vertical scroll button position }
              VPosition.Vertical := Calculate_Scroll_Vertical;
            End;
        Menu^.List.Last := Frame_Top;
        Button_Page_Up := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Page Down.

    This function processes a page down press.

*************************************************)

    Function Menu_Box_Type.Button_Page_Down: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Page_Down';
      Var
        My_Pointer: Pointer;
        Counter: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
         { See if we must move the frame }
        If Frame_Bottom = Menu^.List.Last
          then
            Begin
             { Move the frame as needed }
              Counter := Final_Height;
              Repeat
                My_Pointer := Get_Next( Frame_Top );
                If My_Pointer <> Nil
                  then
                    Frame_Top := My_Pointer;
                My_Pointer := Get_Next( Frame_Bottom );
                If My_Pointer <> Nil
                  then
                    Frame_Bottom := My_Pointer
                  else
                    Counter := 0;
                Dec( Counter );
              Until Counter <= 0;
             { Adjust vertical scroll button position }
              VPosition.Vertical := Calculate_Scroll_Vertical;
            End;
        Menu^.List.Last := Frame_Bottom;
        Button_Page_Down := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Page Left.

    This function processes a button page left.

*************************************************)

    Function Menu_Box_Type.Button_Page_Left: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Page_Left';
      Var
        Page_Amount: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Start_Row > 1
          then
            Begin
              Page_Amount := Get_Width div Button_Width;
              If ( Start_Row - Page_Amount ) > 1
                then
                  Start_Row := Start_Row - Page_Amount
                else
                  Start_Row := 1;
             { Adjust scroll button position }
              HPosition.Horizontal := Word( ( Start_Row * $FFFF ) div Row_Limit );
            End;
        Button_Page_Left := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Page Right.

    This function processes a button page right.

*************************************************)

    Function Menu_Box_Type.Button_Page_Right: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Page_Right';
      Var
        Page_Amount: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Start_Row < Row_Limit
          then
            Begin
              Page_Amount := Get_Width div Button_Width;
              If ( Start_Row + Page_Amount ) < Row_Limit
                then
                  Start_Row := Start_Row + Page_Amount
                else
                  Start_Row := Row_Limit;
             { Adjust scroll button position }
              HPosition.Horizontal := Word( ( Start_Row * $FFFF ) div Row_Limit );
            End;
        Button_Page_Right := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Menu box type - Button Reposition.

    This function processes a scroll bar
    reposition.

*************************************************)

    Function Menu_Box_Type.Button_Reposition: LongInt;
      Const
        Title = 'Menu_Box_Type.Button_Reposition';
      Var
        My_Pointer: Pointer;
        Counter,
        Menu_Count,
        Amount_Down: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { See if vertical scroll bar triggered the action }
        If VPosition.Vertical <> 0
          then
            Begin
             { Move Frame top to the top of the list }
              Repeat
                My_Pointer := Get_Previous( Frame_Top );
                If My_Pointer <> Nil
                  then
                    Frame_Top := My_Pointer;
              Until My_Pointer = Nil;
             { Calculate how far down to go }
              Menu_Count := Menu^.Total;
              Amount_Down := ( VPosition.Vertical * Menu_Count ) div $FFFF;
              If ( Amount_Down > 0 ) and ( Amount_Down <= Menu_Count )
                then { Move down the menu the required amount }
                  For Counter := 1 to Amount_Down do
                    Begin
                     { Move the frame top }
                      My_Pointer := Get_Next( Frame_Top );
                      If My_Pointer <> Nil
                        then
                          Frame_Top := My_Pointer;
                    End;
              Menu^.List.Last := Frame_Top;
             { Signal that the action was handled }
              VPosition.Vertical := 0;
            End;
       { See if horizontal scroll bar triggered the action }
        If HPosition.Horizontal <> 0
          then
            Begin
             { Calculate where to move the frame }
              Counter := ( HPosition.Horizontal * Row_Limit ) div $FFFF;
             { Adjust frame to limits if necessary }
              If Counter < 1
                then
                  Start_Row := 1
                else
                  If Counter > Row_Limit
                    then
                      Start_Row := Row_Limit
                    else
                      Start_Row := Counter;
             { Signal that the action was handled }
              HPosition.Horizontal := 0;
            End;
        Button_Reposition := Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Menu box type - Check event.

    This override method handles the
    keystrokes for the menu box element
    and takes appropriate action for
    them.

***************************************)

    Function Menu_Box_Type.Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                        Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ): Boolean;

     (* This sub-function processes use of the right arrow *)
      Procedure Right_Arrow;
        Const
          Title = 'Menu_Box_Type.Check_Event.Right_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Right_Arrow;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes use of the left arrow *)
      Procedure Left_Arrow;
        Const
          Title = 'Menu_Box_Type.Check_Event.Left_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Left_Arrow;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes use of the down arrow *)
      Procedure Down_Arrow;
        Const
          Title = 'Menu_Box_Type.Check_Event.Down_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Down_Arrow;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes use of the up arrow *)
      Procedure Up_Arrow;
        Const
          Title = 'Menu_Box_Type.Check_Event.Up_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Up_Arrow;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a page up *)
      Procedure Page_Up;
        const
          Title = 'Menu_Box_Type.Check_Event.Page_Up';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Page_Up;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a page down *)
      Procedure Page_Down;
        Const
          Title = 'Menu_Box_Type.Check_Event.Page_Down';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Page_Down;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes moving to beginning of the line *)
      Procedure Home_Routine;
        Const
          Title = 'Menu_Box_Type.Check_Event.Home_Routine';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set the start row back to the first element }
          If Start_Row <> 1
            then
              Begin
                Start_Row := 1;
               { Adjust horizontal scroll button position }
                HPosition.Horizontal := 1;
                If HPosition.Supervisor <> Nil
                  then
                    HPosition.Supervisor^.Internal_Force_Rebuild_Path;
              End;
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes moving to the end of the line *)
      Procedure End_Routine;
        Const
          Title = 'Menu_Box_Type.Check_Event.End_Routine';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Set the start row to the last element }
          If Start_Row <> Row_Limit
            then
              Begin
                Start_Row := Row_Limit;
               { Adjust horizontal scroll button position }
                HPosition.Horizontal := $FFFF;
                If HPosition.Supervisor <> Nil
                  then
                    HPosition.Supervisor^.Internal_Force_Rebuild_Path;
              End;
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure currently does nothing *)
      Procedure Control_Home;
        Const
          Title = 'Menu_Box_Type.Check_Event.Control_Home';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef SpeedPascal}
          Beep( 1000, 100 );
         {$EndIf}
{Unfinished}
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure currently does nothing *)
      Procedure Control_End;
        Const
          Title = 'Menu_Box_Type.Check_Event.Control_End';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef SpeedPascal}
          Beep( 1000, 100 );
         {$EndIf}
{Unfinished}
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine processes moving to the top of the menu *)
      Procedure Control_PageUp;
        Const
          Title = 'Menu_Box_Type.Check_Event.Control_PageUp';
        Var
          My_Pointer: Pointer;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the the top of the menu }
          Repeat
            My_Pointer := Get_Previous( Frame_Top );
            If My_Pointer <> Nil
              then
                Frame_Top := My_Pointer;
          Until My_Pointer = Nil;
          Menu^.List.Last := Frame_Top;
         { Adjust vertical scroll button position }
          VPosition.Vertical := 1;
          If VPosition.Supervisor <> Nil
            then
              VPosition.Supervisor^.Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine processes moving to the bottom of the menu *)
      Procedure Control_PageDown;
        Const
          Title = 'Menu_Box_Type.Check_Event.Control_PageDown';
        Var
          My_Pointer: Pointer;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move to the bottom of the menu }
          Repeat
            My_Pointer := Get_Next( Frame_Top );
            If My_Pointer <> Nil
              then
                Frame_Top := My_Pointer;
          Until My_Pointer = Nil;
          Menu^.List.Last := Frame_Top;
         { Adjust vertical scroll button position }
          VPosition.Vertical := $FFFF;
          If VPosition.Supervisor <> Nil
            then
              VPosition.Supervisor^.Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine processes searching the menu *)
      Procedure Letter_Search;
        Const
          Title = 'Menu_Box_Type.Check_Event.Letter_Search';
        Var
          My_Pointer: Pointer;
          Counter: LongInt;
          My_Data: String;
          Find: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Data := '';
          My_Pointer := Menu^.List.Last;
          Find := False;
          Counter := 0;
         { Repeat until we find the choice that matches the key }
          Repeat
            Repeat
              My_Pointer := Get_Next( My_Pointer );
              If My_Pointer <> Nil
                then
                  Begin
                    My_Data := Get_Data( My_Pointer );
                    If My_Data <> ''
                      then
                        Find := UpCase( My_Data[ 1 ] ) = UpCase( KeyStroke );
                  End;
            Until ( My_Pointer = Nil ) or Find;
            If not Find
              then
                My_Pointer := Menu^.List.Top;
            Inc( Counter );
          Until Find or ( Counter > 1 );
          If Find
            then
              Begin
               { Move the menu to the choice }
                Menu^.List.Last := My_Pointer;
                Find := False;
                My_Pointer := Frame_Top;
               { Adjust the frame if needed }
                For Counter := 1 to Frame_Height do
                  If My_Pointer <> Nil
                    then
                      If My_Pointer = Menu^.List.Last
                        then
                          Find := True
                        else
                          My_Pointer := Get_Next( My_Pointer );
                If not Find
                  then
                     Frame_Top := Menu^.List.Last;
               { Adjust vertical scroll button position }
                VPosition.Vertical := Calculate_Scroll_Vertical;
              End;
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine processes selecting a choice *)
      Procedure Select;
        Const
          Title = 'Menu_Box_Type.Check_Event.Select';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Signal that the action was handled }
          Acting_Element := Element_Number;
          Event_Code := Event_Finished;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Menu_Box_Type.Check_Event';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Action_Taken := False;
        Check_Event := True;
        If Selected in Flags
          then
            If Control_Key
              then
                Case Keystroke of
                  Right_Arrow_Code:
                    Right_Arrow;
                  Left_Arrow_Code:
                    Left_Arrow;
                  Home_Code:
                    Home_Routine;
                  End_Code:
                    End_Routine;
                  Control_Home_Code:
                    Control_Home;
                  Control_End_Code:
                    Control_End;
                  Down_Arrow_Code:
                    Down_Arrow;
                  Up_Arrow_Code:
                    Up_Arrow;
                  PageUp_Code:
                    Page_Up;
                  PageDown_Code:
                    Page_Down;
                  Control_PageUp_Code:
                    Control_PageUp;
                  Control_PageDown_Code:
                    Control_PageDown;
                End {case}
              else
                Case KeyStroke of
                  Control_D_Code:  {same as Right arrow}
                    Right_Arrow;
                  Control_S_Code:  {same as Left arrow}
                    Left_Arrow;
                  Control_X_Code:  {same as Down arrow}
                    Down_Arrow;
                  Control_E_Code:  {same as Up arrow}
                    Up_Arrow;
                  Control_R_Code:  {same as Page up}
                    Page_Up;
                  Control_C_Code:  {same as Page down}
                    Page_Down;
                  Control_W_Code:  {same as scroll up}
                    Up_Arrow;
                  Control_Z_Code:  {same as scroll down}
                    Down_Arrow;
                  'a' .. 'z', 'A' .. 'Z':  {Letter search}
                    Letter_Search;
                  Enter_Code:
                    Select;
                End; {case}
        If not Action_Taken
          then
            Check_Event := Element_Type.Check_Event( Keystroke, Control_Key, Action_Taken,
                                                     Event_Code, Acting_Element, My_Result, Extra );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Menu box type - Post action.

    This procedure handles the actions that the
    scroll bar(s) on the menu element generates.

************************************************)

    Procedure Menu_Box_Type.Post_Action( Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );

     (* This sub-function processes a button press  *)
      Procedure Button_Pressed;
        Const
          Title = 'Menu_Box_Type.Post_Action.Button_Pressed';
        Var
          My_Pointer: Pointer;
          Counter: Word_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Pointer := Frame_Top;
          For Counter := 1 to My_Result do
            If My_Pointer <> Nil
              then
                Begin
                  Menu^.List.Last := My_Pointer;
                  My_Pointer := Get_Next( My_Pointer )
                End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Menu_Box_Type.Post_Action';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' started' );
       {$EndIf}
        Case Event_Code of
          Event_Button_Pressed:
            Button_Pressed;
          Event_Up:
            Acting_Element := Button_Up_Arrow;
          Event_Down:
            Acting_Element := Button_Down_Arrow;
          Event_Left:
            Acting_Element := Button_Left_Arrow;
          Event_Right:
            Acting_Element := Button_Right_Arrow;
          Event_PageUp:
            Acting_Element := Button_Page_Up;
          Event_PageDown:
            Acting_Element := Button_Page_Down;
          Event_PageLeft:
            Acting_Element := Button_Page_Left;
          Event_PageRight:
            Acting_Element := Button_Page_Right;
          Event_Scroll_Up:
            Acting_Element := Button_Up_Arrow;
          Event_Scroll_Down:
            Acting_Element := Button_Down_Arrow;
          Event_Scroll_Left:
            Acting_Element := Button_Left_Arrow;
          Event_Scroll_Right:
            Acting_Element := Button_Right_Arrow;
          Event_Reposition:
            Acting_Element := Button_Reposition;
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Constructor:  Moveable button element type - Start.

    This method starts the moveable button element.  It has
    elements to track the pointer and also determines if the
    movement is going to be solely horizontal or vertical or
    neither.

***********************************************************)

    Constructor Moveable_Button_Element_Type.Start( New_Width, New_Height, VMovement, HMovement: Word;
                                                    Var My_Result: Integer_Type );
      Const
        Title = 'Moveable_Button_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the sub element }
        My_Result := 0;
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Last_Data.X := 0;
        Last_Data.Y := 0;
        Last_Data.Button1 := False;
        Last_Data.Button2 := False;
        Last_Data.Button3 := False;
        Last_Data.HWheel := 0;
        Last_Data.VWheel := 0;
        Maximum_X := HMovement;
        Maximum_Y := VMovement;
        If VMovement = 0
          then
            Orientation := Horizontal
          else
            If HMovement = 0
              then
                Orientation := Vertical
              else
                Orientation := Both;
        Position := Addr( Position_Default );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Moveable button element type - Vertical movement.

    This procedure processes a vertical button movement.

***********************************************************)

    Procedure Moveable_Button_Element_Type.Vertical_Movement( New_Y: LongInt );
      Const
        Title = 'Moveable_Button_Element_Type.Vertical_Movement';
      Var
        Value: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Clip the position to allowable area }
        If New_Y < 1
          then
            New_Y := 1
          else
            If New_Y > Maximum_Y
              then
                New_Y := Maximum_Y;
       { Update the tracking value }
        Value := ( New_Y * $FFFF ) div Maximum_Y;
        If Value < 0
          then
            Position^.Vertical := 0
          else
            If Value > $FFFF
              then
                Position^.Vertical := $FFFF
              else
                Position^.Vertical := Word( Value );
       { Set the position }
        Y := New_Y;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Moveable button element type - Horizontal movement.

    This procedure processes a horizontal button movement.

***********************************************************)

    Procedure Moveable_Button_Element_Type.Horizontal_Movement( New_X: LongInt );
      Const
        Title = 'Moveable_Button_Element_Type.Horizontal_Movement';
      Var
        Value: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Clip the position to allowable area }
        If New_X < 1
          then
            New_X := 1
          else
            If New_X > Maximum_X
              then
                New_X := Maximum_X;
       { Update the Tracking value }
        Value := ( New_X * $FFFF ) div Maximum_X;
        If Value < 0
          then
            Position^.Horizontal := 0
          else
            If Value > $FFFF
              then
                Position^.Horizontal := $FFFF
              else
                Position^.Horizontal := Word( Value );
       { Set the position }
        X := New_X;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Moveable button element type - Action.

    This method will track the movement of the
    pointer if it's button is pressed and pass the
    relative movement back to the structure if
    necessary.

*************************************************)

    Function Moveable_Button_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                  My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Moveable_Button_Element_Type.Action';
      Var
        Change_X,
        Change_Y: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Change_X := 0;
        Change_Y := 0;
       { Poll until the button is released }
        While Data.Button1 or Data.Button2 or Data.Button3 do
          Begin
            Last_Data := Data;
            Read_Pointer( Data );
           { Must do these in two lines to avoid conversion error with compiler }
            Change_X := Data.X;                  { Convert word to LongInt }
            Change_X := Change_X - Last_Data.X;  { Subtract word from LongInt }
            Change_Y := Data.Y;                  { Convert word to LongInt }
            Change_Y := Change_Y - Last_Data.Y;  { Subtract word from LongInt }
            If ( Change_X <> 0 ) or ( Change_Y <> 0 )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': New position calculation' );
                 {$EndIf}
                 { Calculate new position }
                  Case Orientation of
                    Vertical:
                      Vertical_Movement( Y + Change_Y );
                    Horizontal:
                      Horizontal_Movement( X + Change_X );
                    else {both}
                      Begin
                        Vertical_Movement( Y + Change_Y );
                        Horizontal_Movement( X + Change_X );
                      End;
                  End; {case}
                 { Set up for new location }
                  If Parent <> Nil
                    then
                      Parent^.Internal_Force_Rebuild_Path
                    else
                      Internal_Force_Rebuild_Path;
                End;
            Event_Code := Event_Reposition;
          End;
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
                End;
        Last_Data := Data;
        Action := True;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Moveable button element type - Internal draw.

    This method draws the moveable button but also looks for
    a signal to change it's location and adjusts itself.

***********************************************************)

    Procedure Moveable_Button_Element_Type.Internal_Draw;
      Const
        Title = 'Moveable_Button_Element_Type.Internal_Draw';
      Var
        New_Y,
        New_X: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Element_Type.Internal_Draw;
       { Draw box outline }
        Internal_Draw_Border( Images8.White, Images8.Grey );
       { Change scroll button positions if signaled to do so }
        If Position^.Vertical <> 0
          then
            Begin
              New_Y := ( Position^.Vertical * Maximum_Y ) div $FFFF;
              If ( New_Y > 0 ) and ( New_Y <= Maximum_Y )
                then
                  Y := New_Y;
              Position^.Vertical := 0;
            End;
        If Position^.Horizontal <> 0
          then
            Begin
              New_X := ( Position^.Horizontal * Maximum_X ) div $FFFF;
              If ( New_X > 0 ) and ( New_X <= Maximum_X )
                then
                  X := New_X;
              Position^.Horizontal := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Moveable button element type -  Set up.

    This method merely sets up the position pointer to a new
    location.

***********************************************************)

    Procedure Moveable_Button_Element_Type.Set_Up( Var Where: Position_Type; Var Supervisor: Element_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Moveable_Button_Element_Type.Set_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Position := Addr( Where );
        Position^.Supervisor := @Supervisor;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Slide element type - Start.

    this method sets up the slide element and also
    initializes the elements unique variables.

*************************************************)

    Constructor Slide_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Slide_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the sub element }
        My_Result := 0;
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Point_X := 0;
        Point_Y := 0;
        Flags := Flags + [ Always_Redraw ];
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Slide element type - Inside.

    This method returns the normal
    inside data but also calculates the
    pointer location relative to the
    element.

***************************************)

    Function Slide_Element_Type.Inside( P_X, P_Y: LongInt; Var P_Data: Pointer_Data_Type; Var Action_Taken: Boolean;
                                        Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Slide_Element_Type.Inside';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Inside := Element_Type.Inside( P_X, P_Y, P_Data, Action_Taken, Event_Code, Acting_Element, My_Result, Extra );
        Point_X := ( P_X - X );
        Point_Y := ( P_Y - Y );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Slide element type - Action.

    This method does the default action
    but also looks to see if the pointer
    was pressed above or below the slide
    button to generate additional event
    codes.

***************************************)

    Function Slide_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                        My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Slide_Element_Type.Action';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Perform default action }
        Action := Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
       { Process new actions }
        If Event_Code = Event_Button_Pressed
          then
            Begin
              Event_Code := Event_None;
              If Sub_Elements <> Nil
                then
                  Begin
                    If Point_Y < Sub_Elements^.Y
                      then
                        Event_Code := Event_PageUp;
                    If Point_Y > Sub_Elements^.Y + Sub_Elements^.Height
                      then
                        Event_Code := Event_PageDown;
                    If Point_X < Sub_Elements^.X
                      then
                        Event_Code := Event_PageLeft;
                    If Point_X > Sub_Elements^.X + Sub_Elements^.Width
                      then
                        Event_Code := Event_PageRight;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Text Edit Element Type - Start.

    This method starts up the edit type and sets
    things to default values.

************************************************)

    Constructor Text_Edit_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Text_Edit_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base element }
        My_Result := 0;
        Text_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Frame_Start := 0;
        Frame_Finish := 0;
        Cursor_Location := 0;
        Text_Pointer := Nil;
        Original := '';
        Flags := Flags + [ Always_Redraw, Selectable ];
        Overwrite := False;
        Cursor_Color := Images8.Red;
        Normal_Cursor_Character := Cursor_Normal;
        Overwrite_Cursor_Character := Cursor_Overwrite;
        Allow_Selection := False;
        Selection_Start := 0;
        Selection_Finish := 0;
        Where_X := 0;
        Where_Y := 0;
        Previous_Key := #0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Text Edit Element Type - Set selection.

    When passed a true value, selection mode is enabled,
    where as the user can define and minupulate blocks of
    text.  It's disabled by default.

***********************************************************)

    Procedure Text_Edit_Element_Type.Set_Selection( Selection_On: Boolean );
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Text_Edit_Element_Type.Set_Selection';
      Begin
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' starting with ', Selection_On );
       {$EndIf}
        Allow_Selection := Selection_On;
       {$IfDef Trace}
        TWriteln( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Text Edit Element Type - Set cursor.

    This method alters the cursor characters,
    color and mode from the default values to
    what-ever is wished.  Each edit field can
    have it's own cursor color and character if
    wanted.

************************************************)

    Procedure Text_Edit_Element_Type.Set_Cursor( New_Cursor_Color: Byte; Overwrite_Mode: Boolean;
                                                 Normal_Char, Overwrite_Char: Char );
      Const
        Title = 'Text_Edit_Element_Type.Set_Cursor';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Cursor_Color := New_Cursor_Color;
        Overwrite := Overwrite_Mode;
        Normal_Cursor_Character := Normal_Char;
        Overwrite_Cursor_Character := Overwrite_Char;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Constructor:  Text Edit Element Type - Set text.

    This method sets the text for the editor to
    work on.  It also sets up the location
    internal to the element and the text color.

************************************************)

    Procedure Text_Edit_Element_Type.Set_Text( New_X, New_Y: Integer; Var New_Text: String; New_Text_Color: Byte );
      Const
        Title = 'Text_Edit_Element_Type.Set_Text';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Text_Element_Type.Set_Text( New_X, New_Y, New_Text, New_Text_Color );
        Text_Pointer := @New_Text;
        Original := New_Text;
        If Length( Text_Data ) < 253
          then
            Text_Data := Text_Data + ' ';
        Cursor_Location := 1;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Text Edit Element Type - Internal draw.

    This method overrides the default drawing
    routine so that the text cursor can also be
    drawn in the element and also calculates
    where the end of the draw window is within
    the frame.

************************************************)

    Procedure Text_Edit_Element_Type.Internal_Draw;
      Const
        Title = 'Text_Edit_Element_Type.Internal_Draw';
      Var
        Counter: Integer;
        Temp: String;
        Cursor_Character: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Draw the element background }
        Element_Type.Internal_Draw;
       { Draw the element selection text }
        If Allow_Selection and ( Selection_Start > 0 ) and ( Selection_Finish > 0 )
          then
            Begin
              Temp := '';
              For Counter := 1 to Pred( Selection_Start ) do
                Temp := Temp + ' ';
              For Counter := Selection_Start to Selection_Finish do
                Temp := Temp + #219;
              If Frame_Start > 0
                then
                  Truncate_String( Temp, Frame_Start );
              If Temp <> ''
                then
                  If not Image_Put_String( Image, Text_X, Text_Y, Temp, Color2 )
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Image_Put_String error' );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 1 );
                       {$EndIf}
                      End;
            End;
       { Draw the element text }
        Temp := Text_Data;
        If Frame_Start > 0
          then
            Truncate_String( Temp, Frame_Start );
        If Temp <> ''
          then
            If Image_Put_String( Image, Text_X, Text_Y, Temp, Text_Color )
              then
                Begin
                  Frame_Finish := Frame_Start + ( Width div Character_Width );
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Image_Put_String failed' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 2 );
                 {$EndIf}
                End;
       { Draw the cursor if focus in on element }
        If Selected in Flags
          then
            Begin
           { Set the element cursor type }
            If Overwrite
              then
                Cursor_Character := Overwrite_Cursor_Character
              else
                Cursor_Character := Normal_Cursor_Character;
           { Draw the cursor }
            Temp := Cursor_Character;
            For Counter := 2 to Cursor_Location do
              Temp := ' ' + Temp;
            If Frame_Start > 0
              then
                Truncate_String( Temp, Frame_Start );
            If not Image_Put_String( Image, Text_X, Text_Y, Temp, Cursor_Color )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Image_Put_String failed' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 3 );
                 {$EndIf}
                End;
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Text Edit Element Type - Fix selections.

    This procedure swaps the selection beginning and ending
    if necessary.

***********************************************************)

    Procedure Text_Edit_Element_Type.Fix_Selections;
      Const
        Title = 'Text_Edit_Element_Type.Fix_Selections';
      Var
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Selection_Start <> 0 ) and ( Selection_Finish <> 0 )
          then
            Begin
              Hold := Length( Text_Data );
              If Selection_Start > Hold
                then
                  Selection_Start := Hold;
              If Selection_Finish > Hold
                then
                  Selection_Finish := Hold;
              If ( Selection_Finish < Selection_Start )
                then
                  Begin
                    Hold := Selection_Start;
                    Selection_Start := Selection_Finish;
                    Selection_Finish := Hold;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Text Edit Element Type - Check event.

    This override method handles the keystrokes
    for the menu box element and takes
    appropriate action for them.

************************************************)

    Function Text_Edit_Element_Type.Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                                 Var Event_Code, Acting_Element, My_Result: LongInt;
                                                 Extra: Pointer ): Boolean;

     (* This sub-procedure moves the cursor right *)
      Procedure Right_Arrow;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Right_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the cursor location }
          If Cursor_Location < Length( Text_Data )
            then
              Begin
                Inc( Cursor_Location );
                If Cursor_Location >= Frame_Finish
                  then
                    Inc( Frame_Start );
                Internal_Force_Rebuild_Path;
              End
            else
              Sound( 1000, 100 );
         { Signal that the action was handled }
          Action_Taken := True;
          KeyStroke := #255;
          Acting_Element := Element_Number;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves the cursor left *)
      Procedure Left_Arrow;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Left_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the cursor location }
          If Cursor_Location > 1
            then
              Begin
                Dec( Cursor_Location );
                If Cursor_Location <= Frame_Start
                  then
                    Dec( Frame_Start );
                Internal_Force_Rebuild_Path;
              End
            else
              Sound( 1000, 100 );
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves cursor to beginning of line *)
      Procedure Home_Routine;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Home_Routine';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Cursor_Location := 1;
          Frame_Start := 0;
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves cursor to the end of the line *)
      Procedure End_Routine;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.End_Routine';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          While Cursor_Location < Length( Text_Data ) do
            Begin
              Inc( Cursor_Location );
              If Cursor_Location >= Frame_Finish
                then
                  Begin
                    Inc( Frame_Start );
                    Inc( Frame_Finish );
                  End;
              Internal_Force_Rebuild_Path;
            End;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure, either overwrites at cursor location or inserts *)
      Procedure Characters;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Characters';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Add or change the character in the string }
          If Overwrite
            then
              Text_Data[ Cursor_Location ] := Keystroke
            else
              Begin
                Insert( Keystroke, Text_Data, Cursor_Location );
               { Move selection if needed }
                If Allow_Selection
                  then
                    Begin
                      If ( Selection_Start >= Cursor_Location ) and ( Selection_Start < Length( Text_Data ) )
                        then
                          Inc( Selection_Start );
                      If ( Selection_Finish >= Cursor_Location ) and ( Selection_Finish < Length( Text_Data ) )
                        then
                          Inc( Selection_Finish );
                    End;
              End;
         { Adjust the cursor location and frame if necessary }
          If Cursor_Location < Length( Text_Data )
            then
              Begin
                Inc( Cursor_Location );
                If Cursor_Location >= Frame_Finish
                  then
                    Inc( Frame_Start );
              End;
         { Signal to rebuild the element }
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure deletes the character at the cursor location *)
      Procedure Delete_Key;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Delete_Key';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Delete the character at the cursor location }
          Delete( Text_Data, Cursor_Location, 1 );
          Text_Data := Text_Data + ' ';
         { Move the selection if necessary }
          If Allow_Selection
            then
              Begin
                If ( Selection_Start > Cursor_Location ) and ( Selection_Start > 1 )
                  then
                    Dec( Selection_Start );
                If ( Selection_Finish > Cursor_Location ) and ( Selection_Finish > 1 )
                  then
                    Dec( Selection_Finish );
              End;
         { Signal to rebuild the element }
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure deletes character to left of cursor location and moves cursor *)
      Procedure Backspace;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Backspace';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the cursor location }
          If Cursor_Location > 1
            then
              Begin
                Dec( Cursor_Location );
               { Delete the character }
                Delete( Text_Data, Cursor_Location, 1 );
                Text_Data := Text_Data + ' ';
               { Move the selection if necessary }
                If Allow_Selection
                  then
                    Begin
                      If ( Selection_Start > Cursor_Location ) and ( Selection_Start > 1 )
                        then
                          Dec( Selection_Start );
                      If ( Selection_Finish > Cursor_Location ) and ( Selection_Finish > 1 )
                        then
                          Dec( Selection_Finish );
                    End;
               { Update the frame location if needed }
                If Cursor_Location <= Frame_Start
                  then
                    Dec( Frame_Start );
               { Signal to rebuild the element }
                Internal_Force_Rebuild_Path;
              End
            else
              Sound( 1000, 100 );
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure make changes permanent and exit dialog *)
      Procedure Select;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Select';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          Event_Code := Event_Finished;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure restores text to original value and resets cursor, selection, etc *)
      Procedure Restore_Text;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Restore_Text';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Restore string to original text }
          Text_Data := Original;
         { Move cursor back to the beginning }
          Cursor_Location := 1;
          Frame_Start := 0;
          Selection_Start := 0;
          Selection_Finish := 0;
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves cursor to begining or rightmost word *)
      Procedure Word_Right;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Word_Right';
        Var
          Look: Word;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Look := Cursor_Location;
         { Move to the end of the current word, }
          While ( Look < Length( Text_Data ) ) and not ( Text_Data[ Look ] in Word_Separators ) do
            Begin
              Inc( Look );
              If Look >= Frame_Finish
                then
                  Inc( Frame_Start );
            End;
         { Then to the begining of the next one }
          While ( Look < Length( Text_Data ) ) and ( Text_Data[ Look ] in Word_Separators ) do
            Begin
              Inc( Look );
              If Look >= Frame_Finish
                then
                  Inc( Frame_Start );
            End;
          Cursor_Location := Look;
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeySTroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves cursor to beginning of leftmost word *)
      Procedure Word_Left;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Word_Left';
        Var
          Look: Word;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Look := Cursor_Location;
         { Determine which situation is applicable }
          If Look = 1
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting' );
               {$EndIf}
                Exit;
              End;
         { Move to beginning of current word }
          While ( Look > 1 ) and not ( Text_Data[ Look ] in Word_Separators ) do
            Begin
              Dec( Look );
              If Look <= Frame_Start
                then
                  Dec( Frame_Start );
            End;
         { Exit if we're at the beginning of line, otherwise }
          If ( Look > 1 ) or ( Look <> Cursor_Location )
            then
              Begin
               { Move to end of previous word, ... }
                While ( Look > 1 ) and ( Text_Data[ Look ] in Word_Separators ) do
                  Begin
                    Dec( Look );
                    If Look <= Frame_Start
                      then
                        Dec( Frame_Start );
                  End;
               { ... then to the beginning. }
                While ( Look > 1 ) and not ( Text_Data[ Look ] in Word_Separators ) do
                  Begin
                    Dec( Look );
                    If Look <= Frame_Start
                      then
                        Dec( Frame_Start );
                  End;
               { Finally readjust }
                If ( Look < Length( Text_Data ) ) and ( Text_Data[ Look ] in Word_Separators )
                  then
                    Cursor_Location := Succ( Look )
                  else
                    Cursor_Location := Look;
              End;
          Internal_Force_Rebuild_Path;
         { Signal that the action was handled }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure sets the selection block beginning to cursor location *)
      Procedure Set_Block_Start;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Set_Block_Start';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Allow_Selection
            then
              Begin
                Selection_Start := Cursor_Location;
                Fix_Selections;
                Internal_Force_Rebuild_Path;
               { Signal that the action was handled }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure sets the selection block ending to cursor location *)
      Procedure Set_Block_Finish;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Set_Block_Finish';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Allow_Selection
            then
              Begin
                Selection_Finish := Cursor_Location;
                Fix_Selections;
                Internal_Force_Rebuild_Path;
               { Signal that the action was handled }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* If the cursor is in the middle of a word, that word, and only that word is selected *)
      Procedure Set_Block_Word;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Set_Block_Word';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Allow_Selection and not ( Text_Data[ Cursor_Location ] in Word_Separators )
            then
              Begin
               { Start the selection in the center of the current word }
                Selection_Start := Cursor_Location;
                Selection_Finish := Cursor_Location;
               { Move the front of the selection to beginning of the word }
                While ( Selection_Start > 2 ) and not ( Text_Data[ Pred( Selection_Start ) ] in Word_Separators ) do
                  Dec( Selection_Start );
               { Move the back of the selection to the end of the word }
                While ( Selection_Finish < Length( Text_Data ) ) and
                      not ( Text_Data[ Succ( Selection_Finish ) ] in Word_Separators ) do
                  Inc( Selection_Finish );
               { While unnecessary, it doesn't hurt to check }
                Fix_Selections;
                Internal_Force_Rebuild_Path;
               { Signal that the action was handled }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function cuts into the clipboard the current selection, resets the selection *)
      Function Delete_Block: Integer_Type;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Delete_Block';
        Var
          My_Result: Integer_Type;
          Deletion_Amount: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
          If Allow_Selection and ( Selection_Start <> 0 ) and ( Selection_Finish <> 0 )
            then
              Begin
               { Make sure things are set for deletion }
                Fix_Selections;
               { Calculate how much do delete }
                Deletion_Amount := Succ( Selection_Finish - Selection_Start );
               { The clipboard is a shared resource so we must lock it before use }
                My_Result := My_Clipboard.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Reserve_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Delete_Block := My_Result;
                      Exit;
                    End;
               { Copy the data }
                My_Clipboard.Data := Copy( Text_Data, Selection_Start, Deletion_Amount );
               { Release the clipboard }
                My_Result := My_Clipboard.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Release_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
                Delete( Text_Data, Selection_Start, Deletion_Amount );
               { Move cursor to beginning of block }
                Cursor_Location := Selection_Start;
                If ( Cursor_Location < Frame_Start ) or ( Cursor_Location > Frame_Finish )
                  then
                    Frame_Start := Cursor_Location;
               { Reset selection to nil }
                Selection_Start := 0;
                Selection_Finish := 0;
                Internal_Force_Rebuild_Path;
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         { Set return value }
          Delete_Block := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function cuts from the cursor to the end of the text into the clipboard *)
      Function Delete_To_EOL: Integer_Type;
        const
          Title = 'Text_Edit_Element_Type.Check_Event.Delete_To_EOL';
        Var
          My_Result: Integer_Type;
          Deletion_Amount: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
         { Calculate how much do delete }
          Deletion_Amount := Succ( Length( Text_Data ) - Cursor_Location );
          If Allow_Selection
            then
              Begin
               { The clipboard is a shared resource so we must lock it before use }
                My_Result := My_Clipboard.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Reserve_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Delete_To_EOL := My_Result;
                      Exit;
                    End;
               { Copy the data }
                My_Clipboard.Data := Copy( Text_Data, Cursor_Location, Deletion_Amount );
               { Release the clipboard }
                My_Result := My_Clipboard.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Release_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
              End;
          Delete( Text_Data, Cursor_Location, Deletion_Amount );
         { Reset selection to nil }
          Selection_Start := 0;
          Selection_Finish := 0;
          Internal_Force_Rebuild_Path;
         { Signal that action was taken }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         { Set return value }
          Delete_To_EOL := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves the cursor to beginning of block if allowed *)
      Procedure Move_Block_Start;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Move_Block_Start';
        Var
          Hold: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Determine if in selection mode }
          If Allow_Selection and ( Selection_Start <> 0 )
            then
              Begin
               { See which direction to move in }
                If Selection_Start < Cursor_Location
                  then
                    Begin
                     { We have to move to the left }
                      While ( Selection_Start < Cursor_Location ) and ( Cursor_Location > 1 ) do
                        Begin
                          Dec( Cursor_Location );
                          If ( Cursor_Location < Frame_Start ) and ( Frame_Start > 1 )
                            then
                              Dec( Frame_Start );
                        End
                    End
                  else
                    If Selection_Start > Cursor_Location
                      then
                        Begin
                         { We have to move to the right }
                          Hold := Length( Text_Data );
                          While ( Selection_Start > Cursor_Location ) and ( Cursor_Location < Hold ) do
                            Begin
                              Inc( Cursor_Location );
                              If Cursor_Location >= Frame_Finish
                                then
                                  Inc( Frame_Start );
                            End;
                        End;
                Internal_Force_Rebuild_Path;
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves the cursor to the ending of the block if allowed *)
      Procedure Move_Block_Finish;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Move_Block_Finish';
        Var
          Hold: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Determine if in selection mode }
          If Allow_Selection and ( Selection_Finish <> 0 )
            then
              Begin
               { See which direction we're moving in }
                If Selection_Finish < Cursor_Location
                  then
                    Begin
                     { We're moving to the left }
                      While ( Selection_Finish < Cursor_Location ) and ( Cursor_Location > 1 ) do
                        Begin
                          Dec( Cursor_Location );
                          If ( Cursor_Location < Frame_Start ) and ( Frame_Start > 1 )
                            then
                              Dec( Frame_Start );
                        End
                    End
                  else
                    If Selection_Finish > Cursor_Location
                      then
                        Begin
                         { We're moving to the right }
                          Hold := Length( Text_Data );
                          While ( Selection_Finish > Cursor_Location ) and ( Cursor_Location < Hold ) do
                            Begin
                              Inc( Cursor_Location );
                              If Cursor_Location >= Frame_Finish
                                then
                                  Inc( Frame_Start );
                            End;
                        End;
                Internal_Force_Rebuild_Path;
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function copys the block into the clipboard, but doesn't delete anything *)
      Function Copy_Block: Integer_Type;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Copy_Block';
        Var
          My_Result: Integer_Type;
          Copy_Amount: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
          If Allow_Selection and ( Selection_Start <> 0 ) and ( Selection_Finish <> 0 )
            then
              Begin
               { Make sure things are set for deletion }
                Fix_Selections;
               { Calculate how much to copy }
                Copy_Amount := Succ( Selection_Finish - Selection_Start );
               { The clipboard is a shared resource so we must lock it before use }
                My_Result := My_Clipboard.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Reserve_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Copy_Block := My_Result;
                      Exit;
                    End;
               { Copy the data }
                My_Clipboard.Data := Copy( Text_Data, Selection_Start, Copy_Amount );
               { Release the clipboard }
                My_Result := My_Clipboard.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Release_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         { Set return value }
          Copy_Block := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves the block ending position and the cursor *)
      Procedure Shift_Right_Arrow;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Shift_Right_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the cursor location }
          If Allow_Selection and ( Cursor_Location < Length( Text_Data ) )
            then
              Begin
               { Move the selection }
                If ( Selection_Start = 0 ) or ( Selection_Start > Cursor_Location ) or
                   ( Selection_Finish < Pred( Cursor_Location ) )
                  then
                    Selection_Start := Cursor_Location;
                Selection_Finish := Cursor_Location;
               { Move the cursor }
                Inc( Cursor_Location );
                If Cursor_Location >= Frame_Finish
                  then
                    Inc( Frame_Start );
                Internal_Force_Rebuild_Path;
               { Signal that the action was handled }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End
            else
              Sound( 1000, 100 );
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure moves the block starting position and the cursor *)
      Procedure Shift_Left_Arrow;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Shift_Left_Arrow';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Move the cursor location }
          If Allow_Selection and ( Cursor_Location > 1 )
            then
              Begin
               { Move the selection }
                If ( Selection_Finish = 0 ) or ( Selection_Finish < Cursor_Location ) or
                   ( Selection_Start > Succ( Cursor_Location ) )
                  then
                    Selection_Finish := Cursor_Location;
                Selection_Start := Cursor_Location;
               { Move the cursor }
                Dec( Cursor_Location );
                If Cursor_Location <= Frame_Start
                  then
                    Dec( Frame_Start );
                Internal_Force_Rebuild_Path;
               { Signal that the action was handled }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End
            else
              Sound( 1000, 100 );
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function inserts the clipboard data into the text at the cursor location *)
      Function Insert_Block: Integer_Type;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Insert_Block';
        Var
          My_Result: Integer_Type;
          Insertion_Text: String;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
          If Allow_Selection
            then
              Begin
               { Reserve the clipboard }
                My_Result := My_Clipboard.Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Reserve_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Insert_Block := My_Result;
                      Exit;
                    End;
               { Copy the data }
                Insertion_Text := My_Clipboard.Data;
               { Release the clipboard }
                My_Result := My_Clipboard.Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': My_Clipboard.Release_Fast error ', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                      RunError( My_Result );
                    End;
                Insert( Insertion_Text, Text_Data, Cursor_Location );
               { Set the selections to the new insertion }
                Selection_Start := Cursor_Location;
                Selection_Finish := Pred( Cursor_Location + Length( Insertion_Text ) );
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         { Set the return value }
          Insert_Block := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function cuts block of text and moves to current cursor location *)
      Function Move_Block: Integer_Type;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Move_Block';
        Var
          My_Result: Integer_Type;
          Insertion_Text: String;
          Deletion_Amount: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
          If Allow_Selection and ( Selection_Start <> 0 ) and ( Selection_Finish <> 0 )
            then
              Begin
               { Make sure things are set for deletion }
                Fix_Selections;
               { Skip of the cursor is inside the selection }
                If ( Cursor_Location >= Selection_Start ) and ( Cursor_Location <= Selection_Finish )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting' );
                     {$EndIf}
                      KeyStroke := #255;
                      Move_Block := 0;
                      Exit;
                    End;
               { Calculate how much do delete }
                Deletion_Amount := Succ( Selection_Finish - Selection_Start );
                Insertion_Text := Copy( Text_Data, Selection_Start, Deletion_Amount );
                Delete( Text_Data, Selection_Start, Deletion_Amount );
               { Move cursor if necessary }
                If Cursor_Location > Selection_Finish
                  then
                    Begin
                      Cursor_Location := ( Cursor_Location - Deletion_Amount );
                      Frame_Start := Cursor_Location;
                    End;
               { Insert the selection into the new location }
                Insert( Insertion_Text, Text_Data, Cursor_Location );
               { Set the selections to the new insertion }
                Selection_Start := Cursor_Location;
                Selection_Finish := Pred( Cursor_Location + Length( Insertion_Text ) );
                If Copy_To_Clipboard_On_Move
                  then
                    Begin
                     { The clipboard is a shared resource so we must lock it before use }
                      My_Result := My_Clipboard.Reserve_Fast;
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': My_Clipboard.Reserve_Fast error ', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'DlgSys8.' + Title + ': Reserve_Fast error', My_Result );
                           {$EndIf}
                            Move_Block := My_Result;
                            Exit;
                          End;
                     { Copy the data to the clipboard }
                      My_Clipboard.Data := Insertion_Text;
                     { Release the clipboard }
                      My_Result := My_Clipboard.Release_Fast;
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLnInt( Trace_File, Title + ': My_Clipboard.Release_Fast error ', My_Result );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Severe_Error_Dialog( 'DlgSys8.' + Title + ': Release_Fast error', My_Result );
                           {$EndIf}
                            RunError( My_Result );
                          End;
                    End;
                Internal_Force_Rebuild_Path;
               { Signal that action was taken }
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
          KeyStroke := #255;
         { Set the return code }
          Move_Block := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure deletes the word to the right of cursor, no saving on clipboard *)
      Procedure Delete_Word_Right;
        Const
          Title = 'Text_Edit_Element_Type.Check_Event.Delete_Word_Right';
        Var
          String_Length: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Get the length of the string }
          String_Length := Length( Text_Data );
         { Delete the current word characters }
          While( Cursor_Location <= String_Length ) and not ( Text_Data[ Cursor_Location ] in Word_Separators ) do
            Begin
              Delete( Text_Data, Cursor_Location, 1 );
              If ( Selection_Start > Cursor_Location ) and ( Selection_Start > 1 )
                then
                  Dec( Selection_Start );
              If ( Selection_Finish > Cursor_Location ) and ( Selection_Finish > 1 )
                then
                  Dec( Selection_Finish );
              String_Length := Length( Text_Data );
            End;
         { Delete characters until we're at the beginning of the next word }
          While( Cursor_Location <= String_Length ) and ( Text_Data[ Cursor_Location ] in Word_Separators ) do
            Begin
              Delete( Text_Data, Cursor_Location, 1 );
              If ( Selection_Start > Cursor_Location ) and ( Selection_Start > 1 )
                then
                  Dec( Selection_Start );
              If ( Selection_Finish > Cursor_Location ) and ( Selection_Finish > 1 )
                then
                  Dec( Selection_Finish );
              String_Length := Length( Text_Data );
            End;
         { reset the selection limits if exceeding the length }
          If Selection_Start > String_Length
            then
              Selection_Start := 0;
          If Selection_Finish > String_Length
            then
              Selection_Finish := 0;
         { Signal to rebuild the element }
          Internal_Force_Rebuild_Path;
         { Signal that action was taken }
          Action_Taken := True;
          Acting_Element := Element_Number;
          KeyStroke := #255;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Text_Edit_Element_Type.Check_Event';
      Var
        Routine_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Routine_Result := 0;
        Action_Taken := False;
        Check_Event := True;
        If Selected in Flags
          then
            If Control_Key
              then
                Case Keystroke of
                  Right_Arrow_Code:
                    If Get_KeyBoard_Shift
                      then
                        Shift_Right_Arrow
                      else
                        Right_Arrow;
                  Left_Arrow_Code:
                    If Get_KeyBoard_Shift
                      then
                        Shift_Left_Arrow
                      else
                        Left_Arrow;
                  Home_Code:
                    Home_Routine;
                  End_Code:
                    End_Routine;
                  Insert_Code:
                    If Get_KeyBoard_Shift
                      then
                        Routine_Result := Insert_Block
                      else
                        If Get_KeyBoard_Control
                          then
                            Routine_Result := Copy_Block
                          else
                            Overwrite := Not Overwrite;
                  Delete_Code:
                    If Get_KeyBoard_Shift or Get_KeyBoard_Control
                      then
                        Routine_Result := Delete_Block
                      else
                        Delete_Key;
                  Control_Left_Arrow_Code:
                    Word_Left;
                  Control_Right_Arrow_Code:
                    Word_Right;
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Control key = ' + KeyStroke );
                     {$EndIf}
                    End;
                End {case}
              else
                Begin
                  Case Previous_Key of
                    Control_K_Code:
                      Begin
                        Case KeyStroke of
                          'b', 'B', Control_B_Code:
                            Set_Block_Start;
                          'c', 'C', Control_C_Code:
                            Routine_Result := Copy_Block;
                          'k', 'K', Control_K_Code:
                            Set_Block_Finish;
                          't', 'T', Control_T_Code:
                            Set_Block_Word;
                          'v', 'V', Control_V_Code:
                            Routine_Result := Move_Block;
                          'y', 'Y', Control_Y_Code:
                            Routine_Result := Delete_Block;
                        End; {case}
                        If KeyStroke <> #0
                          then
                            Previous_Key := #0;
                      End;
                    Control_Q_Code:
                      Begin
                        Case KeyStroke of
                          'b', 'B', Control_B_Code:
                            Move_Block_Start;
                          'd', 'D', Control_D_Code:
                            End_Routine;
                          'k', 'K', Control_K_Code:
                            Move_Block_Finish;
                          'l', 'L', Control_L_Code:
                            Restore_Text;
                          's', 'S', Control_S_Code:
                            Home_Routine;
                          'y', 'Y', Control_Y_Code:
                            Routine_Result := Delete_To_EOL;
                        End; {case}
                        If KeyStroke <> #0
                          then
                            Previous_Key := #0;
                      End;
                    else
                      Previous_Key := #0;
                  End; {Case}
                  Case KeyStroke of
                    'a' .. 'z', 'A' .. 'Z',
                    '0' .. '9',
                    ' ', '!', '~', '`', '@', '#', '$', '%', '^', '&', '*', '(', ')',
                    '_', '-', '=', '+', '[', '{', ']', '}', '"', '\', '|', ':', ';',
                    ',', '<', '.', '>', '?', '/', '''':
                      Characters;
                    Enter_Code:
                      Select;
                    Control_A_Code: { same as Control Left Arrow }
                      Word_Left;
                    Control_D_Code: { same as Right arrow }
                      Right_Arrow;
                    Control_F_Code: { same as Control Right Arrow}
                      Word_Right;
                    Control_G_Code: { same as Delete }
                      Delete_Key;
                    Control_H_Code: { same as Backspace }
                      Backspace;
                    Control_K_Code: { Set up to read next keystroke }
                      Previous_Key := Control_K_Code;
                    Control_Q_Code: { Set up to read next keystroke }
                      Previous_Key := Control_Q_Code;
                    Control_S_Code: { same as Left arrow}
                      Left_Arrow;
                    Control_T_Code:
                      Delete_Word_Right;
                    Control_V_Code: { same as insert}
                      Overwrite := not Overwrite;
                    Control_Y_Code:
                      Restore_Text;
                    Tab_Code:
                      Begin
                     { Tab is normally used to switch between fields }
                      End;
                    #255, #0: { Ignore }
                      Begin
                      End;
                    Control_R_Code:  {same as Page up}
                      Begin
                        Sound( 1000, 100 );
                      End;
                    Control_C_Code:  {same as Page down}
                      Begin
                        Sound( 1000, 100 );
                      End;
                    Control_W_Code:  {same as scroll up}
                      Begin
                        Sound( 1000, 100 );
                      End;
                    Control_Z_Code:  {same as scroll down}
                      Begin
                        Sound( 1000, 100 );
                      End;
                    else
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Key = ' + KeyStroke );
                       {$EndIf}
                        Characters;
                      End;
                  End; {case}
                End;
        If Action_Taken
          then
            Text_Pointer^ := Text_Data
          else
            Check_Event := Element_Type.Check_Event( Keystroke, Control_Key, Action_Taken,
                                                     Event_Code, Acting_Element, My_Result, Extra );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Text Edit Element Type - Inside.

    This method intercepts data from the inside
    function to track pointer movement within
    the element.

************************************************)

    Function Text_Edit_Element_Type.Inside( Pointer_X, Pointer_Y: LongInt; Var Data: Pointer_Data_Type;
                                            Var Action_Taken: Boolean; Var Event_Code, Acting_Element,
                                            My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Text_Edit_Element_Type.Inside';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where_X := Succ( Pointer_X - X );
        Where_Y := Succ( Pointer_Y - Y );
        Inside := Text_Element_Type.Inside( Pointer_X, Pointer_Y, Data, Action_Taken,
                                            Event_Code, Acting_Element, My_Result, Extra );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Text Edit Element Type - Action.

    This method gets called when action is to be
    performed on the text edit element.

************************************************)

    Function Text_Edit_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                            My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Text_Edit_Element_Type.Action';
      Var
        New_Data: Pointer_Data_Type;
        Change_X,
        Drag_End_Location,
        New_Cursor_Location: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Action := False;
        If Data.Button1 and ( Where_X > 0 ) and ( Where_Y > 0 ) and ( Where_X <= Width ) and ( Where_Y <= Height )
          then
            Begin
             { Move the cursor to where the button was pressed }
              New_Cursor_Location := Succ( Where_X div Character_Width ) - Frame_Start;
              If ( New_Cursor_Location >= Frame_Start ) and ( New_Cursor_Location <= Frame_Finish )
                then
                  Cursor_Location := New_Cursor_Location;
             { If Allow_Selection is true, then get the selection }
              If Allow_Selection
                then
                  Begin
                   { Poll until the button is released }
                    New_Data := Data;
                    While New_Data.Button1 or New_Data.Button2 or New_Data.Button3 do
                      Read_Pointer( New_Data );
                   { Must do these in two lines to avoid conversion error with compiler }
                    Change_X := New_Data.X;        { Convert word to LongInt }
                    Change_X := Change_X - Data.X; { Subtract word from LongInt }
                   { Calculate the drag end location }
                    Drag_End_Location := Succ( ( Where_X + Change_X ) div Character_Width ) - Frame_Start;
                   { Clip the selection to within the frame }
                    If Drag_End_Location < Frame_Start
                      then
                        Drag_End_Location := Frame_Start;
                    If Drag_End_Location > Frame_Finish
                      then
                        Drag_End_Location := Frame_Finish;
                   { Button is released, now figure out what's selected }
                    If Drag_End_Location < Cursor_Location
                      then
                        Begin
                         { Backward drag }
                          Selection_Start := Drag_End_Location;
                          Selection_Finish := Cursor_Location;
                        End
                      else
                        If Drag_End_Location > Cursor_Location
                          then
                            Begin
                             { Foreward drag }
                              Selection_Start := Cursor_Location;
                              Selection_Finish := Drag_End_Location;
                            End;
                   { Move cursor to end of selection }
                    Cursor_Location := Drag_End_Location;
                   { If cursor location exceeds the string size, fix this }
                    While ( Cursor_Location > Length( Text_Data ) ) and ( Cursor_Location < 250 ) do
                      Text_Data := Text_Data + ' ';
                  End;
              Internal_Force_Rebuild_Path;
             { If not selected, then move selection here }
              If ( Selectable in Flags ) and ( not ( Selected in Flags ) )
                then
                  Begin
                    Clear_Selections;
                    Flags := Flags + [ Selected ];
                  End;
             { Signal that we're finished }
              Acting_Element := Element_Number;
              Event_Code := Event_Selection_Altered;
              Action := True;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Toggle element type - Start.

    This method stars up the toggle element and
    sets it up for a standard toggle switch
    based on the style of the pascal IDE.

************************************************)

    Constructor Toggle_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Toggle_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the sub-element }
        My_Result := 0;
        Text_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Initialize new variables }
        Toggle := Nil;
        True_String := Toggle_Default_True;
        False_String := Toggle_Default_False;
        True_Color := Images8.Black;
        False_Color := Images8.Black;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Toggle element type - Action.

    This method is called to perform the button
    action for the toggle element.  It basically
    changes the value to it's opposite.

************************************************)

    Function Toggle_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                         My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Toggle_Element_Type.Action';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Action := Text_Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
        Case Event_Code of
          Event_Button_Pressed:
            Begin
              If ( Toggle <> Nil )
                then
                  Toggle^ := not Toggle^;
            End;
          else
            Begin
             { nothing here yet }
            End;
        End; {case}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(************************************************

  Procedure:  Toggle element type - Internal draw.

    This method is called to draw in the toggle
    button element.  The button contains two
    strings it uses to represent the buttons in
    both states.

************************************************)

    Procedure Toggle_Element_Type.Internal_Draw;
      Const
        Title = 'Toggle_Element_Type.Internal_Draw';
      Var
        Calculate: Word;
        Button_String: String;
        Button_Color: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Draw the base element }
        Element_Type.Internal_Draw;
        If Toggle <> Nil
          then
            Begin
              If Toggle^
                then
                  Begin
                    Button_String := True_String;
                    Button_Color := True_Color;
                  End
                else
                  Begin
                    Button_String := False_String;
                    Button_Color := False_Color;
                  End;
             { Draw the text }
              If not Image_Put_String( Image, 2, 2, Button_STring, Button_Color )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Put_String failed for draw toggle' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 1 );
                   {$EndIf}
                  End;
            End
          else
            Begin
             { Draw the text }
              If not Image_Put_String( Image, 2, 2, 'Undefined Toggle', Images8.Red )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Put_String failed for nil toggle' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 2 );
                   {$EndIf}
                  End;
            End;
        If Text_Data <> ''
          then
            Begin
              If Selected in Flags
                then
                  Button_Color := Images8.White
                else
                  Button_Color := Text_Color;
              Calculate := 2 + ( Succ( Length( Button_String ) ) * Character_Width );
             { Draw the text }
              If not Image_Put_String( Image, Calculate, 2, Text_Data, Button_Color )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Image_Put_String failed for draw string' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Image_Put_String error', 3 );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Toggle element type - Check event.

    This method is called to handle the keystroke
    for the toggle element.  Normally the enter
    key would toggle the value, but we don't want
    that to happen in this instance, instead we
    need it to work like the escape key, so we
    must override it.

************************************************)

    Function Toggle_Element_Type.Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                              Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Toggle_Element_Type.Check_Event';
      Var
        Check_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case KeyStroke of
          Enter_Code:
            KeyStroke := Escape_Code;
        End; {case}
        Check_Result := Element_Type.Check_Event( KeyStroke, Control_Key, Action_Taken,
                                                  Event_Code, Acting_Element, My_Result, Extra );
       { Set the return value }
        Check_Event := Check_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Function:  Toggle element type - Alter button.

    This method allows the user to use alternative
    characters and colors for the toggle button.
    Only the color will be changed if an empty
    string is passed to the method.

************************************************)

    Procedure Toggle_Element_Type.Alter_Button( On_String: String; On_Color: Byte; Off_String: String; Off_Color: Byte );
      Const
        Title = 'Toggle_Element_Type.Alter_Button';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If On_String <> ''
          then
            True_String := On_String;
        True_Color := On_Color;
        If Off_String <> ''
          then
            False_String := Off_String;
        False_Color := Off_Color;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor: Real Edit Element Type - Start.

    This method sets up the Real number editing
    box element and sets the number to a default
    value.  The Set Number method must be called
    prior to use or the element will fail.

************************************************)

    Constructor Real_Edit_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Real_Edit_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base element }
        My_Result := 0;
        Text_Edit_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Initialize new elements }
        Real_Text := '0.0';
        Number_Pointer := Nil;
        Text_Pointer := @Real_Text;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Real edit element type - Set Number.

    This method sets up the number for the real
    number editing box. It also positions the
    number in the box and set's the drawing color.

************************************************)

    Procedure Real_Edit_Element_Type.Set_Number( New_X, New_Y: Integer; Var New_Number: Extended; New_Number_Color: Byte );
      Const
        Title = 'Real_Edit_Element_Type.Set_Number';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Number_Pointer := @New_Number;
        Str( New_Number: 10: 10, Real_Text );
        Text_Edit_Element_Type.Set_Text( New_X, New_Y, Real_Text, New_Number_Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Real edit element type - Internal draw.

    This method is responsible for drawing the real number
    but also does the actual number conversion and
    determines the background color depending on the
    validity of the text string.

***********************************************************)

    Procedure Real_Edit_Element_Type.Internal_Draw;
      Const
        Title = 'Real_Edit_Element_Type.Internal_Draw';
      Var
       {$IfDef SpeedPascal}
        Return_Code: Integer;
       {$Else}
        Return_Code: Integer_Type;
       {$EndIf}
        Temp_Text: String;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid elements }
        If ( Number_Pointer = Nil ) or ( Text_Pointer = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Nil pointer' );
             {$EndIf}
              Exit;
            End;
       { Get the string and fix it }
        Temp_Text := Text_Pointer^;
        Hold := Pos( ' ', Temp_Text );
        While Hold <> 0 do
          Begin
            Delete( Temp_Text, Hold, 1 );
            Hold := Pos( ' ', Temp_Text );
          End;
       { Test for valid number }
        Val( Temp_Text, Number_Pointer^, Return_Code );
       { Set color depending on the result }
        If Return_Code = 0
          then
            Color1 := Light_Green
          else
            Color1 := Light_Red;
       { Draw the text }
        Text_Edit_Element_Type.Internal_Draw;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor: Integer Edit Element Type - Start.

    This method sets up the Integer number
    editing box element and sets the number to a
    default value.  The Set Number method must be
    called prior to use or the element will fail.

*************************************************)

    Constructor Integer_Edit_Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Integer_Edit_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the element }
        My_Result := 0;
        Text_Edit_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Initialize new variables }
        Integer_Text := '0';
        Number_Pointer := Nil;
        Text_Pointer := @Integer_Text;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Integer edit element type - Set Number.

    This method sets up the number for the
    integer number editing box. It also positions
    the number in the box and set's the drawing
    color.

*************************************************)

    Procedure Integer_Edit_Element_Type.Set_Number( New_X, New_Y: Integer; Var New_Number: LongInt; New_Number_Color: Byte );
      Const
        Title = 'Integer_Edit_Element_Type.Set_Number';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Number_Pointer := @New_Number;
        Str( New_Number, Integer_Text );
        Text_Edit_Element_Type.Set_Text( New_X, New_Y, Integer_Text, New_Number_Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Integer edit element type - Internal draw.

    This method is responsible for drawing the number but
    also does the actual number conversion and determines
    the background color depending on the validity of the
    text string.

***********************************************************)

    Procedure Integer_Edit_Element_Type.Internal_Draw;
      Const
        Title = 'Integer_Edit_Element_Type.Internal_Draw';
      Var
       {$IfDef SpeedPascal}
        Return_Code: Integer;
       {$Else}
        Return_Code: Integer_Type;
       {$EndIf}
        Temp_Text: String;
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Test for valid pointers }
        If ( Number_Pointer = Nil ) or ( Text_Pointer = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Nil pointer' );
             {$EndIf}
              Exit;
            End;
       { Fix the string }
        Temp_Text := Text_Pointer^;
        Hold := Pos( ' ', Temp_Text );
        While Hold <> 0 do
          Begin
            Delete( Temp_Text, Hold, 1 );
            Hold := Pos( ' ', Temp_Text );
          End;
       { Test the string }
        Val( Temp_Text, Number_Pointer^, Return_Code );
       { Change color depending on result }
        If Return_Code = 0
          then
            Color1 := Light_Green
          else
            Color1 := Light_Red;
       { Draw the element }
        Text_Edit_Element_Type.Internal_Draw;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:   Color change button type - start.

    This method initializes the color change
    button type element.  It returns zero if
    successful, otherwise an error code.

************************************************)

    Constructor Color_Change_Button_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Color_Change_Button_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize default element }
        My_Result := 0;
        Button_Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
             {$EndIf}
            End;
       { Set up new variables }
        Red_Pointer := Nil;
        Blue_Pointer := Nil;
        Green_Pointer := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(************************************************

  Function:  Color Change button type - Action.

    This method alters the action of the default
    action button so that it changes the color
    values when the button records a pressed
    action.

************************************************)

    Function Color_Change_Button_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                              My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Color_Change_Button_Type.Action';
      Var
        Red_Byte,
        Blue_Byte,
        Green_Byte: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Do default action }
        Action := Text_Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
        Case Event_Code of
          Event_Button_Pressed:
            Begin
             { Adjust color }
              Seperate_Color( Color1, Red_Byte, Blue_Byte, Green_Byte );
              If Red_Pointer <> Nil
                then
                  Red_Pointer^ := Red_Byte shl 8;
              If Blue_Pointer <> Nil
                then
                  Blue_Pointer^ := Blue_Byte shl 8;
              If Green_Pointer <> Nil
                then
                  Green_Pointer^ := Green_Byte shl 8;
              Button_Action( Event_Code, Acting_Element, My_Result, Extra );
            End;
          else
            Begin
             { Do nothing }
            End;
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color Change button type - Set pointers.

    This method alters the various pointers from the default
    values to the new given pointer values.

***********************************************************)

    Procedure Color_Change_Button_Type.Set_Pointers( New_Red_Pointer, New_Blue_Pointer, New_Green_Pointer: Pointer );
      Const
        Title = 'Color_Change_Button_Type.Set_Pointers';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If New_Red_Pointer <> Nil
          then
            Red_Pointer := New_Red_Pointer;
        If New_Blue_Pointer <> Nil
          then
            Blue_Pointer := New_Blue_Pointer;
        If New_Green_Pointer <> Nil
          then
            Green_Pointer := New_Green_Pointer;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make dialog box.

    As previously defined.

***************************************)

    Function Make_Dialog_Box( Width, Height: Word; Dialog_Title: String ): Dialog_Type_Pointer;
      Const
        Title = 'Make_Dialog_Box';
      Var
        My_Box: Dialog_Type_Pointer;
        My_Title: Title_Bar_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Create the box }
        My_Box := Internal_Create_Dialog_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Box = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Dialog_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Dialog_Element error', My_Result );
             {$EndIf}
              Make_Dialog_Box := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Dialog_Box := My_Box;
       { Create the bar }
        My_Title := Internal_Create_Title_Bar_Element( Width, 10, My_Result );
        If ( My_Result <> 0 ) or ( My_Title = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Title_Bar_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Title_Bar_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set the title bar colors }
        My_Result := My_Title^.Set_Colors( Images8.Blue, Images8.Light_Blue, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Title^.Set_Draw_Style( Draw_Dithered_Horizontal );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Draw_Style error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Draw_Style error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Title^.Set_Text( 2, 2, Dialog_Title, Images8.White );
        My_Result := My_Title^.Set_Position( 1, 1 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Set_Colors( Images8.Light_Gray, Images8.White, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Title );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make button.

    As previously defined.

***************************************)

    Function Make_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                          My_Action: Button_Procedure_Type ): Button_Element_Type_Pointer;
      Const
        Title = 'Make_Button';
      Var
        Test_Action: Pointer absolute My_Action;
        My_New_Button: Button_Element_Type_Pointer;
        Where: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Verify parameters }
        If Width = 0
          then
            Width := ( Character_Width * Length( My_Text ) );
        If Height = 0
          then
            Height := Text_Height;
       { Create the button }
        My_New_Button := Internal_Create_Button_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_New_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
             {$EndIf}
              Make_Button := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Button := My_New_Button;
       { Set the button colors }
        My_Result := My_New_Button^.Set_Colors( Images8.Light_Gray, Images8.White, My_Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        If My_Text <> ''
          then
            Begin
              Where := Width - ( Length( My_Text ) * 8 );
              If Where < 0
                then
                  Where := 0;
              Where := Succ( Where div 2 );
              My_New_Button^.Set_Text( Where, 2, My_Text, Images8.Gray );
            End;
        My_Result := My_New_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
              Exit;
            End;
        If Test_Action <> Nil
          then
            My_New_Button^.Set_Action( My_Action );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make vertical slider.

    As previously defined.

***************************************)

    Function Make_Vertical_Slider( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                   Var Data: Word; Index: Word ): Element_Type_Pointer;
      Const
        Title = 'Make_Vertical_Slider';
      Var
        My_Slider: Element_Type_Pointer;
        My_Top_Button,
        My_Bottom_Button: Extended_Button_Element_Type_Pointer;
        My_Body: Slide_Bar_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Initialize variables }
        My_Result := 0;
        My_Top_Button := Nil;
        My_Bottom_Button := Nil;
        My_Body := Nil;
       { Start creating }
        My_Slider := Internal_Create_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Slider = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Element error', My_Result );
             {$EndIf}
              Make_Vertical_Slider := Nil;
              Exit;
            End;
       { Set the return code }
        Make_Vertical_Slider := My_Slider;
       { Set the slider colors }
        My_Result := My_Slider^.Set_Colors( Background_Color, Images8.Yellow, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the top button }
        My_Top_Button := Internal_Create_Extended_Button_Element( Width, Button_Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Top_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title +
                           ' exiting, Internal_Create_Extended_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Extended_Button_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Top_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Top_Button^.Set_Text( 2, 2, #24, Images8.Green );
        My_Result := My_Top_Button^.Set_Position( 1, 1 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Top_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Top_Button^.Set_Up( Data, Index );
       {$IfDef FreePascal}
        My_Top_Button^.Set_Action( @Up_Button_Action );
       {$Else}
        My_Top_Button^.Set_Action( Up_Button_Action );
       {$EndIf}
        My_Top_Button^.Alter_Stickiness( False );
       { Add the top button to the slider }
        My_Result := My_Slider^.Add_Sub_Element( My_Top_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the bottom button }
        My_Bottom_Button := Internal_Create_Extended_Button_Element( Width, Button_Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Bottom_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title +
                           ': Internal_Create_Extended_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Extended_Button_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Bottom_Button^.Set_Colors( Images8.Light_Gray, Images8.Yellow, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Bottom_Button^.Set_Text( 2, 2, #25, Images8.Green );
        My_Result := My_Bottom_Button^.Set_Position( 1, Succ( Height - My_Bottom_Button^.Get_Height ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Bottom_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Bottom_Button^.Set_Up( Data, Index );
       {$IfDef FreePascal}
        My_Bottom_Button^.Set_Action( @Down_Button_Action );
       {$Else}
        My_Bottom_Button^.Set_Action( Down_Button_Action );
       {$EndIf}
        My_Bottom_Button^.Alter_Stickiness( False );
       { Add the bottom button to the slider }
        My_Result := My_Slider^.Add_Sub_Element( My_Bottom_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the slide bar }
        My_Body := Internal_Create_Slide_Bar_Element( Width, Succ( Succ( Height ) - My_Top_Button^.Get_Height -
                                                                   My_Bottom_Button^.Get_Height ), My_Result );
        If ( My_Result <> 0 ) or ( My_Body = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Body^.Set_Colors( Foreground_Color, Background_Color, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Body^.Set_Position( 1, My_Top_Button^.Get_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Body^.Set_Up( Data, Index );
       { Add the slide bar to the slider }
        My_Result := My_Slider^.Add_Sub_Element( My_Body );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make menu bar.

    As previously defined.

***************************************)

    Function Make_Menu_Bar( Width: Word ): Element_Type_Pointer;
      Const
        Title = 'Make_Menu_Bar';
      Var
        My_Bar: Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
       { Create the element }
        My_Result := 0;
        My_Bar := Internal_Create_Element( Width, Bar_Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Bar = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Element error', My_Result );
             {$EndIf}
              Make_Menu_Bar := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Menu_Bar := My_Bar;
        My_Result := My_Bar^.Set_Colors( Images8.Light_Gray, Images8.White, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make bar button.

    As previously defined.

***************************************)

    Function Make_Bar_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                              My_Action: Button_Procedure_Type ): Bar_Button_Element_Type_Pointer;
      Const
        Title = 'Make_Bar_Button';
      Var
        Test_Action: Pointer absolute My_Action;
        My_New_Button: Bar_Button_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := ( Character_Width * Length( My_Text ) );
        If Height = 0
          then
            Height := Text_Height;
       { Make the element }
        My_Result := 0;
        My_New_Button := Internal_Create_Bar_Button_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_New_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Bar_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Bar_Button_Element error', My_Result );
             {$EndIf}
              Make_Bar_Button := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Bar_Button := My_New_Button;
       { Set the colors and text }
        My_Result := My_New_Button^.Set_Colors( Images8.Light_Gray, Images8.White, My_Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        If My_Text <> ''
          then
            My_New_Button^.Set_Text( Succ( ( Width - ( Length( My_Text ) * 8 ) ) div 2 ), 2, My_Text, Images8.Gray );
        My_Result := My_New_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
              Exit;
            End;
        If Test_Action <> Nil
          then
            My_New_Button^.Set_Action( My_Action );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make drop down menu button.

    As previously defined.

***************************************)

    Function Make_Drop_Down_Menu_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                                         My_Action: Button_Procedure_Type ): Bar_Button_Element_Type_Pointer;
      Const
        Title = 'Make_Drop_Down_Menu_Button';
      Var
        Test_Action: Pointer absolute My_Action;
        My_New_Button: Bar_Button_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Varify parameters }
        If Width = 0
          then
            Width := ( Character_Width * Length( My_Text ) );
        If Height = 0
          then
            Height := Text_Height;
       { Make the element }
        My_Result := 0;
        My_New_Button := Internal_Create_Bar_Button_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_New_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Bar_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Bar_Button_Element error', My_Result );
             {$EndIf}
              Make_Drop_Down_Menu_Button := Nil;
              Exit;
            End;
       { Set return value }
        Make_Drop_Down_Menu_Button := My_New_Button;
       { Set the colors and text }
        My_Result := My_New_Button^.Set_Colors( Images8.Light_Gray, Images8.White, My_Bitmap );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        If My_Text <> ''
          then
            My_New_Button^.Set_Text( 2, 2, My_Text, Images8.Gray );
        My_Result := My_New_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
              Exit;
            End;
        If Test_Action <> Nil
          then
            My_New_Button^.Set_Action( My_Action );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get element number.

    As previously defined.

***************************************)

    Function Get_Element_Number( Var Element: Element_Type ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Element_Number starting' );
       {$EndIf}
        Get_Element_Number := Element.Element_Number;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Element_Number finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make drop down menu.

    As previously defined.

***************************************)

    Function Make_Drop_Down_Menu( Width, Height: Word ): Element_Type_Pointer;
      Const
        Title = 'Make_Drop_Down_Menu';
      Var
        My_Menu: Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Make the element }
        My_Result := 0;
        My_Menu := Internal_Create_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Menu = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Element error', My_Result );
             {$EndIf}
              Make_Drop_Down_Menu := Nil;
              Exit;
            End;
       { Set the return code }
        Make_Drop_Down_Menu := My_Menu;
        My_Result := My_Menu^.Set_Colors( Images8.Light_Gray, Images8.White, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ', exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make color box.

    As previously defined.

***************************************)

    Function Make_Color_Box( Width, Height: Word; Var My_Red, My_Blue, My_Green: Word ): Element_Type_Pointer;
      Const
        Title = 'Make_Color_Box';
      Var
        My_Box: Color_Box_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Create the element }
        My_Result := 0;
        My_Box := Internal_Create_Color_Box( Width, Height, My_Result );
        If ( My_Result = 0 ) and ( My_Box <> Nil )
          then
            My_Box^.SetUp( My_Red, My_Blue, My_Green )
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Create_Color_Box error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Color_Box error', My_Result );
             {$EndIf}
            End;
       { Set the return value }
        Make_Color_Box := My_Box;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Get from the top of the box menu.

    As previously defined.

*************************************************)

    Function Get_Top_Box_Menu( Var Menu: Box_Menu_Type ): String;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Top_Box_Menu starting' );
       {$EndIf}
        Get_Top_Box_Menu := Menu.List.Get_Top;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Top_Box_Menu finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Get the last selection of the box menu.

    As previously defined.

*************************************************)

    Function Get_Last_Box_Menu( Var Menu: Box_Menu_Type ): String;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Last_Box_Menu starting' );
       {$EndIf}
        Get_Last_Box_Menu := Menu.List.Get_Last;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Last_Box_Menu finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Get from the bottom of the box menu.

    As previously defined.

*************************************************)

    Function Get_Bottom_Box_Menu( Var Menu: Box_Menu_Type ): String;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Bottom_Box_Menu starting' );
       {$EndIf}
        Get_Bottom_Box_Menu := Menu.List.Get_Bottom;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Bottom_Box_Menu finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove bottom box menu.

    As previously defined.

***************************************)

    Procedure Remove_Bottom_Box_Menu( Var Menu: Box_Menu_Type );
      Const
        Title = 'Remove_Bottom_Box_Menu';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Menu.List.Remove_Choice_Bottom
          then
            Dec( Menu.Total )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Menu.List.Remove_Choice_Bottom failure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Menu.List.Remove_Choice_Bottom error', Out_Of_Range );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove top box menu.

    As previously defined.

***************************************)

    Procedure Remove_Top_Box_Menu( Var Menu: Box_Menu_Type );
      Const
        Title = 'Remove_Top_Box_Menu';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Menu.List.Remove_Choice_Top
          then
            Dec( Menu.Total )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Menu.List.Remove_Choice_Top failure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Menu.List.Remove_Choice_Top error', Out_Of_Range );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Insert bottom box menu.

    As previously defined.

***************************************)

    Function Insert_Bottom_Box_Menu( Var Menu: Box_Menu_Type; New_String: String; New_Code: Word ): Boolean;
      Const
        Title = 'Insert_Bottom_Box_Menu';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Okay := Menu.List.Insert_Choice_Bottom( New_String, New_Code );
        If Okay
          then
            Inc( Menu.Total )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Menu.List.Insert_Choice_Bottom failure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Menu.List.Insert_Choice_Bottom error', Out_Of_Memory );
             {$EndIf}
            End;
       { Set the return value }
        Insert_Bottom_Box_Menu := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Insert top box menu.

    As previously defined.

***************************************)

    Function Insert_Top_Box_Menu( Var Menu: Box_Menu_Type; New_String: String; New_Code: Word ): Boolean;
      Const
        Title = 'Insert_Top_Box_Menu';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Okay := Menu.List.Insert_Choice_Top( New_String, New_Code );
        If Okay
          then
            Inc( Menu.Total )
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Menu.List.Insert_Choice_Top failure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Menu.List.Insert_Choice_Top error', Out_Of_Memory );
             {$EndIf}
            End;
       { Set the return value }
        Insert_Top_Box_Menu := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize box menu.

    As previously defined.

***************************************)

    Procedure Initialize_Box_Menu( Var Menu: Box_Menu_Type );
      Const
        Title = 'Initialize_Box_Menu';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initalize base element }
        My_Result := 0;
        Menu.List.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ' error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initalize new elements }
        Menu.Total := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dispose box menu.

    As previously defined.

***************************************)

    Procedure Dispose_Box_Menu( Var Menu: Box_Menu_Type );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dispose_Box_Menu starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Menu.List.Destroy;
        My_Result := Menu.List.Get_Error_Code;
       {$Else}
        My_Result := 0;
        Menu.List.Destroy( My_Result );
       {$EndIf}
        Menu.Total := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Dispose_Box_Menu finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make menu box.

    As previously defined.

***************************************)

    Function Make_Menu_Box( Width, Height: Word; Vertical_Scroll_Bar, Horizontal_Scroll_Bar: Boolean;
                            Var Menu: Box_Menu_Type ): Element_Type_Pointer;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Menu_Box starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Make the element }
        My_Result := 0;
        Make_Menu_Box := Internal_Create_Menu_Box( Width, Height, Vertical_Scroll_Bar,
                                                   Horizontal_Scroll_Bar, Menu, My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Make_Menu_Box finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Alter memory mode.

    As previously defined.

***************************************)

    Procedure Alter_Memory_Mode( Save_Memory: Boolean );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Alter_Memory_Mode starting' );
       {$EndIf}
        Low_Memory := Save_Memory;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Alter_Memory_Mode finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set draw style.

    As previously defined.

***************************************)

    Function Set_Draw_Style( Var Element: Element_Type; Style: Byte ): Integer_Type;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Draw_Style starting' );
       {$EndIf}
       { Change the draw style }
        Case Style of
          Draw_Bitmap:
            My_Result := Element.Set_Draw_Style( Draw_Textured );
          Draw_Single_Color:
            My_Result := Element.Set_Draw_Style( Draw_Solid );
          Draw_Varied_Vertical:
            My_Result := Element.Set_Draw_Style( Draw_Dithered_Vertical );
          Draw_Varied_Horizontal:
            My_Result := Element.Set_Draw_Style( Draw_Dithered_Horizontal );
          else
            My_Result := Out_Of_Range;
        End; {case}
       { Set the return code }
        Set_Draw_Style := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Draw_Style finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make vertical progress bar.

    As previously defined.

***************************************)

    Function Make_Vertical_Progress_Bar( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                         Var Data: Word; Stop_On_Full: Boolean ): Element_Type_Pointer;
      Const
        Title = 'Make_Vertical_Progress_Bar';
      Var
        My_Slider: Slide_Bar_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Make element }
        My_Result := 0;
        My_Slider := Internal_Create_Slide_Bar_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Slider = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
              Make_Vertical_Progress_Bar := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Vertical_Progress_Bar := My_Slider;
       { Set the bar colors }
        My_Result := My_Slider^.Set_Colors( Foreground_Color, Background_Color, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Slider^.Set_Up( Data, 0 );
        My_Slider^.Stop_On_Full := Stop_On_Full;
        My_Slider^.Flags := My_Slider^.Flags + [ Always_Redraw ];
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make horizontal progress bar.

    As previously defined.

***************************************)

    Function Make_Horizontal_Progress_Bar( Width, Height: Word; Foreground_Color, Background_Color: Byte;
                                           Var Data: Word; Stop_On_Full: Boolean ): Element_Type_Pointer;
      Const
        Title = 'Make_Horizontal_Progress_Bar';
      Var
        My_Slider: Slide_Bar_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify parameters }
        If Width = 0
          then
            Width := Button_Width;
        If Height = 0
          then
            Height := Text_Height;
       { Make element }
        My_Result := 0;
        My_Slider := Internal_Create_Slide_Bar_Element( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_Slider = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Slide_Bar_Element error', My_Result );
             {$EndIf}
              Make_Horizontal_Progress_Bar := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Horizontal_Progress_Bar := My_Slider;
       { Set the colors }
        My_Result := My_Slider^.Set_Colors( Background_Color, Foreground_Color, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Slider^.Set_Up( Data, 0 );
        My_Slider^.Stop_On_Full := Stop_On_Full;
        My_Slider^.Flags := My_Slider^.Flags + [ Always_Redraw ];
        My_Slider^.Which_Way := Horizontal;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make String edit box.

    As previously defined.

***************************************)

    Function Make_String_Edit_Box( Width, Height: Word; Var Data: String; Allow_Selection: Boolean ): Element_Type_Pointer;
      Const
        Title = 'Make_String_Edit_Box';
      Var
        Edit_Box: Text_Edit_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Make_String_Edit_Box := Nil;
       { Check parameters }
        If Width = 0
          then
            Width := ( Character_Width * Length( Data ) );
        If Height = 0
          then
            Height := Text_Height;
       { Allocate memory }
        Edit_Box := Nil;
        Memory_Lock;
        New( Edit_Box );
        Memory_Unlock;
       { Check memory allocation }
        If Edit_Box <> Nil
          then
            Begin
             { Set the return value }
              Make_String_Edit_Box := Edit_Box;
              My_Result := 0;
             { Start the new element }
              Edit_Box^.Start( Width, Height, My_Result );
              If My_Result = 0
                then
                  Begin
                   { Set up element }
                    My_Result := Edit_Box^.Set_Colors( Images8.Cyan, Images8.Blue, Nil );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    Edit_Box^.Set_Text( 2, 2, Data, Images8.Black );
                    Edit_Box^.Set_Selection( Allow_Selection );
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make toggle button.

    As previously defined.

***************************************)

    Function Make_Toggle_Button( Width, Height: Word; My_Text: String; My_Bitmap: Pointer;
                                 Var Toggle_Variable: Boolean ): Toggle_Element_Type_Pointer;
      Const
        Title = 'Make_Toggle_Button';
      Var
        My_Button: Toggle_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Make_Toggle_Button := Nil;
       { Check the parameters }
        If Width = 0
          then
            Width := ( Character_Width * Succ( Length( My_Text ) + Length( Toggle_Default_True ) ) );
        If Height = 0
          then
            Height := Text_Height;
       { Allocate memory }
        My_Button := Nil;
        Memory_Lock;
        New( My_Button );
        Memory_Unlock;
       { Check allocation }
        If My_Button <> Nil
          then
            Begin
             { Set the return value }
              Make_Toggle_Button := My_Button;
             { Start the new element }
              My_Result := 0;
              My_Button^.Start( Width, Height, My_Result );
              If My_Result = 0
                then
                  Begin
                   { Set up the new element }
                    My_Result := My_Button^.Set_Colors( Images8.Cyan, Images8.Cyan, My_Bitmap );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    If My_Text <> ''
                      then
                        My_Button^.Set_Text( 30, 2, My_Text, Images8.Black );
                    My_Button^.Toggle := @Toggle_Variable;
                    My_Result := My_Button^.Make_Selectable;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Make_Selectable error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Text box.

    As previously defined.

***************************************)

    Function Make_Text_Box( Width, Height: Word; Data: String; Text_Color: Byte ): Element_Type_Pointer;
      Var
        Text_Box: Text_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Text_Box starting' );
       {$EndIf}
       { Set default return code }
        Make_Text_Box := Nil;
       { Check parameters }
        If Width = 0
          then
            Width := ( Character_Width * Length( Data ) );
        If Height = 0
          then
            Height := Text_Height;
       { Allocate memory }
        Text_Box := Nil;
        Memory_Lock;
        New( Text_Box );
        Memory_Unlock;
       { Check memory allocation }
        If Text_Box <> Nil
          then
            Begin
             { Set the return code }
              Make_Text_Box := Text_Box;
             { Initialize new element }
              My_Result := 0;
              Text_Box^.Start( Width, Height, My_Result );
              If My_Result = 0
                then
                  Begin
                   { Set up element }
                    My_Result := Text_Box^.Set_Colors( Images8.Light_Grey, Images8.Green, Nil );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, 'Make_Text_Box exiting, Set_Colors error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgSys8.Make_Text_Box: Set_Colors error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                    Text_Box^.Set_Text( 1, 1, Data, Text_Color );
                  End;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Make_Text_Box finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make real edit box.

    As previously defined.

***************************************)

    Function Make_Real_Edit_Box( Width, Height: Word; Var Number: Extended; Allow_Selection: Boolean ): Element_Type_Pointer;
      Const
        Title = 'Make_Real_Edit_Box';
      Var
        Edit_Box: Real_Edit_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Make_Real_Edit_Box := Nil;
       { Check for valid parameters }
        If Width = 0
          then
            Width := ( Character_Width * 3 );
        If Height = 0
          then
            Height := Text_Height;
       { Allocate memory }
        Edit_Box := Nil;
        Memory_Lock;
        New( Edit_Box );
        Memory_Unlock;
       { Check allocation }
        If Edit_Box <> Nil
          then
            Begin
             { Set the return value }
              Make_Real_Edit_Box := Edit_Box;
             { Start the element }
              My_Result := 0;
              Edit_Box^.Start( Width, Height, My_Result );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up element }
              My_Result := Edit_Box^.Set_Colors( Images8.Light_Green, Images8.Blue, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error ', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Edit_Box^.Set_Number( 2, 2, Number, Black );
              Edit_Box^.Set_Selection( Allow_Selection );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make Integer Edit box.

    As previously defined.

***************************************)

    Function Make_Integer_Edit_Box( Width, Height: Word; Var Number: LongInt;
                                    Allow_Selection: Boolean ): Element_Type_Pointer;
      Const
        Title = 'Make_Integer_Edit_Box';
      Var
        Edit_Box: Integer_Edit_Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Make_Integer_Edit_Box := Nil;
       { Test for valid parmeters }
        If Width = 0
          then
            Width := ( Character_Width * 3 );
        If Height = 0
          then
            Height := Text_Height;
       { Allocate memory }
        Edit_Box := Nil;
        Memory_Lock;
        New( Edit_Box );
        Memory_Unlock;
       { Check allocation }
        If Edit_Box <> Nil
          then
            Begin
             { Set the return value }
              Make_Integer_Edit_Box := Edit_Box;
             { Initialize the new element }
              My_Result := 0;
              Edit_Box^.Start( Width, Height, My_Result );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Start error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Set up the new element }
              My_Result := Edit_Box^.Set_Colors( Images8.Light_Green, Images8.Blue, Nil );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              Edit_Box^.Set_Number( 2, 2, Number, Black );
              Edit_Box^.Set_Selection( Allow_Selection );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make color change button.

    As previously defined.

***************************************)

    Function Make_Color_Change_Button( Width, Height: Word; My_Text: String; Var My_Red,
                                       My_Blue, My_Green: Word ): Button_Element_Type_Pointer;
      Const
        Title = 'Make_Color_Change_Button';
      Var
        My_New_Button: Color_Change_Button_Type_Pointer;
        Where,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        If Width = 0
          then
            Width := ( Character_Width * Length( My_Text ) );
        If Height = 0
          then
            Height := Text_Height;
       { Create button }
        My_Result := 0;
        My_New_Button := Internal_Create_Color_Change_Button( Width, Height, My_Result );
        If ( My_Result <> 0 ) or ( My_New_Button = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Create_Button_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Internal_Create_Button_Element error', My_Result );
             {$EndIf}
              Make_Color_Change_Button := Nil;
              Exit;
            End;
       { Set the return value }
        Make_Color_Change_Button := My_New_Button;
       { Set up button }
        My_Result := My_New_Button^.Set_Colors( Images8.Light_Gray, Images8.White, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Exit;
            End;
        If My_Text <> ''
          then
            Begin
              Where := Width - ( Length( My_Text ) * 8 );
              If Where < 0
                then
                  Where := 0;
              Where := Succ( Where div 2 );
              My_New_Button^.Set_Text( Where, 2, My_Text, Images8.Gray );
            End;
        My_Result := My_New_Button^.Make_Selectable;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Make_Selectable error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.' + Title + ': Make_Selectable error', My_Result );
             {$EndIf}
            End;
        My_New_Button^.Set_Pointers( @My_Red, @My_Blue, @My_Green );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dispose resources

    As previously defined.

***************************************)

    Procedure Dispose_Resources( Var My_Object );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dispose_Resources starting' );
       {$EndIf}
        Internal_Dispose_Resources( My_Object );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dispose_Resources finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure returns system unit
    resources.

***************************************)

    Procedure Uninitialize; Far;
      Var
        My_Result: Integer_Type;
      Begin
       { Restore the old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfNDef SpeedPascal}
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'DlgSys8.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { Close the unit clipboard }
       {$IfDef FreePascal}
        My_Clipboard.Finish;
        My_Result := My_Clipboard.Get_Error_Code;
       {$Else}
        My_Result := 0;
        My_Clipboard.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: My_Clipboard.Finish/Uninitialize error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgSys8.Uninitialize: My_Clipboard.Finish error/Uninitialize' , My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'DlgSys8.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure allocate and
    initializes unit system resources.

***************************************)

    Procedure Initialize;
      Var
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize variables }
        My_Error_Code := 0;
       { Initialize unit variables }
        Default_Slide_Bar_Value := 0;
        Position_Default.Vertical := 0;
        Position_Default.Horizontal := 0;
        Position_Default.Supervisor := Nil;
       { Set up the clipboard for use }
        My_Clipboard.Initialize( My_Error_Code );
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: My_Clipboard.Initialize error ', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'DlgSys8.Initialize: My_Clipboard.Initialize error', My_Error_Code );
             {$EndIf}
              RunError( My_Error_Code );
            End;
       { Initialize the clipboard }
        My_Clipboard.Data := '';
       { Set up the exit routine }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'DlgSys8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'DlgSys8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DlgSys8 started' );
   {$EndIf}
  End.


