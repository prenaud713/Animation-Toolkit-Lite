(*****************************************************************************

  My Dialog 8-bit
    Unit version 2.40

  This unit is designed to creat Dialog boxes with the PPToolkit Dialog
    system.

  How it works:
    Various portable standard dialog types are defined here to make it easy
      to use them.

  Features:
    Presents a file opening dialog that allows user to browse the file system.

  Limitations:
    None

  Warning!
    None

  Versions
    1.00 - Original version derived from MyDialog.
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to use Trace unit and other enhancements.
    1.30 - Updated code for Delphi and Windows64.
    2.00 - Updated code for progress dialog box and string edit.
    2.10 - Updated code for better Choose color dialog.
    2.20 - Updated code to export My_?_Action routines.
    2.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.30 - Updated code for Linux.
    2.31 - Updated code for larger Show_Progress dialog box.
    2.32 - Updated code with duel progress bar dialog box.
    2.33 - Updated code for updated DlgCore.
    2.34 - Updated code for tracing.
    2.35 - Minor updates for speed.
    2.40 - Minor alterations for scroll wheel support.

  Authors:
    Paul Renaud - 2024, 2016-2022, 2003-1999.

  Dedication:
    To the memory of my Grandfather Armand.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6.0+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
  more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit MyDlg8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlays }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Const
     { This switch, when set to true, will force the files with the
       .Bak extension to be excluded from the file list. }
      Exclude_BackUps: Boolean = False;

     { This switch, when set to true, gives the user the opportunity
       to switch to another disk drive on the system. }
      Allow_Drive_Switch: Boolean = True;

    Var
     { This flag is set to true if the Pick_File routine worked,
       otherwise it will be set to false. }
      Pick_Okay: Boolean;

(***************************************

  Function:  Confirm decision.

    This function creates a dialog box
    on the screen that displays a
    question and returns the decision of
    that question.

***************************************)

    Function Confirm_Decision( Window_Title, Decision: String ): Boolean;

(***************************************

  Function:  Choose color.

    This function allows the user a
    dialog box in which he/she can alter
    the given color values as the
    results are shown.  It returned true
    if color chosen, otherwise false.

***************************************)

    Function Choose_Color( Var Current_Red, Current_Blue, Current_Green: Byte ): Boolean;

(***************************************

  Function:  Show information.

    This procedure pops up a dialog box
    in which the given string is
    displayed.

***************************************)

    Procedure Show_Information( Window_Title, Info: String );

(***************************************

  Function:  Ask question.

    This function displays a dialog box
    in which a question is asked and the
    result is returned as true or false.

***************************************)

    Function Ask_Question( Window_Title, Question: String ): Boolean;

(***************************************

  Procedure:  Choose file.

    This procedure displays a choice box
    containing the files from which the
    user can make a choice.

***************************************)

    Procedure Choose_File( Window_Title, Filter, Path: String; Var Final_Result: String );

(***************************************

  Procedure:  Show progress.

    This procedure displays a progress
    box.

***************************************)

    Procedure Show_Progress( Window_Title, Info: String; Var Progress_Amount: Word; Cancel_Button, Stop_On_Full: Boolean );

(***************************************

  Procedure:  Show progress 2.

    This procedure displays a duel bar
    progress box.

***************************************)

    Procedure Show_Progress2( Window_Title, Info: String; Var Total_Progress,
                              Partual_Progress: Word; Cancel_Button, Stop_On_Full: Boolean );

(***************************************

  Procedure:  Edit string.

    This procedure displays a string
    that can be edited.

***************************************)

    Procedure Edit_String( Window_Title: String; Var My_String: String );

(***************************************

  Procedure:  My okay action.

    This override procedure returns the
    finish code when the okay button is
    selected.

***************************************)

    Procedure My_Okay_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );

(***************************************

  Procedure:  My cancel action.

    This override procedure returns the
    cancel code when the cancel button
    is selected.

***************************************)

    Procedure My_Cancel_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional debugging code }
    {$UnDef Debug}
    {$Define noDebug}

   { This switch generates tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { Disable debug code for certain environments }
    {$IfDef VirtualPascal}
     {$UnDef Debug}  { Has memory leaks }
    {$EndIf}
    {$IfDef SpeedPascal}
     {$UnDef Debug}
    {$EndIf}
    {$IfDef WindowsAll}
     {$UnDef Debug}  { Windows memory routines unreliable }
    {$EndIf}

    Uses
      DlgCore,
      DlgSys8,
      Drives,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Images8,
     {$IfDef TurboPascal}
      Dos,
     {$Else}
     {$IfDef WindowsAll}
      SimDOS,
     {$IfDef VirtualPascal}
      SysUtils,
     {$EndIf} {VP}
     {$Else}
     {$IfDef SpeedPascal}
      DOS,
     {$Else}
      DOS,
      SysUtils,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$EndIf} {TP}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock,
      MiscBase,
      StrngUtl;

    Const
     { Define these constants to mimic other compilers }
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      Hidden = FAHidden;
      SysFile = FASysFile;
      Archive = FAArchive;
      VolumnID = 0;
      ReadOnly = FAReadOnly;
      Directory = FADirectory;
     {$EndIf} {VP}
     {$EndIf} {OS/2}

     { Exclusions holds the files it won't offer as a choice. }
      Exclusions = VolumeID or Hidden;

     { This constant holds the type of files to include }
      Look_For = ( ReadOnly or Hidden or SysFile or Archive or Directory ) and ( not Exclusions );

     { This defines the text to be include to represented the root choice }
      Root_Constant = '< root >    ';

     { This defines the text to be included to represent the drives choice }
      Drive_Constant = '< drives >';

     { This is defined diffently for different operating systems }
     {$IfDef Linux}
      Path_Seperator = '/';
     {$Else}
      Path_Seperator = '\';
     {$EndIf}

    Type
     { This is returned by Directory to determine what the selection was. }
      Directory_Type = ( D_Root, D_File, D_Branch, D_Drives, D_Drive );

     { Defines a structure used to search the disk directories }
     {$IfDef OS2}
     {$IfDef VirtualPascal}
      SearchRec = TSearchRec;
     {$Else}
     {$IfDef FreePascal}
      SearchRec = TSearchRec;
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {OS/2}

     { Defines an object holding the colors }
      Color_Object = Record
                       Red,
                       Blue,
                       Green: Word;
                     End;
     { Define a pointer to the color object }
      Color_Object_Pointer = ^Color_Object;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  My okay action.

    As previously defined.

***************************************)

    Procedure My_Okay_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Okay_Action starting' );
       {$EndIf}
        Event_Code := Event_Finished;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Okay_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  My cancel action.

    As previously defined.

***************************************)

    Procedure My_Cancel_Action( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Cancel_Action starting' );
       {$EndIf}
        Event_Code := Event_Abandon;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'My_Cancel_Action finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Choose color.

    As previously defined.

***************************************)

    Function Choose_Color( Var Current_Red, Current_Blue, Current_Green: Byte ): Boolean;
      Const
        Title = 'Choose_Color';
        Dialog_Width = 100;
        Dialog_Height = 150;
      Var
        Colors_Pointer: Color_Object_Pointer;
        My_Box,
        Color_Box,
        Red_Slider,
        Blue_Slider,
        Green_Slider: Element_Type_Pointer;
        My_Button: Button_Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
       {$IfDef Debug}
        Start_Memory,
        Finish_Memory,
       {$EndIf}
        Element_Number: LongInt;

     (* This sub-procedure disposes of all the elements *)
      Procedure Dispose_All;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dispose_All starting' );
         {$EndIf}
          If My_Box <> Nil
            then
              Begin
                Dispose_Resources( My_Box );
                My_Box := Nil;
              End;
          If Colors_Pointer <> Nil
            then
              Begin
                Memory_Lock;
                Dispose( Colors_Pointer );
                MEmory_Unlock;
                Colors_Pointer := Nil;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + '.Dispose_All finished' );
         {$EndIf}
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        New_X := 0;
        New_Y := 0;
        My_Result := 0;
        Event_Code := 0;
        Element_Number := 0;
        My_Box := Nil;
        Color_Box := Nil;
        Red_Slider := Nil;
        Blue_Slider := Nil;
        Green_Slider := Nil;
        My_Button := Nil;
        Colors_Pointer := Nil;
        Choose_Color := False;
       {$IfDef Debug}
        Start_Memory := MemAvail;
        Finish_Memory := 0;
       {$EndIf}
       { Make the dialog box }
        My_Box := Make_Dialog_Box( Dialog_Width, Dialog_Height, 'Choose Color' );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Error My_Box is nil' );
             {$EndIf}
              {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ', Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Calculate the center of screen for the dialog box }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Allocate memory for the sliders }
        If BlockAvail >= SizeOf( Color_Object )
          then
            Begin
              Memory_Lock;
              New( Colors_Pointer );
              Memory_Unlock;
            End;
        If Colors_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Colors_Pointer allocation error!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Initialize the slider memory }
        With Colors_Pointer^ do
          Begin
            Red := Current_Red shl 8;
            Blue := Current_Blue shl 8;
            Green := Current_Green shl 8;
           { Make the color box that reflects the result color }
            Color_Box := Make_Color_Box( 80, 10, Red, Blue, Green );
          End;
        If Color_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Make_Color_Box allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ', Make_Color_Box allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := Color_Box^.Set_Position( 10, 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Color_Box );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make the Red slider }
        Red_Slider := Make_Vertical_Slider( 10, 50, Images8.Red, Images8.Light_Red, Colors_Pointer^.Red, 1 shl 8 );
        If Red_Slider = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Red_Slider is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := Red_Slider^.Set_Position( 10, 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Red_Slider );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make the Blue slider }
        Blue_Slider := Make_Vertical_Slider( 10, 50, Images8.Blue, Images8.Light_Blue, Colors_Pointer^.Blue, 1 shl 8 );
        If Blue_Slider = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Blue_Slider is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := Blue_Slider^.Set_Position( 45, 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Blue_Slider );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make the Green slider }
        Green_Slider := Make_Vertical_Slider( 10, 50, Images8.Green, Images8.Light_Green, Colors_Pointer^.Green, 1 shl 8 );
        If Green_Slider = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Green_Slider is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := Green_Slider^.Set_Position( 80, 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Green_Slider );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Red button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Red button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Red, Red, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 10, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make an Orange button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Orange button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Orange, Orange, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 20, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Yellow button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Yellow button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Yellow, Yellow, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 30, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Green button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Green button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Green, Green, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 40, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Blue button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Blue button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Blue, Blue, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 50, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Violet button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Violet button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Violet, Violet, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 60, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Black button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting,  Black button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Black, Black, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 70, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a White button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, White button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( White, White, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 80, Dialog_Height - 50 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a light Red button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light Red button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Red, Light_Red, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 10, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Cyan button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Cyan button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Cyan, Cyan, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 20, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Light Cyan button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light Cyan button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Cyan, Light_Cyan, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 30, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Light Green button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light Green button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Green, Light_Green, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 40, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Light Blue button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light Blue button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Blue, Light_Blue, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 50, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Light magenta button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light Magenta button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Magenta, Light_Magenta, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 60, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Dark Grey button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Dark Grey button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Dark_Grey, Dark_Grey, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 70, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make a Light Grey button }
        With Colors_Pointer^ do
          My_Button := Make_Color_Change_Button( 10, 10, ' ', Red, Blue, Green );
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Light_Grey button creation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Colors( Light_Grey, Light_Grey, Nil );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Colors error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Colors error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( 80, Dialog_Height - 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Make the finish button }
        My_Button := Make_Button( 0, 0, ' Okay ', Nil,
                                 {$IfDef FreePascal}
                                  @My_Okay_Action );
                                 {$Else}
                                  My_Okay_Action );
                                 {$EndIf}
        If My_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Okay_Button is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Button^.Set_Position( ( Dialog_Width - My_Button^.Get_Width ) div 2, Dialog_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_All;
              Exit;
            End;
       { Show the dialog box }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Determine the result }
        If Event_Code = Event_Finished
          then
            With Colors_Pointer^ do
              Begin
                Current_Red := Hi( Red );
                Current_Blue := Hi( Blue );
                Current_Green := Hi( Green );
                Choose_Color := True;
              End;
       { Dispose of the resources }
        Dispose_All;
       {$IfDef Debug}
        Finish_Memory := MemAvail;
        If Start_Memory <> Finish_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory check error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MyDlg8.' + Title + ': Memory check error', Memory_Check_Error );
             {$EndIf}
              RunError( Memory_Check_Error );
            End;
       {$EndIf} {Debug}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Confirm decision.

    As previously defined.

***************************************)

    Function Confirm_Decision( Window_Title, Decision: String ): Boolean;
      Const
        Title = 'Confirm_Decision';
      Var
        My_Box: Dialog_Type_Pointer;
        Okay_Button,
        Cancel_Button: Button_Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Dialog_Width,
       {$IfDef Debug}
        Start_Memory,
        Finish_Memory,
       {$EndIf}
        Element_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize_Variables }
        New_X := 0;
        New_Y := 0;
        My_Result := 0;
        Dialog_Width := 0;
        Element_Number := 0;
        My_Box := Nil;
        Okay_Button := Nil;
        Cancel_Button := Nil;
        Confirm_Decision := False;
       {$IfDef Debug}
        Start_Memory := MemAvail;
        Finish_Memory := 0;
       {$EndIf}
       { Calculate the dialog width }
        If Length( Window_Title ) > Length( Decision )
          then
            Dialog_Width := ( 8 * Length( Window_Title ) ) + 20
          else
            Dialog_Width := ( 8 * Length( Decision ) ) + 20;
       { Preset the results }
        Event_Code := Event_None;
       { Make the dialog box }
        My_Box := Make_Dialog_Box( Dialog_Width, 70, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Set up the box location }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set up the text }
        My_Box^.Set_Text( 10, 23, Decision, Images8.Green );
       { Make the okay button }
        Okay_Button := Make_Button( 40, 11, 'Okay', Nil,
                                   {$IfDef FreePascal}
                                    @My_Okay_Action );
                                   {$Else}
                                    My_Okay_Action );
                                   {$EndIf}
        If Okay_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Okay_Button is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := Okay_Button^.Set_Position( 10, My_Box^.Get_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Okay_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the cancel button }
        Cancel_Button := Make_Button( 60, 11, 'Cancel', Nil,
                                     {$IfDef FreePascal}
                                      @My_Cancel_Action );
                                     {$Else}
                                      My_Cancel_Action );
                                     {$EndIf}
        If Cancel_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Cancel_Button is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := Cancel_Button^.Set_Position( My_Box^.Get_Width - Cancel_Button^.Get_Width - 10, My_Box^.Get_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Cancel_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Show the dialog }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Clean up }
        Dispose_Resources( My_Box );
       { Set the return value }
        Confirm_Decision := Event_Code = Event_Finished;
       {$IfDef Debug}
        Finish_Memory := MemAvail;
        If Start_Memory <> Finish_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory check error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MyDlg8.' + Title + ': Memory check error', Memory_Check_Error );
             {$EndIf}
              RunError( Memory_Check_Error );
            End;
       {$EndIf} {Debug}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Show information.

    As previously defined.

***************************************)

    Procedure Show_Information( Window_Title, Info: String );
      Const
        Title = 'Show_Information';
      Var
        My_Box: Dialog_Type_Pointer;
        Okay_Button: Button_Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Dialog_Width,
       {$IfDef Debug}
        Start_Memory,
        Finish_Memory,
       {$EndIf}
        Element_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        New_X := 0;
        New_Y := 0;
        My_Result := 0;
        Event_Code := 0;
        Dialog_Width := 0;
        Element_Number := 0;
        My_Box := Nil;
        Okay_Button := Nil;
       {$IfDef Debug}
        Start_Memory := MemAvail;
        Finish_Memory := 0;
       {$EndIf}
       { Calculate the dialog width }
        If Length( Window_Title ) > Length( Info )
          then
            Dialog_Width := ( 8 * Length( Window_Title ) ) + 20
          else
            Dialog_Width := ( 8 * Length( Info ) ) + 20;
       { Make the dialog box }
        My_Box := Make_Dialog_Box( Dialog_Width, 70, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
             {$EndIf}
             { We can't show information normally, let's display the info in a dialog box }
             {$IfDef ErrorDialog}
              Error_Dialog( Info + ' ' + Window_Title, 1 );
             {$EndIf}
              Exit;
            End;
       { Set up the box location }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result  );
             {$EndIf}
              Exit;
            End;
        My_Box^.Set_Text( 10, 23, Info, Images8.Green );
       { Make the okay button }
        Okay_Button := Make_Button( My_Box^.Get_Width - 20, 10, 'Okay', Nil,
                                   {$IfDef FreePascal}
                                    @My_Okay_Action );
                                   {$Else}
                                    My_Okay_Action );
                                   {$EndIf}
        If Okay_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Okay_Button is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( Info + ' ' + Window_Title, 1 );
             {$EndIf}
              Exit;
            End;
        My_Result := Okay_Button^.Set_Position( 10, My_Box^.Get_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result  );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Okay_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result  );
             {$EndIf}
              Exit;
            End;
       { Show the box }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Clean up }
        Dispose_Resources( My_Box );
       {$IfDef Debug}
        Finish_Memory := MemAvail;
        If Start_Memory <> Finish_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory check error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MyDlg8.' + Title + ' Memory check error', Memory_Check_Error );
             {$EndIf}
              RunError( Memory_Check_Error );
            End;
       {$EndIf} {Debug}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Ask question.

    As previously defined.

***************************************)

    Function Ask_Question( Window_Title, Question: String ): Boolean;
      Const
        Title = 'Ask_Question';
      Var
        My_Box: Dialog_Type_Pointer;
        No_Button,
        Yes_Button: Button_Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Dialog_Width,
       {$IfDef Debug}
        Start_Memory,
        Finish_Memory,
       {$EndIf}
        Element_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        New_X := 0;
        New_Y := 0;
        My_Result := 0;
        Event_Code := 0;
        Dialog_Width := 0;
        Element_Number := 0;
        My_Box := Nil;
        No_Button := Nil;
        Yes_Button := Nil;
       {$IfDef Debug}
        Start_Memory := MemAvail;
        Finish_Memory := 0;
       {$EndIf}
       { Calculate the dialog width }
        If Length( Window_Title ) > Length( Question )
          then
            Dialog_Width := ( 8 * Length( Window_Title ) ) + 20
          else
            Dialog_Width := ( 8 * Length( Question ) ) + 20;
       { Preset the results }
        Event_Code := Event_None;
        Ask_Question := False;
       { Make the dialog box }
        My_Box := Make_Dialog_Box( Dialog_Width, 70, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ' exiting, Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Set up the box location }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set up the text }
        My_Box^.Set_Text( 10, 23, Question, Images8.Green );
       { Make the yes button }
        Yes_Button := Make_Button( 40, 11, 'Yes', Nil,
                                  {$IfDef FreePascal}
                                   @My_Okay_Action );
                                  {$Else}
                                   My_Okay_Action );
                                  {$EndIf}
        If Yes_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Yes_Button is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := Yes_Button^.Set_Position( 10, My_Box^.Get_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Yes_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the no button }
        No_Button := Make_Button( 40, 11, 'No', Nil,
                                 {$IfDef FreePascal}
                                  @My_Cancel_Action );
                                 {$Else}
                                  My_Cancel_Action );
                                 {$EndIf}
        If No_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No_Button is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ' exiting, Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := No_Button^.Set_Position( My_Box^.Get_Width - No_Button^.Get_Width - 10, My_Box^.Get_Height - 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( No_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Show the dialog }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Clean up }
        Dispose_Resources( My_Box );
       { Set the return value }
        Ask_Question := Event_Code = Event_Finished;
       {$IfDef Debug}
        Finish_Memory := MemAvail;
        If Start_Memory <> Finish_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory check error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MyDlg8.' + Title + ': Memory check error', Memory_Check_Error );
             {$EndIf}
              RunError( Memory_Check_Error );
            End;
       {$EndIf} {Debug}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert.

    This procedure converts the
    information in Information into a
    readable format for the menu.

***************************************)

    Procedure Convert( Var Information: SearchRec; Var Final_Result: String );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Data_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert starting' );
       {$EndIf}
        With Information do
          Begin
            If Name = '..'
              then
                Data_String := Root_Constant
              else
                Data_String := Name;
            Final_Result := Data_String;
           {$IfDef WindowsAll}
            If ( Attr and SimDos.Directory ) <> 0
           {$Else}
            If ( Attr and Dos.Directory ) <> 0
           {$EndIf}
              then
                Final_Result := Final_Result + ' [DIR]';
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Convert finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Valid name?

    This function takes the data and
    returns true if the name is valid
    for making up the directory list.

***************************************)

    Function Valid_Name( Data, Filter: String ): Boolean;
      Const
        Okay_Characters = [ 'A'..'Z', 'a'..'z', '0'..'9', ' ', '-', '_', '!' ];
      Var
        My_Position,
        Result_Position: Word_Type;
        Short_String: String;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Valid_Name starting with ' + Data );
       {$EndIf}
       { Initialize Variables }
        My_Position := 0;
        Result_Position := 0;
        Short_String := '';
       { Check for extention }
        Okay := Data <> '.';
       { Remove temporary files }
        If Okay
          then
            Okay := Pos( '.$$$', Data ) = 0;
       { Remove backup files }
        If Okay and Exclude_BackUps
          then
            Okay := Pos( '.BAK', Data ) = 0;
        If ( Filter <> '' ) and Okay
          then
            Begin
              Repeat
                Okay := True;
               { Get the filter }
                My_Position := Pos( ',', Filter );
                If My_Position > 0
                  then
                    Begin
                      Short_String := Copy( Filter, 1, Pred( My_Position ) );
                      Delete( Filter, 1, My_Position );
                    End
                  else
                    Filter := '';
               { Eliminate spaces in the filter }
                My_Position := Pos( ' ', Short_String );
                While My_Position > 0 do
                  Begin
                    Delete( Short_String, My_Position, 1 );
                    My_Position := Pos( ' ', Short_String );
                  End;
               { For each part of the filter, look for valid name }
                My_Position := 1;
                Result_Position := 1;
               {$IfDef Trace}
                TWriteLn( Trace_File, 'Checking ' + Data + ' against ' + Short_String );
               {$EndIf}
                While ( My_Position <= Length( Short_String ) ) and ( Result_Position <= Length( Data ) ) and Okay do
                  Begin
                    Case UpCase( Short_String[ My_Position ] ) of
                      '*':
                        While ( Result_Position <= Length( Data ) ) and ( Data[ Result_Position ] in Okay_Characters ) do
                          Inc( Result_Position );
                      '?':
                        If ( Result_Position <= Length( Data ) ) and ( Data[ Result_Position ] in Okay_Characters )
                          then
                            Inc( Result_Position );
                      '0' .. '9',
                      'A' .. 'Z',
                      '-', '_', '!':
                        Begin
                          Okay := UpCase( Data[ Result_Position ] ) = UpCase( Short_String[ My_Position ] );
                          Inc( Result_Position );
                        End;
                    End; {case}
                    While ( Result_Position <= Length( Data ) ) and ( Data[ Result_Position ] = '.' ) do
                      Inc( Result_Position );
                    Inc( My_Position );
                  End;
              Until Okay or ( Filter = '' );
            End;
       { Set the return value }
        Valid_Name := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'Valid_Name finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill file menu.

    This function fills the menu with
    the list of files and subdirectories
    in the directory.  It returns false
    if it fails.

***************************************)

    Function Fill_File_Menu( Var Menu: Box_Menu_Type; Current_Path, Filter: String ): Boolean;
      Const
        Title = 'Fill_File_Menu';
      Var
        My_Error_Code: Integer_Type;
        Point,
        Attribute: Word_Type;
        Information: SearchRec;
        My_Result,
        Search_Path: String;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        My_Error_Code := 0;
        FillChar( Information, SizeOf( Information ), #0 );
        My_Result := '';
        Search_Path := '';
        Okay := True;
        Point := 1;
        Filter := Filter + ',';
        Attribute := Look_For;
        If Allow_Drive_Switch and ( Length( Current_Path ) < 4 )
          then
            Begin
             { Insert drive values at top }
              Okay := Insert_Top_Box_Menu( Menu, Drive_Constant, Point );
             {$IfDef Trace}
              TWriteLnBoolean( Trace_File, Title + ': Insert_Top_Box_Menu result is', Okay );
             {$EndIf}
              Inc( Point );
            End;
        Search_Path := Current_Path + '*.*';
       { Get the first object from the directory }
       {$IfDef Linux}
        Dos.FindFirst( Search_Path, Attribute, Information );
        My_Error_Code := Dos.DosError;
       {$Else}
       {$IfDef MSDOS}
        FindFirst( Search_Path, Attribute, Information );
        My_Error_Code := DosError;
       {$Else}
       {$IfDef WindowsAll}
        SimDOS.FindFirst( Search_Path, Attribute, Information );
        My_Error_Code := SimDOS.DosError;
       {$Else}
        My_Error_Code := FindFirst( Search_Path, Attribute, Information );
       {$EndIf} {Win}
       {$EndIf} {DOS}
       {$EndIf} {Lnx}
        While ( My_Error_Code = 0 ) and Okay do
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Checking for valid name ' + Information.Name );
           {$EndIf}
            { Put the value into the menu }
            If Valid_Name( Information.Name, Filter )
              then
                Begin
                  Convert( Information, My_Result );
                  Okay := Insert_Bottom_Box_Menu( Menu, My_Result, Point );
                 {$IfDef Trace}
                  TWriteLnBoolean( Trace_File, Title + ': Insert_Bottom_Box_Menu for ' + My_Result + ' is', Okay );
                 {$EndIf}
                  Inc( Point );
                End;
           { Get the next directory object from the system }
           {$IfDef Linux}
            Dos.FindNext( Information );
            My_Error_Code := Dos.DosError;
           {$Else}
           {$IfDef MSDOS}
            FindNext( Information );
            My_Error_Code := DosError;
           {$Else}
           {$IfDef WindowsAll}
            SimDOS.FindNext( Information );
            My_Error_Code := SimDOS.DosError;
           {$Else}
            My_Error_Code := FindNext( Information );
           {$EndIf} {Win}
           {$EndIf} {DOS}
           {$EndIf} {Lnx}
          End;
       { Close the directory }
       {$IfDef Linux}
        Dos.FindClose( Information );
       {$Else}
       {$IfNDef MSDOS}
       {$IfDef WindowsAll}
        SimDos.FindClose( Information );
       {$Else}
        FindClose( Information );
       {$EndIf} {Win}
       {$EndIf} {DOS}
       {$EndIf} {Lnx}
       { Set the return value }
        Fill_File_Menu := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Fill drive menu.

    This function fills the menu with
    the list of drives on the system.
    It returns false if it fails.

***************************************)

    Function Fill_Drive_Menu( Var Menu: Box_Menu_Type ): Boolean;
      Const
        Title = 'Fill_Drive_Menu';
      Var
        System_Drives: Drive_Set_Type;
        Point: Word;
        Character: Char;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        Okay := True;
        Point := 1;
       { Get a list of available drives }
        Check_System_Drives( System_Drives );
        For Character := 'A' to 'Z' do
          If Character in System_Drives
            then
              Begin
               { Insert the drive into the menu }
                If Insert_Bottom_Box_Menu( Menu, Character + ':' + Path_Seperator, Point )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Added ' + Character + ' to drive menu' );
                     {$EndIf}
                    End
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Insert_Bottom_Box_Menu error' );
                     {$EndIf}
                    End;
                Inc( Point );
              End;
       { Set the return value }
        Fill_Drive_Menu := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Strip.

    This procedure strips the trailing
    characters of the string until the
    last character is the directory
    switching character.

***************************************)

    Procedure Strip( Var Data: String );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        Data_Length: Byte absolute Data;
        String_Length: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Strip starting with ' + Data );
       {$EndIf}
{
        If Data_Length > 3
          then
            Repeat
              Dec( Data_Length );
            Until ( Data[ Data_Length ] = Path_Seperator ) or ( Data_Length = 3 );
}
        String_Length := Length( Data );
        If String_Length > 3
          then
            Repeat
              Data := Copy( Data, 1, Pred( String_Length ) );
              Dec( String_Length );
            Until ( Data[ String_Length ] = Path_Seperator ) or ( String_Length = 3 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Strip finished with ' + Data );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get choice.

    This function gets the name of the
    file or branch from the menu.  It
    destroys part of the menu as it
    searches for the name.

***************************************)

    Function Get_Choice( Var Menu: Box_Menu_Type; Where: Byte ): String;
      Var
        Data: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Choice starting' );
       {$EndIf}
        Data := '';
        While Where > 0 do
          Begin
            Data := Get_Top_Box_Menu( Menu );
            Remove_Top_Box_Menu( Menu );
            Dec( Where );
          End;
        Get_Choice := Copy( Data, 1, 12 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Choice finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Directory Name.

    This function returns the part of
    the directory structure that the
    name is.

***************************************)

    Function Directory_Name( Var Data: String ): Directory_Type;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Directory_Name starting' );
       {$EndIf}
        If Data = Drive_Constant
          then
            Directory_Name := D_Drives
          else
            If Pos( '[', Data ) = 0
              then
                If ( Length( Data ) < 4 ) and ( Pos( ':', Data ) <> 0 )
                  then
                    Directory_Name := D_Drive
                  else
                    Directory_Name := D_File
              else
                If Pos( '<', Data ) = 0
                  then
                    Directory_Name := D_Branch
                  else
                    Directory_Name := D_Root;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Directory_Name finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Pick drive internal.

    This function allows the user to
    pick a drive from a given choice of
    drives from the system.

***************************************)

    Function Pick_Drive_Internal( Var Path: String ): Boolean;
      Var
        My_Result: Word;
        Box_Menu: Box_Menu_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Pick_Drive_Internal starting' );
       {$EndIf}
        Okay := True;
        My_Result := 0;
        Initialize_Box_Menu( Box_Menu );
        Pick_Okay := Fill_Drive_Menu( Box_Menu );
        If Pick_Okay
          then
            Begin
{              Offer_Box_Menu( Box_Menu, My_Result ); }
{              Okay := Menu.Command = Enter_Key; }
              If Okay
                then
                  Path := Get_Choice( Box_Menu, My_Result )
            End;
       { Clean up }
        Dispose_Box_Menu( Box_Menu );
       { Set the return value }
        Pick_Drive_Internal := Pick_Okay and Okay;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Pick_Drive_Internal finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Choose file.

    As previously defined.

***************************************)

    Procedure Choose_File( Window_Title, Filter, Path: String; Var Final_Result: String );
      Const
        Title = 'Choose_File';
       {$IfDef Linux}
        Directory_Path_Identifier = '//';
       {$Else}
        Directory_Path_Identifier = '\\';
       {$EndIF} {Lnx}
      Var
        My_Box: Dialog_Type_Pointer;
        Open_Button: Button_Element_Type_Pointer;
        Cancel_Button: Button_Element_Type_Pointer;
        Menu_Element: Element_Type_Pointer;
        Temp,
        New_X,
        New_Y,
        X_Size,
        Y_Size,
        My_Result,
        Event_Code,
       {$IfDef Debug}
        Start_Memory,
        Finish_Memory,
       {$EndIf}
        Event_Number: LongInt;
        Directory_Menu: Box_Menu_Type;
        File_Name,
        Directory_Path: String;
        Hold: Word_Type;
        Done,
        Show_Drives: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize Variables }
        My_Result := 0;
        Event_Number := 0;
        My_Box := Nil;
        Open_Button := Nil;
        Cancel_Button := Nil;
        Menu_Element := Nil;
        FillChar( Directory_Menu, SizeOf( Directory_Menu ), #0 );
        File_Name := '';
        Show_Drives := False;
       {$IfDef Debug}
        Start_Memory := MemAvail;
        Finish_Memory := 0;
       {$EndIf}
        Event_Code := Event_None;
        Final_Result := '';
        Done := False;
       { Set up the box size }
        X_Size := 200;
        Y_Size := 100;
       {$IfNDef MSDOS}
        If Maximum_X > 300
          then
            X_Size := Maximum_X div 2;
        If Maximum_Y > 200
          then
            Y_Size := Maximum_Y div 2;
       {$EndIf} {DOS}
        Directory_Path := FExpand( Path ) + Path_Seperator;
       { Note that some compilers don't put the ending limiter }
        Hold := Pos( Directory_Path_Identifier, Directory_Path );
        While Hold <> 0 do
          Begin
            Delete( Directory_Path, Hold, 1 );
            Hold := Pos( Directory_Path_Identifier, Directory_Path );
          End;
        Repeat
         { Make main dialog box }
          My_Box := Make_Dialog_Box( X_Size, Y_Size, Window_Title );
          If My_Box = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
               {$EndIf}
                Exit;
              End;
         { Set dialog position }
          Temp := Maximum_X;
          New_X := ( Temp - My_Box^.Get_Width ) div 2;
          Temp := Maximum_Y;
          New_Y := ( Temp - My_Box^.Get_Height ) div 2;
          My_Result := My_Box^.Set_Position( New_X, New_Y );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
               {$EndIf}
                Dispose_Resources( My_Box );
               {$IfDef ErrorDialog}
                Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
               {$EndIf}
                Exit;
              End;
         { Make the open button }
          Open_Button := Make_Button( 50, 11, 'Open', Nil,
                                     {$IfDef FreePascal}
                                      @My_Okay_Action );
                                     {$Else}
                                      My_Okay_Action );
                                     {$EndIf}
          If Open_Button = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Open_Button is nil' );
               {$EndIf}
                Dispose_Resources( My_Box );
               {$IfDef ErrorDialog}
                Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
               {$EndIf}
                Exit;
              End
            else
              Begin
                My_Result := Open_Button^.Set_Position( 10, My_Box^.Get_Height - 20 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                My_Result := My_Box^.Add_Sub_Element( Open_Button );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
              End;
         { Make the cancel button }
          Cancel_Button := Make_Button( 60, 11, 'Cancel', Nil,
                                       {$IfDef FreePascal}
                                        @My_Cancel_Action );
                                       {$Else}
                                        My_Cancel_Action );
                                       {$EndIf}
          If Cancel_Button = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Cancel_Button is nil' );
               {$EndIf}
                Dispose_Resources( My_Box );
               {$IfDef ErrorDialog}
                Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
               {$EndIf}
                Exit;
              End
            else
              Begin
                My_Result := Cancel_Button^.Set_Position( My_Box^.Get_Width - Cancel_Button^.Get_Width - 10,
                                                          My_Box^.Get_Height - 20 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                My_Result := My_Box^.Add_Sub_Element( Cancel_Button );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
              End;
         { Build the directory menu }
          Initialize_Box_Menu( Directory_Menu );
         { Determine if at the drive menu or at the file menu }
          If Show_Drives
            then
              Begin
                If not Fill_Drive_Menu( Directory_Menu )
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ' exiting, Fill_Drive_Menu error' );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                      Dispose_Box_Menu( Directory_Menu );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ' exiting, Fill_Drive_Menu error', Out_Of_Memory );
                     {$EndIf}
                      Exit;
                    End;
              End
            else
              If not Fill_File_Menu( Directory_Menu, Directory_Path, Filter )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, Fill_File_Menu error' );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                    Dispose_Box_Menu( Directory_Menu );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ' exiting, Fill_Drive_Menu error', Out_Of_Memory );
                   {$EndIf}
                    Exit;
                  End;
         { Make the directory box in the dialog }
          Menu_Element := Make_Menu_Box( My_Box^.Get_Width - 20, My_Box^.Get_Height - 40, True, True, Directory_Menu );
          If Menu_Element = Nil
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Menu_Element is nil' );
               {$EndIf}
                Dispose_Resources( My_Box );
                Dispose_Box_Menu( Directory_Menu );
               {$IfDef ErrorDialog}
                Error_Dialog( 'MyDlg8.' + Title + ' exiting, Memory allocation error', Out_Of_Memory );
               {$EndIf}
                Exit;
              End
            else
              Begin
                My_Result := Menu_Element^.Set_Position( 10, 15 );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
                My_Result := My_Box^.Add_Sub_Element( Menu_Element );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Dispose_Resources( My_Box );
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
              End;
         { Allow the dialog box to take doubleclicks }
          My_Box^.Accept_Doubleclicks;
         { Display the dialog box }
          My_Box^.Show( Event_Code, Event_Number, My_Result, Nil, True );
         { Process the results }
          If Event_Code = Event_Finished
            then
              Begin
                File_Name := Get_Last_Box_Menu( Directory_Menu );
                Case Directory_Name( File_Name ) of
                  D_Root: { Choice was to go down a level }
                    Strip( Directory_Path );
                  D_Branch: { Choice was to go up a level }
                    Begin
                      File_Name := Copy( File_Name, 1, Pos( ' [DIR]', File_Name ) );
                      Remove_Trailing_Spaces( File_Name );
                      Directory_Path := Directory_Path + File_Name + Path_Seperator;
                    End;
                  D_File: { A file was chosen }
                    Begin
                      Done := True;
                      Directory_Path := Directory_Path + File_Name;
                    End;
                  D_Drives: { Choice was to switch to drive menu }
                    Show_Drives := True;
                  D_Drive: { Choice was a new drive }
                    Begin
                      Directory_Path := File_Name;
                      Show_Drives := False;
                    End;
                End; {case}
              End;
         { Clean up }
          Dispose_Box_Menu( Directory_Menu );
          Dispose_Resources( My_Box );
        Until Done or ( Event_Code = Event_Abandon );
       { Okay, I don't understand why Virtual Pascal does this, but here we must remove the extra blanks }
       {$IfDef VirtualPascal}
        My_Result := Pos( ' ' + Path_Seperator, Directory_Path );
        While My_Result <> 0 do
          Begin
            Delete( Directory_Path, My_Result, 1 );
            My_Result := Pos( ' ' + Path_Seperator, Directory_Path );
          End;
       {$EndIf}
        If Done
          then
            Final_Result := Directory_Path;
       {$IfDef Debug}
        Finish_Memory := MemAvail;
        If Start_Memory <> Finish_Memory
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory check error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MyDlg8.' + Title + ': Memory check error', Memory_Check_Error );
             {$EndIf}
              RunError( Memory_Check_Error );
            End;
       {$EndIf} {Debug}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished, result is ' + Final_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Show Progress.

    As previously defined.

***************************************)

    Procedure Show_Progress( Window_Title, Info: String; Var Progress_Amount: Word; Cancel_Button, Stop_On_Full: Boolean );
      Const
        Title = 'Show_Progress';
      Var
        My_Box,
        My_Progress_Bar,
        My_Cancel_Button: Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Element_Number: LongInt;
        Box_Width: Word_Type;
        Title_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Event_Code := 0;
        Element_Number := 0;
       { Get the length of the title }
        Title_Length := Length( Window_Title );
       { Calculate a box width }
        Box_Width := Title_Length * 10;
        If Box_Width > 300
          then
            Box_Width := 300;
       { Make main dialog box }
        My_Box := Make_Dialog_Box( Box_Width, 60, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ' exiting, Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Set dialog box position to center of screen }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the progress bar here }
        My_Progress_Bar := Make_Horizontal_Progress_Bar( Box_Width - 20, 11, Green, White, Progress_Amount, Stop_On_Full );
        If My_Progress_Bar = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Progress_Bar is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Progress_Bar^.Set_Position( 10, 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Progress_Bar );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make a cancel button if requested }
        If Cancel_Button
          then
            Begin
              My_Cancel_Button := Make_Button( 60, 11, 'Cancel', Nil,
                                              {$IfDef FreePascal}
                                               @My_Cancel_Action );
                                              {$Else}
                                               My_Cancel_Action );
                                              {$EndIf}
              If My_Cancel_Button = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, My_Cancel_Button is nil' );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
                   {$EndIf}
                    Exit;
                  End;
              New_X := ( My_Box^.Get_Width - My_Cancel_Button^.Get_Width ) div 2;
              New_Y := My_Box^.Get_Height - 20;
              My_Result := My_Cancel_Button^.Set_Position( New_X, New_Y );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              My_Result := My_Box^.Add_Sub_Element( My_Cancel_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
            End;
       { Show the progress dialog }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Dispose of the resources }
        Dispose_Resources( My_Box );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Show Progress 2.

    As previously defined.

***************************************)

    Procedure Show_Progress2( Window_Title, Info: String; Var Total_Progress,
                              Partual_Progress: Word; Cancel_Button, Stop_On_Full: Boolean );
      Const
        Title = 'Show_Progress2';
      Var
        My_Box,
        My_Progress_Bar,
        My_Cancel_Button: Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Element_Number: LongInt;
        Box_Width: Word_Type;
        Title_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Event_Code := 0;
        Element_Number := 0;
       { Get the length of the title }
        Title_Length := Length( Window_Title );
       { Calculate a box width }
        Box_Width := Title_Length * 10;
        If Box_Width > 300
          then
            Box_Width := 300;
       { Make main dialog box }
        My_Box := Make_Dialog_Box( Box_Width, 80, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Box is nil' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Set dialog box position to center of screen }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the total progress bar here }
        My_Progress_Bar := Make_Horizontal_Progress_Bar( Box_Width - 20, 11, Green, White, Total_Progress, Stop_On_Full );
        If My_Progress_Bar = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Progress_Bar is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Progress_Bar^.Set_Position( 10, 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Progress_Bar );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the partial progress bar here }
        My_Progress_Bar := Make_Horizontal_Progress_Bar( Box_Width - 20, 11, Light_Green, White, Partual_Progress, False );
        If My_Progress_Bar = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, My_Progress_Bar is nil' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Progress_Bar^.Set_Position( 10, 40 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( My_Progress_Bar );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make a cancel button if requested }
        If Cancel_Button
          then
            Begin
              My_Cancel_Button := Make_Button( 0, 0, ' Cancel ', Nil,
                                              {$IfDef FreePascal}
                                               @My_Cancel_Action );
                                              {$Else}
                                               My_Cancel_Action );
                                              {$EndIf}
              If My_Cancel_Button = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, My_Cancel_Button is nil' );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
                   {$EndIf}
                    Exit;
                  End;
              New_X := ( My_Box^.Get_Width - My_Cancel_Button^.Get_Width ) div 2;
              New_Y := My_Box^.Get_Height - 20;
              My_Result := My_Cancel_Button^.Set_Position( New_X, New_Y );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
              My_Result := My_Box^.Add_Sub_Element( My_Cancel_Button );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Dispose_Resources( My_Box );
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
            End;
       { Show the dialog }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Clean up }
        Dispose_Resources( My_Box );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Edit string.

    As previously defined.

***************************************)

    Procedure Edit_String( Window_Title: String; Var My_String: String );
      Const
        Title = 'Edit_String';
      Var
        My_Box,
        Edit_Box,
        Done_Button: Element_Type_Pointer;
        Hold,
        New_X,
        New_Y,
        My_Result,
        Event_Code,
        Element_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Make dialog box }
        My_Box := Make_Dialog_Box( 150, 60, Window_Title );
        If My_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Dialog allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Make done button }
        Done_Button := Make_Button( 40, 10, 'Done', Nil,
                                   {$IfDef FreePascal}
                                    @My_Okay_Action );
                                   {$Else}
                                    My_Okay_Action );
                                   {$EndIf}
        If Done_Button = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Button allocation error' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Put done button in dialog box }
        New_X := ( My_Box^.Get_Width - Done_Button^.Get_Width ) div 2;
        New_Y := My_Box^.Get_Height - 20;
        My_Result := Done_Button^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Done_Button );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Make the string edit box }
        Edit_Box := Make_String_Edit_Box( 120, 12, My_String, True );
        If Edit_Box = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Make_String_Edit_Box error' );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Make_String_Edit_Box error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
       { Put the edit box in the dialog box }
        New_X := ( My_Box^.Get_Width - Edit_Box^.Get_Width ) div 2;
        My_Result := Edit_Box^.Set_Position( New_X, 20 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := My_Box^.Add_Sub_Element( Edit_Box );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Add_Sub_Element error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Add_Sub_Element error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set dialog box position to center of screen }
        Hold := Maximum_X;
        New_X := ( Hold - My_Box^.Get_Width ) div 2;
        Hold := Maximum_Y;
        New_Y := ( Hold - My_Box^.Get_Height ) div 2;
        My_Result := My_Box^.Set_Position( New_X, New_Y );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Set_Position error', My_Result );
             {$EndIf}
              Dispose_Resources( My_Box );
             {$IfDef ErrorDialog}
              Error_Dialog( 'MyDlg8.' + Title + ': Set_Position error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Show the dialog box }
        My_Box^.Show( Event_Code, Element_Number, My_Result, Nil, True );
       { Dispose of the resources }
        Dispose_Resources( My_Box );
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
   {$IfDef Trace}
    TSetup( Trace_File, 'MyDlg8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MyDlg8 initialized' );
   {$EndIf}
  End.


