(*****************************************************************************

  Dialog System Core 8
    Unit version 1.70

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
    Currently requires in-depth knowledge in order to use it effectively.
    Currently does not support animated textures.

  Warnings:
    This unit is very complex and has little support for tracing error
      conditions across the unit controls.

  Versions
    1.00 - Original version seperated from Dialog system.
    1.10 - Updated code to support Free Pascal compiler.
    1.20  - Updated code to use Trace unit and other enhancements.
    1.21 - Updated code for Delphi and Windows64.
    1.22 - Updated code to support additional Task element.
    1.30 - Updated code to allow for rejecting doubleclick.
    1.31 - Updated code to fix elusive Multi-thread memory allocation problem.
    1.40 - Updated code to add joystick support.
    1.50 - Updated code for Linux.
    1.51 - Updated code for consolidation.
    1.60 - Updated code to use updated DlgCore.
    1.61 - Updated code for tracing.
    1.62 - Minor changes that reduce code size.
    1.63 - Adjustment for speed.
    1.70 - Alterations for scroll wheel support.

  Authors:
    Paul Renaud - 2016-2024, 2003, 2002, 2000, 1999, 1993, 1989.

  Dedication:
    To the memory of St. Jude.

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

Unit DlgCore8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,N+,F+}  { Set up unit for overlays & Numeric co-processor }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Uses
      DlgCore,
      MiscBase,
      PointSys;

(***************************************

  This constant alters the operation so
  that the elements of a dialog box are
  allocated and deallocated only during
  the actual rendering of the element
  itself.  This saves memory usage at
  the expense of speed.

***************************************)

    Const
      Low_Memory: Boolean = False;

(***************************************

  This alters the time used in detection
  of double clicks.  It can be adjusted
  if necessary.

***************************************)

      Double_Click_Speed: Real_Type = 0.5;

(***************************************

  These types are used internally by the
  dialog system.  They are defined here
  for use by outside resources to expand
  and alter the dialog system.

***************************************)

    Type
      Element_Type_Pointer = ^Element_Type;
      Element_Type = Object( ECore_Type )
                       Image,
                       Texture: Pointer;
                       Parent,
                       Sub_Elements,
                       Next_Selector,
                       Sibling_Elements,
                       Previous_Selector: Element_Type_Pointer;
                       Identity,
                       Element_Number: LongInt;
                       Color1,
                       Color2: Byte;
                       Constructor Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
                      {$IfDef FreePascal}
                       Destructor Finish; virtual;
                      {$Else}
                       Destructor Finish( Var My_Result: Integer_Type ); virtual;
                      {$EndIf}
                       Function  Add_Sibling_Element( New_Sibling_Element: Element_Type_Pointer ): Integer_Type;
                       Function  Add_Sub_Element( New_Sub_Element: Element_Type_Pointer ): Integer_Type;
                       Function  Build: Integer_Type;
                       Function  Button_Up_Arrow: LongInt; virtual;
                       Function  Button_Down_Arrow: LongInt; virtual;
                       Function  Button_Left_Arrow: LongInt; virtual;
                       Function  Button_Right_Arrow: LongInt; virtual;
                       Function  Button_Page_Up: LongInt; virtual;
                       Function  Button_Page_Down: LongInt; virtual;
                       Function  Button_Page_Left: LongInt; virtual;
                       Function  Button_Page_Right: LongInt; virtual;
                       Function  Button_Scroll_Up: LongInt; virtual;
                       Function  Button_Scroll_Down: LongInt; virtual;
                       Function  Button_Scroll_Left: LongInt; virtual;
                       Function  Button_Scroll_Right: LongInt; virtual;
                       Function  Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                              Var Event_Code, Acting_Element, My_Result: LongInt;
                                              Extra: Pointer ): Boolean; virtual;
                       Procedure Clear_Selections; Virtual;
                       Function  Initialize_Selector_List: Integer_Type;
                       Function  Inside( Pointer_X, Pointer_Y: LongInt; Var Data: Pointer_Data_Type;
                                         Var Action_Taken: Boolean; Var Event_Code, Acting_Element,
                                         My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                       Procedure Internal_Display; virtual;
                       Procedure Internal_Draw; virtual;
                       Procedure Internal_Draw_Border( Use_Color1, Use_Color2: Byte );
                       Procedure Internal_Force_Rebuild_Path;
                       Function  Internal_Get_String: String; virtual;
                       Procedure Internal_Hide; virtual;
                       Procedure Internal_Reset_Rebuild_Path; virtual;
                       Function  Rebuild: Integer_Type;
                       Function  Set_Colors( New_Color1, New_Color2: Byte; New_Texture: Pointer ): Integer_Type;
                       Procedure Show( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer; Keep: Boolean );
                      Private
                       Function  Clear_Action( Clear_Siblings: Boolean ): Boolean;
                       Procedure Internal_Clear_Selections;
                       Function  Internal_Initialize_Selector_List( Var My_Last_Selector: Element_Type_Pointer ): Integer_Type;
                       Procedure Solid_Draw;
                       Procedure Task_Tree( Var Event_Code, Acting_Element: LongInt );
                       Procedure Textured_Draw;
                     End;

     { This defines the hidden element type }
      Hidden_Element_Type_Pointer = ^Hidden_Element_Type;
      Hidden_Element_Type = Object( Element_Type )
                              Value: Word;
                              Constructor Start( New_Width, New_Height, New_Value: Word; Var My_Result: Integer_Type );
                              Function  Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                                My_Result: LongInt; Extra: Pointer ): Boolean; virtual;
                              Procedure Internal_Draw; virtual;
                            End;

(***************************************

  Procedure:  Internal Dispose resources.

    This procedure will dispose of all
    the elements and sub-elements of the
    given object.  After this routine is
    called, the entire object and it's
    sub-objects will be invalid.

***************************************)

    Procedure Internal_Dispose_Resources( Var My_Object );

{----------------------------------------------------------------------------}

  Implementation

   { This switch allows the compiler to generate additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional code for debugging }
    {$Define ErrorDialog}

   { This switch generates additional joystick code }
    {$UnDef JoyStick}
    {$Define noJoyStick}

   { Turn off joystick processing for DOS as it slows things too much }
    {$IfDef MSDOS}
     {$UnDef JoyStick}
    {$EndIf}

    Uses
      Cursor8,
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Images8,
      ImgCore8,
     {$IfDef JoyStick}
      JyStkInt,
     {$EndIf}
     {$IfDef Linux}
      LnXStart,
     {$EndIf}
      MemLock,
     {$IfDef OS2}
     {$IfNDef SpeedPascal}
      OS2Supp,
     {$EndIf} {SP}
     {$EndIf} {OS/2}
      PPTCrt,
     {$IfNDef MSDOS}
      ScrnBufC,
     {$EndIf}
     {$IfDef Trace}
      StrngUtl,
      Trace,
     {$EndIf}
      Time;

    Const
     { Used for internal error checking }
      My_Identity = 6863558;

     { These are defined for Joystick support }
      Select_Button = 2;
      Escape_Button = 3;

    Var
     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     { Holds the element number }
      New_Element: Element_Number_Type;

     { Holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

   { Set up to generate alterative code }
    {$IfDef VirtualPascal}
     {$Define UseDuplicate}
    {$Else}
     {$IfDef FreePascal}
      {$Define UseDuplicate}
     {$Else}
      {$IfDef Delphi}
       {$Define UseDuplicate}
      {$Else}
       {$UnDef UseDuplicate}
      {$EndIf} {D}
     {$EndIf} {FP}
    {$EndIf} {VP}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal dispose resources.

    As previously defined.

***************************************)

    Procedure Internal_Dispose_Resources( Var My_Object );
      Const
        Title = 'Internal_Dispose_Resources';
      Var
        My_Internal_Object: Element_Type_Pointer absolute My_Object;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If My_Internal_Object <> Nil
          then
            If My_Internal_Object^.Identity = My_Identity
              then
                Begin
                 {$IfDef FreePascal}
                  My_Internal_Object^.Finish;
                  My_Result := My_Internal_Object^.Get_Error_Code;
                 {$Else}
                  My_Internal_Object^.Finish( My_Result );
                 {$EndIf}
                  Memory_Lock;
                  Dispose( My_Internal_Object );
                  Memory_Unlock;
                  My_Internal_Object := Nil;
                End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Element type - Start

    This method starts and initializes
    the element type.  If the element is
    already defined, it releases it and
    restarts it.

***************************************)

    Constructor Element_Type.Start( New_Width, New_Height: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the base element }
        ECore_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, ECore_Type.Start error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': ECore_Type.Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the internal variables }
        Identity := My_Identity;
        Color1 := Images8.Clear;
        Color2 := Images8.Clear;
        Texture := Nil;
        Parent := Nil;
        Sub_Elements := Nil;
        Next_Selector := Nil;
        Previous_Selector := Nil;
        Sibling_Elements := Nil;
        Image := Nil;
       { Set the element number }
        Element_Number :=  New_Element.Get_New_Number;
        If Element_Number < 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Element number error' );
             {$EndIf}
              My_Result := Out_Of_Range;
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Element number error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Destructor:  Element type - Finish.

    This method releases the element and
    it's internal resources.

***************************************)

    Destructor Element_Type.Finish;
      Const
        Title = 'Element_Type.Finish';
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
        ECore_Type.Finish;
        My_Result := ECore_Type.Get_Error_Code;
       {$Else}
        ECore_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, ECore_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': ECore_Type.Finish error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Next dispose of all the internal elements }
        If Texture <> Nil
          then
            Image_Dispose( Texture );
        If Image <> Nil
          then
            Image_Dispose( Image );
        If Sub_Elements <> Nil
          then
            Internal_Dispose_Resources( Sub_Elements );
        If Sibling_Elements <> Nil
          then
            Internal_Dispose_Resources( Sibling_Elements );
        Dec( Identity, 3 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Solid draw.

    This method draws a solid object.

*************************************************)

    Procedure Element_Type.Solid_Draw;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Element_Type.Solid_Draw';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Pressed in Flags
          then
            Image_Fill( Image, Color2 )
          else
            Image_Fill( Image, Color1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Textured draw.

    This method draws a textured object.

*************************************************)

    Procedure Element_Type.Textured_Draw;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Element_Type.Textured_Draw';
      Var
        Filler: Filler_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Texture = Nil
          then
            Image_Fill( Image, Color1 )
          else
            Begin
             { Set up the filler }
              If not Fill_Start( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Fill_Start error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8. '+ Title + ': Fill_Start error', My_Result );
                   {$EndIf}
                    Exit;
                  End;
             { Fill the element }
              If Fill_Set_Bitmap( Filler, Texture )
                then
                  Image_Draw_Filled_Rectangle( Image, 1, 1, Width, Height, Filler )
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Fill_Set_Bitmap error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Fill_Set_Bitmap error', 1 );
                   {$EndIf}
                  End;
             { Dispose of the filler }
              If not Fill_Finish( Filler )
                then
                  Begin
                    My_Result := Filler.Get_Error_Code;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ':  Fill_Finish error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Fill_Finish error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Internal draw.

    This procedure draws or redraws the single
    element internally.

*************************************************)

    Procedure Element_Type.Internal_Draw;
      Const
        Title = 'Element_Type.Internal_Draw';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        If Image = Nil
          then
            Image := Image_Create( Width, Height );
        If Image <> Nil
          then
            Begin
              Case Draw_Style of
                Draw_Solid:
                  Solid_Draw;
                Draw_Textured:
                  Textured_Draw;
                Draw_Dithered_Vertical:
                  Begin
                    Image_Dither_Vertical( Image, Color1, Color2 );
                  End;
                Draw_Dithered_Horizontal:
                  Begin
                    Image_Dither_Horizontal( Image, Color1, Color2 );
                  End;
              End; {case}
              If Selected in Flags
                then
                  Image_Draw_Rectangle( Image, 2, 2, Pred( Width ), Pred( Pred( Height ) ), Images8.Cyan );
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Image_Create error' );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Build.

    This function constructs or draws
    the element and all it's internal
    elements together in one operation.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Element_Type.Build: Integer_Type;
      Const
        Title = 'Element_Type.Build';
      Var
        Hold: Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Hold := Nil;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Build := My_Result;
              Exit;
            End;
       { Take care of drawing current element }
        Internal_Draw;
       { Finally draw the sub-elements }
        If Sub_Elements <> Nil
          then
            Begin
              My_Result := Sub_Elements^.Build;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Build error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Build error', My_Result );
                   {$EndIf}
                    Build := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             { Lock the sub structure }
              My_Result := Sub_Elements^.Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Reserve_Fast error', My_Result );
                   {$EndIf}
                    Build := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
             { Draw the structure }
              Image_Put_Image( Image, Sub_Elements^.X, Sub_Elements^.Y, Sub_Elements^.Image );
              If Low_Memory and ( Sub_Elements^.Image <> Nil )
                then
                  Image_Dispose( Sub_Elements^.Image );
              Hold := Sub_Elements^.Sibling_Elements;
              While Hold <> Nil do
                Begin
                  My_Result := Hold^.Build;
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Build error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Build error', My_Result );
                       {$EndIf}
                        Build := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Lock the element structure }
                  My_Result := Hold^.Reserve_Fast;
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Reserve_Fast error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Reserve_Fast error', My_Result );
                       {$EndIf}
                        Build := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Draw the element structure }
                  Image_Put_Image( Image, Hold^.X, Hold^.Y, Hold^.Image );
                  If Low_Memory and ( Hold^.Image <> Nil )
                    then
                      Image_Dispose( Hold^.Image );
                 { Release the element structure }
                  My_Result := Hold^.Release_Fast;
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Release_Fast error', My_Result );
                       {$EndIf}
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Release_Fast error', My_Result );
                       {$EndIf}
                        Build := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                  Hold := Hold^.Sibling_Elements;
                End;
             { Release the sub structure }
              My_Result := Sub_Elements^.Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Release_Fast error', My_Result );
                   {$EndIf}
                    Build := My_Result;
                    My_Result := Release_Fast;
                    Exit;
                  End;
            End;
        Flags := Flags - [ Needs_Reconstruction ];
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Build := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Rebuild.

    This function constructs or draws
    the elements and it's parts that are
    flagged as needing to be redrawn.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Element_Type.Rebuild: Integer_Type;
      Const
        Title = 'Element_Type.Rebuild';
      Var
        Hold: Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Hold := Nil;
        My_Result := 0;
        If ( Needs_Reconstruction in Flags ) or ( Image = Nil ) or ( Always_Redraw in Flags )
          then
            Begin
             { Lock the structure }
              My_Result := Reserve_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
                   {$EndIf}
                    Rebuild := My_Result;
                    Exit;
                  End;
             { Take care of drawing current element }
              Internal_Draw;
             { Finally draw the sub-elements }
              If Sub_Elements <> Nil
                then
                  Begin
                    My_Result := Sub_Elements^.Rebuild;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Rebuild error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Rebuild error', My_Result );
                         {$EndIf}
                          Rebuild := My_Result;
                          My_Result := Release_Fast;
                          Exit;
                        End;
                   { Lock the sub structure }
                    My_Result := Sub_Elements^.Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Reserve_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Rebuild := My_Result;
                          My_Result := Release_Fast;
                          Exit;
                        End;
                   { Draw the sub structure }
                    Image_Put_Image( Image, Sub_Elements^.X, Sub_Elements^.Y, Sub_Elements^.Image );
                    If Low_Memory and ( Sub_Elements^.Image <> Nil )
                      then
                        Image_Dispose( Sub_Elements^.Image );
                    Hold := Sub_Elements^.Sibling_Elements;
                    While Hold <> Nil do
                      Begin
                        My_Result := Hold^.Rebuild;
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Rebuild error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Rebuild error', My_Result );
                             {$EndIf}
                              Rebuild := My_Result;
                              My_Result := Release_Fast;
                              My_Result := Sub_Elements^.Release_Fast;
                              Exit;
                            End;
                       { Lock the sub structure }
                        My_Result := Hold^.Reserve_Fast;
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Reserve_Fast error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Reserve_Fast error', My_Result );
                             {$EndIf}
                              Rebuild := My_Result;
                              My_Result := Release_Fast;
                              My_Result := Sub_Elements^.Release_Fast;
                              Exit;
                            End;
                       { Draw the sub structure }
                        Image_Put_Image( Image, Hold^.X, Hold^.Y, Hold^.Image );
                        If Low_Memory and ( Hold^.Image <> Nil )
                          then
                            Image_Dispose( Hold^.Image );
                       { Release the sub structure }
                        My_Result := Hold^.Release_Fast;
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ' exiting, Hold^.Release_Fast error', My_Result );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Error_Dialog( 'DlgCore8.' + Title + ': Hold^.Release_Fast error', My_Result );
                             {$EndIf}
                              Rebuild := My_Result;
                              My_Result := Sub_Elements^.Release_Fast;
                              My_Result := Release_Fast;
                              Exit;
                            End;
                        Hold := Hold^.Sibling_Elements;
                      End;
                   { Release the sub structure }
                    My_Result := Sub_Elements^.Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting, Sub_Elements^.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'DlgCore8.' + Title + ': Sub_Elements^.Release_Fast error', My_Result );
                         {$EndIf}
                          Rebuild := My_Result;
                          My_Result := Release_Fast;
                          Exit;
                        End;
                  End;
              Flags := Flags - [ Needs_Reconstruction ];
             { Release the structure }
              My_Result := Release_Fast;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
                   {$EndIf}
                  End;
            End;
       { Set the return code }
        Rebuild := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element type - Internal reset rebuilding path.

    This procedure sets the rebuilding flag on the current
    object and it's parents.

***********************************************************)

    Procedure Element_Type.Internal_Reset_Rebuild_Path;
      Const
        Title = 'Element_Type.Internal_Reset_Rebuild_Path';
      Var
        My_Pointer: Element_Type_Pointer;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Flags := Flags + [ Needs_Reconstruction ];
        My_Pointer := Parent;
        While My_Pointer <> Nil do
          Begin
            My_Pointer^.Flags := My_Pointer^.Flags + [ Needs_Reconstruction ];
            My_Pointer := My_Pointer^.Parent;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element type - Internal force rebuild path.

    This procedure sets the rebuilding flag for the current
    element and all of it's siblings and child elements.

***********************************************************)

    Procedure Element_Type.Internal_Force_Rebuild_Path;
      Const
        Title = 'Element_Type.Internal_Force_Rebuild_Path';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Flags := Flags + [ Needs_Reconstruction ];
        If Sibling_Elements <> Nil
          then
            Sibling_Elements^.Internal_Force_Rebuild_Path;
        If Sub_Elements <> Nil
          then
            Sub_Elements^.Internal_Force_Rebuild_Path;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Set colors.

    This function sets the colors or
    texture for the current element and
    set the rebuilding flag.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Element_Type.Set_Colors( New_Color1, New_Color2: Byte; New_Texture: Pointer ): Integer_Type;
      Const
        Title = 'Element_Type.Set_Colors';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Set_Colors := My_Result;
              Exit;
            End;
       { Set the colors }
        Color1 := New_Color1;
        Color2 := New_Color2;
        Texture := New_Texture;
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
              Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Set_Colors := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Function:  Element type - Internal get string.

    This function returns the currently defined
    string of the given element.  It's defined
    here only for descendent types as not all
    elements need strings.

*************************************************)

    Function Element_Type.Internal_Get_String: String;
      Const
        Title = 'Element_Type.Internal_Get_String';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Internal_Get_String := '';
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Function:  Element type - Add sibling element.

    This function adds a sibling element to the
    current element and checks to see if it's
    valid first.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Element_Type.Add_Sibling_Element( New_Sibling_Element: Element_Type_Pointer ): Integer_Type;
      Const
        Title = 'Element_Type.Add_Sibling_Element';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
       { Check parameters }
        If New_Sibling_Element = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Element pointer is nil' );
             {$EndIf}
              Add_Sibling_Element := Invalid_Pointer;
              Exit;
            End;
        If New_Sibling_Element^.Identity <> My_Identity
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting: Element identifer mismatched' );
             {$EndIf}
              Add_Sibling_Element := Invalid_Structure;
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Add_Sibling_Element := My_Result;
              Exit;
            End;
       { Add the sibling }
        If Sibling_Elements = Nil
          then
            Begin
              New_Sibling_Element^.Parent := Parent;
              Sibling_Elements := New_Sibling_Element;
            End
          else
            My_Result := Sibling_Elements^.Add_Sibling_Element( New_Sibling_Element );
       { Set the return code }
        Add_Sibling_Element := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Add_Sibling_Element := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Function:  Element type - Add sub element.

    This function adds a new child element to the
    element structure and sets the rebuild flag.
    It checks to see if the element's valid first.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Element_Type.Add_Sub_Element( New_Sub_Element: Element_Type_Pointer ): Integer_Type;
      Const
        Title = 'Element_Type.Add_Sub_Element';
      Var
         My_Result: Integer_Type;
       Begin
        {$IfDef Trace}
         TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
        {$EndIf}
        { Check parameters }
         If New_Sub_Element = Nil
           then
             Begin
              {$IfDef Trace}
               TWriteLn( Trace_File, Title + ' exiting, Element pointer is nil' );
              {$EndIf}
               Add_Sub_Element := Invalid_Pointer;
               Exit;
             End;
         If New_Sub_Element^.Identity <> My_Identity
           then
             Begin
              {$IfDef Trace}
               TWriteLn( Trace_File, Title + ' exiting, element identifier mismatched' );
              {$EndIf}
               Add_Sub_Element := Invalid_Structure;
               Exit;
             End;
        { Lock the structure }
         My_Result := Reserve_Fast;
         If My_Result <> 0
           then
             Begin
              {$IfDef Trace}
               TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
              {$EndIf}
              {$IfDef ErrorDialog}
               Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
              {$EndIf}
               Add_Sub_Element := My_Result;
               Exit;
             End;
        { Add the sub element and rebuild }
         If Always_Redraw in New_Sub_Element^.Flags
           then
             Flags := Flags + [ Always_Redraw ];
         If Sub_Elements = Nil
           then
             Begin
               New_Sub_Element^.Parent := Addr( Self );
               Sub_Elements := New_Sub_Element;
             End
           else
             My_Result := Sub_Elements^.Add_Sibling_Element( New_Sub_Element );
        { Set the return code }
         Add_Sub_Element := My_Result;
        { Reset the rebuild path }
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
               Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
              {$EndIf}
               Add_Sub_Element := My_Result;
             End;
        {$IfDef Trace}
         TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
        {$EndIf}
       End;

(***********************************************************

  Function:  Element type - Internal initialize selector list.

    This function sets up the nest selector list inside
    the element structure.  It also sets the rebuild flag if
    needed.  It's not entirely complete so it must not be
    used outside of this unit.  This function returns zero
    if successful, otherwise an error code.

***********************************************************)

    Function Element_Type.Internal_Initialize_Selector_List( Var My_Last_Selector: Element_Type_Pointer ): Integer_Type;
      Const
        Title = 'Element_Type.Internal_Initialize_Selector_List';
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
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Internal_Initialize_Selector_List := My_Result;
              Exit;
            End;
       { Perform the operations }
        If Selectable in Flags
          then
            Begin
              Next_Selector := My_Last_Selector;
              If My_Last_Selector = Nil
                then
                  Begin
                    Flags := Flags + [ Selected ];
                    Internal_Reset_Rebuild_Path;
                  End;
              My_Last_Selector := Addr( Self );
            End;
        If Sibling_Elements <> Nil
          then
            My_Result := Sibling_Elements^.Internal_Initialize_Selector_List( My_Last_Selector );
        If ( My_Result = 0 ) and ( Sub_Elements <> Nil )
          then
            My_Result := Sub_Elements^.Internal_Initialize_Selector_List( My_Last_Selector );
       { Set the return code }
        Internal_Initialize_Selector_List := My_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Internal_Initialize_Selector_List := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***********************************************************

  Function:  Element type - Initialize selector list.

    This function gets everything set up to begin using
    the selector list including setting up the previous
    selector lists.  It returns zero if successful, other-
    wise an error code.

***********************************************************)

    Function Element_Type.Initialize_Selector_List: Integer_Type;
      Const
        Title = 'Element_Type.Initialize_Selector_List';
      Var
        My_Last_Selector,
        My_Current_Selector,
        My_Previous_Selector: Element_Type_Pointer;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        My_Last_Selector := Nil;
        My_Current_Selector := Nil;
        My_Previous_Selector := Nil;
       { First initilize everything to get the final element }
        My_Result := Internal_Initialize_Selector_List( My_Last_Selector );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Initialize_Selector_List error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Internal_Initialize_Selector_List error', My_Result );
             {$EndIf}
              Initialize_Selector_List := My_Result;
              Exit;
            End;
       { Next reinitialize everything to get things right }
        My_Result := Internal_Initialize_Selector_List( My_Last_Selector );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Internal_Initialize_Selector_List error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Internal_Initialize_Selector_List error', My_Result );
             {$EndIf}
              Initialize_Selector_List := My_Result;
              Exit;
            End;
       { Set up the previous selector list }
        If My_Last_Selector <> Nil
          then
            Begin
              My_Previous_Selector := My_Last_Selector;
              My_Current_Selector := My_Last_Selector^.Next_Selector;
              Repeat
                My_Current_Selector^.Previous_Selector := My_Previous_Selector;
                My_Previous_Selector := My_Current_Selector;
                My_Current_Selector := My_Current_Selector^.Next_Selector;
              Until My_Previous_Selector = My_Last_Selector;
            End;
       { Set the return code }
        Initialize_Selector_List := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Clear action.

    This function is called when the
    user releases the click on the
    element after it's pressed.  It sets
    up the element structure to display
    or animate the action.

***************************************)

    Function Element_Type.Clear_Action( Clear_Siblings: Boolean ): Boolean;
      Const
        Title = 'Element_Type.Clear_Action';
      Var
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Okay := Pressed in Flags;
        Flags := Flags - [ Pressed ];
        Internal_Reset_Rebuild_Path;
        If Sub_Elements <> Nil
          then
            Okay := Sub_Elements^.Clear_Action( True ) or Okay;
        If ( Sibling_Elements <> Nil ) and Clear_Siblings
          then
            Okay := Sibling_Elements^.Clear_Action( True ) or Okay;
       { Set the return value }
        Clear_Action := Okay;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Element type - Internal clear selections.

    This procedure removes the selected status from the
    element and all is children and siblings.

***********************************************************)

    Procedure Element_Type.Internal_Clear_Selections;
      Const
        Title = 'Element_Type.Internal_Clear_Selection';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Flags := Flags - [ Selected ];
        Internal_Reset_Rebuild_Path;
        If Sub_Elements <> Nil
          then
             Sub_Elements^.Internal_Clear_Selections;
        If Sibling_Elements <> Nil
          then
            Sibling_Elements^.Internal_Clear_Selections;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Clear selections.

    This procedure clears the selections from the
    element, it's parent, siblings and children.

*************************************************)

    Procedure Element_Type.Clear_Selections;
      Const
        Title = 'Element_Type.Clear_Selection';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        If Parent <> Nil
          then
            Parent^.Clear_Selections
          else
            Begin
              Flags := Flags - [ Selected ];
              If Sub_Elements <> Nil
                then
                  Sub_Elements^.Internal_Clear_Selections;
              If Sibling_Elements <> Nil
                then
                  Sibling_Elements^.Internal_Clear_Selections;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Inside.

    This function checks to see if the
    cursor was inside the element when
    it was clicked.  It if was, it turns
    control over directly to action of
    the sub-element (if any) to which
    the click was intended.

***************************************)

    Function Element_Type.Inside( Pointer_X, Pointer_Y: LongInt; Var Data: Pointer_Data_Type; Var Action_Taken: Boolean;
                                  Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ): Boolean;
      Var
        Okay,
        New_Action_Taken: Boolean;

     (* This sub-routine clears the action *)
      Procedure Clear_Action_Routine;
        Const
          Title = 'Element_Type.Inside.Clear_Action_Routine';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Action_Taken := Clear_Action( False );
          If Sibling_Elements <> Nil
            then
              Begin
                Okay := Sibling_Elements^.Inside( Pointer_X, Pointer_Y, Data, New_Action_Taken,
                                                  Event_Code, Acting_Element, My_Result, Extra );
                Action_Taken := Action_Taken or New_Action_Taken;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Element_Type.Inside';
      Var
        My_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Okay := False;
        Action_Taken := False;
       { Lock the structure }
        My_Error_Code := Reserve_Fast;
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Reserve_Fast error', My_Error_Code );
             {$EndIf}
              Inside := False;
              Exit;
            End;
        If ( Pointer_X >= X ) and ( Pointer_Y >= Y )
          then
            Begin
              If ( Pointer_X <= ( X + Width ) ) and ( Pointer_Y <= ( Y + Height ) )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' - Pointer_X and Pointer_Y is inside' );
                    TWriteLnInt( Trace_File, Title + ' - Pointer_X is ', Pointer_X );
                    TWriteLnInt( Trace_File, Title + ' - Pointer_Y is ', Pointer_Y );
                    TWriteLnInt( Trace_File, Title + ' - X is ', X );
                    TWriteLnInt( Trace_File, Title + ' - Y is ', Y );
                    TWriteLnInt( Trace_File, Title + ' - Width is ', Width );
                    TWriteLnInt( Trace_File, Title + ' - Height is ', Height );
                   {$EndIf} {Trace}
                    If Sub_Elements <> Nil
                      then
                        Begin
                         { Attribute the action to the current element }
                          Okay := Sub_Elements^.Inside( Succ( Pointer_X - X ), Succ( Pointer_Y - Y ), Data,
                                                        Action_Taken, Event_Code, Acting_Element, My_Result, Extra );
                          If not Okay
                            then
                              Begin
                                Acting_Element := Element_Number;
                                Action_Taken := Action( Data, Event_Code, Acting_Element, My_Result, Extra );
                              End
                            else
                              If not Action_Taken
                                then
                                  Begin
                                    Action_Taken := Pressed in Flags;
                                    Flags := Flags - [ Pressed ];
                                    Internal_Reset_Rebuild_Path;
                                    Acting_Element := Element_Number;
                                  End;
                          If Action_Taken
                            then
                              Post_Action( Event_Code, Acting_Element, My_Result, Extra );
                        End
                      else
                        Begin
                         { Attribute the action to the current element }
                          Acting_Element := Element_Number;
                          Action_Taken := Action( Data, Event_Code, Acting_Element, My_Result, Extra );
                        End;
                    If Sibling_Elements <> Nil
                      then
                        Action_Taken := Sibling_Elements^.Clear_Action( True ) or Action_Taken;
                    Okay := True;
                  End
                else
                  Clear_Action_Routine;
            End
          else
            Clear_Action_Routine;
       { Release the structure }
        My_Error_Code := Release_Fast;
        If My_Error_Code <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Error_Code );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Release_Fast error', My_Error_Code );
             {$EndIf}
            End;
       { Set the return value }
        Inside := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Object number ' + ToStr( Element_Number ) + ' result is', Okay );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - Button up arrow.

    This procedure handles the up button arrow.

************************************************)

    Function Element_Type.Button_Up_Arrow: LongInt;
      Const
        Title = 'Element_Type.Button_Up_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Up_Arrow := Event_Up;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - Button down arrow.

    This procedure handles the down button arrow.

************************************************)

    Function Element_Type.Button_Down_Arrow: LongInt;
      Const
        Title = 'Element_Type.Button_Down_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Down_Arrow := Event_Down;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - Button left arrow.

    This procedure handles the left button arrow.

************************************************)

    Function Element_Type.Button_Left_Arrow: LongInt;
      Const
        Title = 'Element_Type.Button_Left_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Left_Arrow := Event_Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - Button right arrow.

    This procedure handles the right button arrow.

************************************************)

    Function Element_Type.Button_Right_Arrow: LongInt;
      Const
        Title = 'Element_Type.Button_Right_Arrow';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Right_Arrow := Event_Right;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - page up button.

    This procedure handles the page up button.

************************************************)

    Function Element_Type.Button_Page_Up: LongInt;
      Const
        Title = 'Element_Type.Button_Page_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Page_up := Event_PageUp;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - page down button.

    This procedure handles the page down button.

************************************************)

    Function Element_Type.Button_Page_Down: LongInt;
      Const
        Title = 'Element_Type.Button_Page_Down';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Page_Down := Event_PageDown;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - page left button.

    This procedure handles the page left button.

************************************************)

    Function Element_Type.Button_Page_Left: LongInt;
      Const
        Title = 'Element_Type.Button_Page_Left';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Page_Left := Event_PageLeft;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - page right button.

    This procedure handles the page right button.

************************************************)

    Function Element_Type.Button_Page_Right: LongInt;
      Const
        Title = 'Element_Type.Button_Page_Right';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Page_Right := Event_PageRight;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - scroll up button.

    This procedure handles the scroll up button.

************************************************)

    Function Element_Type.Button_Scroll_Up: LongInt;
      Const
        Title = 'Element_Type.Button_Scroll_Up';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Scroll_Up := Event_Scroll_Up;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - scroll down button.

    This procedure handles the scroll down button.

************************************************)

    Function Element_Type.Button_Scroll_Down: LongInt;
      Const
        Title = 'Element_Type.Button_Scroll_Down';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Scroll_Down := Event_Scroll_Down;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - scroll left button.

    This procedure handles the scroll left button.

************************************************)

    Function Element_Type.Button_Scroll_Left: LongInt;
      Const
        Title = 'Element_Type.Button_Scroll_Left';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Scroll_Left := Event_Scroll_Left;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - scroll right button.

    This procedure handles the scroll right button.

************************************************)

    Function Element_Type.Button_Scroll_Right: LongInt;
      Const
        Title = 'Element_Type.Button_Scroll_Right';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Button_Scroll_Right := Event_Scroll_Right;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Element type - Check event.

    This function handles the keystroke
    portion of the element system.  It
    handles moving the selection
    location around the element and
    performs the action if the enter or
    space button was pressed.

***************************************)

    Function Element_Type.Check_Event( Keystroke: Char; Control_Key: Boolean; Var Action_Taken: Boolean;
                                       Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer ): Boolean;

     (* This sub-function processes the previous element keystroke *)
      Function Process_Previous: LongInt;
        Const
          Title = 'Element_Type.Check_Event.Process_Previous';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Flags := Flags - [ Selected, Pressed ];
          If Previous_Selector <> Nil
            then
              Begin
                Clear_Selections;
                Previous_Selector^.Flags := Previous_Selector^.Flags + [ Selected ];
                Previous_Selector^.Internal_Reset_Rebuild_Path;
                Event_Code := Event_Selection_Altered;
              End;
          Action_Taken := True;
          Process_Previous := Element_Number;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the next element keystroke *)
      Function Process_Next: LongInt;
        Const
          Title = 'Element_Type.Check_Event.Process_Next';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Flags := Flags - [ Selected, Pressed ];
          If Next_Selector <> Nil
            then
              Begin
                Clear_Selections;
                Next_Selector^.Flags := Next_Selector^.Flags + [ Selected ];
                Next_Selector^.Internal_Reset_Rebuild_Path;
                Event_Code := Event_Selection_Altered;
              End;
          Action_Taken := True;
          Process_Next := Element_Number;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine processes the find element keystroke *)
      Procedure Process_Find;
        Const
          Title = 'Element_Type.Check_Event.Process_Find';
        Var
          Hold,
          Original: Element_Type_Pointer;
          My_Data: String;
          Found: Boolean;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Hold := Next_Selector;
          Original := Hold;
          Found := False;
          My_Data := '';
          While ( Hold <> Nil ) and ( not Found ) do
            Begin
              My_Data := Hold^.Internal_Get_String;
              If Length( My_Data ) > 0
                then
                  Found := Upcase( My_Data[ 1 ] ) = Upcase( KeyStroke );
              If not Found
                then
                  Begin
                    Hold := Hold^.Next_Selector;
                    If Hold = Original
                      then
                        Hold := Nil;
                  End;
            End;
          If Found and ( Hold <> Nil )
            then
              Begin
                Flags := Flags - [ Selected, Pressed ];
                Clear_Selections;
                Hold^.Flags := Hold^.Flags + [ Selected ];
                Hold^.Internal_Reset_Rebuild_Path;
                Event_Code := Event_Selection_Altered;
                Action_Taken := True;
                Acting_Element := Element_Number;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a scroll up *)
      Procedure Scroll_Up;
        Const
          Title = 'Element_Type.Check_Event.Scroll_Up';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Scroll_Up;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes a scroll down *)
      Procedure Scroll_Down;
        Const
          Title = 'Element_Type.Check_Event.Scroll_Down';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Acting_Element := Button_Scroll_Down;
          Action_Taken := True;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes use of the right arrow *)
      Procedure Right_Arrow;
        Const
          Title = 'Element_Type.Check_Event.Right_Arrow';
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
          Title = 'Element_Type.Check_Event.Left_Arrow';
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
          Title = 'Element_Type.Check_Event.Down_Arrow';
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
          Title = 'Element_Type.Check_Event.Up_Arrow';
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
        Const
          Title = 'Element_Type.Check_Event.Page_Up';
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
          Title = 'Element_Type.Check_Event.Page_Down';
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

      Const
        Title = 'Element_Type.Check_Event';
      Var
        Data: Pointer_Data_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        Okay := True;
        Action_Taken := False;
        Event_Code := Event_None;
        Case Keystroke of
          #0:
            If Selected in Flags
              then
                Begin
                  Flags := Flags - [ Pressed ];
                  Internal_Reset_Rebuild_Path;
                  Event_Code := Event_Button_Released;
                  Action_Taken := True;
                  Acting_Element := Element_Number;
                End;
          Escape_Code:
            Begin
              Event_Code := Event_Abandon;
              Action_Taken := True;
              Acting_Element := Element_Number;
            End;
          Enter_Code,
          Space_Code:
            If Selected in Flags
              then
                Begin
                  Data.X := 1;
                  Data.Y := 1;
                  Data.Button1 := True;
                  Data.Button2 := False;
                  Data.Button3 := False;
                  Acting_Element := Element_Number;
                  Action_Taken := Action( Data, Event_Code, Acting_Element, My_Result, Extra );
                End;
          Up_Arrow_Code,
          Shift_Tab_Code,
          Left_Arrow_Code:
            If Control_Key and ( Selected in Flags )
              then
                Acting_Element := Process_Next;
          Down_Arrow_Code,
          Right_Arrow_Code:
            If Control_Key and ( Selected in Flags )
              then
                Acting_Element := Process_Previous;
          Tab_Code:
            If Selected in Flags
              then
                Acting_Element := Process_Previous;
          Control_E_Code: {same as Up arrow}
            If Selected in Flags
              then
                Acting_Element := Process_Next;
          Control_X_Code: {same as Down arrow}
            If Selected in Flags
              then
                Acting_Element := Process_Previous;
          Control_S_Code: {same as Left arrow}
            If Selected in Flags
              then
                Acting_Element := Process_Next;
          Control_D_Code: {same as Right arrow}
            If Selected in Flags
              then
                Acting_Element := Process_Previous;
          Control_R_Code: {same as Page up}
            If Selected in Flags
              then
                Acting_Element := Button_Page_Up;
          Control_C_Code: {same as Page down}
            If Selected in Flags
              then
                Acting_Element := Button_Page_Down;
          Control_W_Code: {same as scroll up}
            If Selected in Flags
              then
                Acting_Element := Button_Scroll_Up;
          Control_Z_Code: {same as scroll down}
            If Selected in Flags
              then
                Acting_Element := Button_Scroll_Down;
         {$IfDef UseDuplicate}
          'a' .. 'z':
         {$Else}
          'a' .. 'z', 'A' .. 'Z':
         {$EndIf} {UseDuplicate}
            If Selected in Flags
              then
                Process_Find;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Other processed' );
             {$EndIf}
            End;
        End; {case}
        If not Action_Taken
          then
            Begin
              If Sibling_Elements <> Nil
                then
                  Okay := Sibling_Elements^.Check_Event( Keystroke, Control_Key, Action_Taken,
                                                         Event_Code, Acting_Element, My_Result, Extra );
              If not Action_Taken
                then
                  If Sub_Elements <> Nil
                    then
                      Okay := Sub_Elements^.Check_Event( Keystroke, Control_Key, Action_Taken,
                                                         Event_Code, Acting_Element, My_Result, Extra );
            End;
       { Set the return value }
        Check_Event := Okay;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Internal display.

    This procedure performs the actual showing of
    the element on the screen.

*************************************************)

    Procedure Element_Type.Internal_Display;
      Const
        Title = 'Element_Type.Internal_Display';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        If not ( Displayed in Flags )
          then
            If Screen_Exchange_Image( Image, X, Y )
              then
                Flags := Flags + [ Displayed ];
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Element type - Internal hide.

    This procedure handles the actual removing of
    the element from the screen.

*************************************************)

    Procedure Element_Type.Internal_Hide;
      Const
        Title = 'Element_Type.Internal_Hide';
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
        If Displayed in Flags
          then
            If Screen_Exchange_Image( Image, X, Y )
              then
                Flags := Flags - [ Displayed ];
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Procedure:  Element type - Show.

    This procedure is the heart of the
    whole element type and puts the
    element on the screen for the user's
    interaction.  The selection element
    number and the action performed are
    returned to the calling code.

***************************************)

    Procedure Element_Type.Show( Var Event_Code, Acting_Element, My_Result: LongInt; Extra: Pointer; Keep: Boolean );
      Const
        Max_Loop = 100;
      Var
        Cursor: Pointer;
        Last_Data,
        Pointer_Data: Pointer_Data_Type;
        My_Time: Real_Type;
        Last_Time,
        Last_Actor: LongInt;
       {$IfDef JoyStick}
        JoyStick_Count: Integer_Type;
        JoyStick_Data: Stick_Type;
       {$EndIf}
        Character: Char;
        Okay,
        Control_Key,
        Use_Pointer,
        Draw_Pointer,
        Action_Taken: Boolean;

     (* This sub-routine draws the event of the menu *)
      Procedure Display_Event;
        Const
          Title = 'Element_Type.Show.Display_Event';
        Var
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfNDef MSDOS}
          Suspend_Buffer_Write;
         {$EndIf} {MSDOS}
          If Use_Pointer and Draw_Pointer
            then
              Okay := Screen_Exchange_Image( Cursor, Last_Data.X, Last_Data.Y );
          My_Result := Hide;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hide error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgCore8.' + Title + ': Hide error', My_Result );
               {$EndIf}
              End;
          My_Result := Rebuild;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Rebuild error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgCore8.' + Title + ': Rebuild error', My_Result );
               {$EndIf}
              End;
         {$IfNDef MSDOS}
          Resume_Buffer_Write;
         {$EndIf} {MSDOS}
          My_Result := Display;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Display error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'DlgCore8.' + Title + ': Display error', My_Result );
               {$EndIf}
              End;
          If Use_Pointer and Draw_Pointer
            then
              Okay := Screen_Exchange_Image( Cursor, Last_Data.X, Last_Data.Y );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-routine checks the event and displays the result *)
      Procedure Check_And_Display_Event;
        Const
          Title = 'Element_Type.Show.Check_And_Display_Event';
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Okay := Check_Event( Character, Control_Key, Action_Taken, Event_Code, Acting_Element, My_Result, Extra );
          If Action_Taken and Okay
            then
              Display_Event;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the down joystick *)
      Function Process_Down: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Down';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Down_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.Y < 1.0 ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Down := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the down joystick POV *)
      Function Process_Down2: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Down2';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Down_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.POV <> Down ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Down2 := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the up joystick *)
      Function Process_Up: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Up';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Up_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.Y > -1.0 ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Up := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the up joystick POV *)
      Function Process_Up2: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Up2';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Up_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.POV <> Up ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Up2 := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the right joystick *)
      Function Process_Right: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Right';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Right_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.X < 1.0 ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Right := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the right joystick POV *)
      Function Process_Right2: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Right2';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Right_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.POV <> Right ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Right2 := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the left joystick *)
      Function Process_Left: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Left';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Left_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.X > -1.0 ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Left := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the left joystick POV *)
      Function Process_Left2: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Left2';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Control_Key := True;
          Character := Left_Arrow_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.POV <> Left ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Left2 := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the joystick activate button *)
      Function Process_Select: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Select';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Character := Space_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.Buttons[ Select_Button ] = False ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          If Count > Max_Loop
            then
              Begin
                Check_And_Display_Event;
                Character := Enter_Key;
              End;
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Select := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-function processes the joystick escape button *)
      Function Process_Escape: Integer_Type;
        Const
          Title = 'Element_Type.Show.Process_Escape';
        Var
          Count,
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         {$IfDef JoyStick}
          Character := Escape_Key;
          Count := 0;
          Repeat
            Inc( Count );
            Delay( 10 );
            My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
          Until ( JoyStick_Data.Buttons[ Escape_Button ] = False ) or ( My_Result <> 0 ) or ( Count > Max_Loop );
          Check_And_Display_Event;
         {$Else}
          My_Result := 0;
         {$EndIf}
         { Set the return value }
          Process_Escape := My_Result;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Element_Type.Show';
      Var
        Extra_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, Object number', Element_Number );
       {$EndIf}
       { Initialize Variables }
        Last_Time := 0;
        Last_Actor := -1;
        Cursor := Nil;
        My_Time := 0.0;
        Okay := True;
        Control_Key := False;
        Use_Pointer := Find_Pointer;
        Draw_Pointer := ApplicationType <> 1;
        Action_Taken := False;
        Character := #0;
        FillChar( Last_Data, SizeOf( Last_Data ), #0 );
        Pointer_Data := Last_Data;
       { Start the process }
        Extra_Result := Initialize_Selector_List;
        If Extra_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Initialize_Selector_List error', Extra_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Initialize_Selector_List error', Extra_Result );
             {$EndIf}
              Exit;
            End;
       { Build the dialog }
        Extra_Result := Build;
        If Extra_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Build error', Extra_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Build error', Extra_Result );
             {$EndIf}
              Exit;
            End;
       { Display the dialog }
        Extra_Result := Display;
        If Extra_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Display error', Extra_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Display error', Extra_Result );
             {$EndIf}
              Exit;
            End;
        Last_Time := Start_Timer;
        Event_Code := Event_None;
        Acting_Element := 0;
       { Create and draw a pointer if necessary }
        If Use_Pointer
          then
            Begin
              Set_For_Pointer;
             { Make the pointer if needed }
              If Draw_Pointer
                then
                  Cursor := Make_Cursor_Arrow;
             { Get current pointer info }
              Read_Pointer( Pointer_Data );
             { Save the current pointer info }
              Last_Data := Pointer_Data;
             { Draw the pointer }
              If Draw_Pointer
                then
                  Okay := Screen_Exchange_Image( Cursor, Pointer_Data.X, Pointer_Data.Y );
            End;
       { Repeat until either finished or abandoned or error occurs }
        While ( Event_Code <> Event_Finished ) and ( Event_Code <> Event_Abandon ) and Okay do
          Begin
            Event_Code := Event_None;
            Acting_Element := 0;
            My_Result := 0;
            Control_Key := False;
           { Process the keyboard input }
           {$IfDef FreePascal}
            If KeyPressed() { Free Pascal bug }
           {$Else}
            If KeyPressed
           {$EndIf}
              then
                Begin
                 {$IfDef FreePascal}
                  Character := ReadKey(); { Free Pascal bug }
                 {$Else}
                  Character := ReadKey;
                 {$EndIf}
                  If Character = #0
                    then
                      Begin
                        Control_Key := True;
                       {$IfDef FreePascal}
                        Character := ReadKey(); { Free Pascal bug }
                       {$Else}
                        Character := ReadKey;
                       {$EndIf}
                      End;
                  Check_And_Display_Event;
                End
              else
                If Character <> #0
                  then
                    Begin
                      Character := #0;
                      Check_And_Display_Event;
                    End;
           {$IfDef JoyStick}
           { Process Joystick input }
            For JoyStick_Count := 1 to Get_Number_Of_JoySticks do
              Begin
                My_Result := Read_JoyStick( JoyStick_Count, JoyStick_Data );
                If My_Result = 0
                  then
                    If JoyStick_Data.Y > 1.0
                      then
                        My_Result := Process_Down
                      else
                        If JoyStick_Data.Y < -1.0
                          then
                            My_Result := Process_Up
                          else
                            If JoyStick_Data.X > 1.0
                              then
                                My_Result := Process_Right
                              else
                                If JoyStick_Data.X < -1.0
                                  then
                                    My_Result := Process_Left
                                  else
                                    If JoyStick_Data.Buttons[ Select_Button ]
                                      then
                                        My_Result := Process_Select
                                      else
                                        If JoyStick_Data.Buttons[ Escape_Button ]
                                          then
                                            My_Result := Process_Escape
                                          else
                                            Case JoyStick_Data.POV of
                                              Down:
                                                My_Result := Process_Down2;
                                              Up:
                                                My_Result := Process_Up2;
                                              Right:
                                                My_Result := Process_Right2;
                                              Left:
                                                My_Result := Process_Left2;
                                            End; {case}
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Read_JoyStick error', My_Result );
                     {$EndIf}
                      My_Result := 0;
                    End;
              End;
           {$EndIf} {JoyStick}
           { Process mouse input }
            If Use_Pointer
              then
                Begin
                 { Read mouse location }
                  Read_Pointer( Pointer_Data );
                 { Check for mouse changes }
                  If ( Pointer_Data.X <> Last_Data.X ) or ( Pointer_Data.Y <> Last_Data.Y ) or
                     ( Pointer_Data.Button1 <> Last_Data.Button1 ) or
                     ( Pointer_Data.Button2 <> Last_Data.Button2 ) or
                     ( Pointer_Data.Button3 <> Last_Data.Button3 ) or
                     ( Pointer_Data.VWheel <> Last_Data.VWheel ) or ( Pointer_Data.HWheel <> Last_Data.HWheel )
                    then
                      Begin
                       { Draw the pointer if needed }
                        If Draw_Pointer
                          then
                            Okay := Screen_Exchange_Image( Cursor, Last_Data.X, Last_Data.Y );
                       { Look inside for actions }
                        If Inside( Pointer_Data.X, Pointer_Data.Y, Pointer_Data, Action_Taken,
                                   Event_Code, Acting_Element, My_Result, Extra )
                          then
                            Begin
                              If Action_Taken
                                then
                                  Begin
                                   { Display internal actions }
                                   {$IfNDef MSDOS}
                                    Suspend_Buffer_Write;
                                   {$EndIf}
                                   { Hide the pointer }
                                    Extra_Result := Hide;
                                    If Extra_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ': Hide error', Extra_Result );
                                         {$EndIf}
                                         {$IfDef ErrorDialog}
                                          Error_Dialog( 'DlgCore8.' + Title + ': Hide error', Extra_Result );
                                         {$EndIf}
                                        End;
                                   { Rebuild the dialog }
                                    Extra_Result := Rebuild;
                                    If Extra_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ': Rebuild error', Extra_Result );
                                         {$EndIf}
                                         {$IfDef ErrorDialog}
                                          Error_Dialog( 'DlgCore8.' + Title + ': Rebuild error', Extra_Result );
                                         {$EndIf}
                                        End;
                                   {$IfNDef MSDOS}
                                    Resume_Buffer_Write;
                                   {$EndIf}
                                   { Re-display the dialog }
                                    Extra_Result := Display;
                                    If Extra_Result <> 0
                                      then
                                        Begin
                                         {$IfDef Trace}
                                          TWriteLnInt( Trace_File, Title + ': Display error', Extra_Result );
                                         {$EndIf}
                                         {$IfDef ErrorDialog}
                                          Error_Dialog( 'DlgCore8.' + Title + ': Display error', Extra_Result );
                                         {$EndIf}
                                        End;
                                    My_Time := End_Timer( Last_Time );
                                    Last_Time := Start_Timer;
                                    If ( Take_Double in Flags ) and ( My_Time < Double_Click_Speed ) and
                                       ( Last_Actor = Acting_Element ) and ( Event_Code = Event_Button_Pressed )
                                      then
                                        Event_Code := Event_Finished;
                                    If Event_Code = Event_Button_Pressed
                                      then
                                        Last_Actor := Acting_Element;
                                  End;
                            End
                          else
                            If ( not Keep ) and ( Pointer_Data.Button1 or Pointer_Data.Button2 or Pointer_Data.Button3 )
                              then
                                Event_Code := Event_Abandon;
                       { Update the pointer if necessary }
                        If Draw_Pointer
                          then
                            Okay := Screen_Exchange_Image( Cursor, Pointer_Data.X, Pointer_Data.Y );
                        Last_Data := Pointer_Data;
                      End;
                End;
           { Process other types of input }
            Task_Tree( Event_Code, Acting_Element );
            If Event_Code = Event_Redraw
              then
                Display_Event;
          End;
       { If internal pointer was used...}
        If Use_Pointer
          then
            Begin
              If Draw_Pointer
                then
                  Begin
                   { Erase the pointer }
                    Okay := Screen_Exchange_Image( Cursor, Pointer_Data.X, Pointer_Data.Y );
                   { And release the resources }
                    Image_Dispose( Cursor );
                  End;
              If Stick in Flags
                then
                  While Pointer_Data.Button1 or Pointer_Data.Button2 or Pointer_Data.Button3 do
                    Read_Pointer( Pointer_Data );
            End;
       { Hide the pointer }
        Extra_Result := Hide;
        If Extra_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Hide error', Extra_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ': Hide error', Extra_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, Object number', Element_Number );
       {$EndIf}
      End;

(***************************************

  Procedure:  Element type - Task Tree.

    This routine calls the task routine
    for the element if the Event_Code is
    clear, if it remains clear, it calls
    the task routine for the sub
    elements and the sibling elements in
    turn.

***************************************)

    Procedure Element_Type.Task_Tree( Var Event_Code, Acting_Element: LongInt );
      Const
        Title = 'Element_Type.Task_Tree';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Event_Code = Event_None
          then
            Task( Event_Code, Acting_Element );
        If ( Event_Code = Event_None ) and ( Sub_Elements <> Nil )
          then
            Sub_Elements^.Task_Tree( Event_Code, Acting_Element );
        If ( Event_Code = Event_None ) and ( Sibling_Elements <> Nil )
          then
            Sibling_Elements^.Task_Tree( Event_Code, Acting_Element );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(************************************************

  Procedure:  Element type - Internal draw border.

    This procedure draws the text element type
    border.

************************************************)

    Procedure Element_Type.Internal_Draw_Border( Use_Color1, Use_Color2: Byte );
      Const
        Title = 'Element_Type.Internal_Draw_Border';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Image_Draw_Line( Image, 1, 1, 1, Pred( Height ), Use_Color1 );
        Image_Draw_Line( Image, 2, 1, Width, 1, Use_Color1 );
        Image_Draw_Line( Image, 2, Pred( Height ), Width, Pred( Height ), Use_Color2 );
        Image_Draw_Line( Image, Width, 2, Width, Pred( Height ), Use_Color2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Constructor:  Hidden element type - Start.

    This method sets up the hidden element type
    to it's default values.

************************************************)

    Constructor Hidden_Element_Type.Start( New_Width, New_Height, New_Value: Word; Var My_Result: Integer_Type );
      Const
        Title = 'Hidden_Element_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initalize base element }
        My_Result := 0;
        Element_Type.Start( New_Width, New_Height, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'DlgCore8.' + Title + ' Start error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize new variables }
        Value := New_Value;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(************************************************

  Procedure:  Hidden element type - Internal draw.

    This override method draws (or doesn't draw,
    in this case) the hidden element.

************************************************)

    Procedure Hidden_Element_Type.Internal_Draw;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Hidden_Element_Type.Internal_Draw called' );
       {$EndIf}
      End;

(************************************************

  Function:  Hidden element type - Action.

    This override method does the action for
    the element when the button is pressed.

************************************************)

    Function Hidden_Element_Type.Action( Var Data: Pointer_Data_Type; Var Event_Code, Acting_Element,
                                         My_Result: LongInt; Extra: Pointer ): Boolean;
      Const
        Title = 'Hidden_Element_Type.Action';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Action := Element_Type.Action( Data, Event_Code, Acting_Element, My_Result, Extra );
        If Data.Button1
          then
            My_Result := Value;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure stops the unit code.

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
        WriteOut( 'DlgCore8.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       {$IfDef FreePascal}
        New_Element.Finish;
        My_Result := New_Element.Get_Error_Code;
       {$Else}
        New_Element.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: New_Element.Finish error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'DlgCore8.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure starts the unit code.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        New_Element.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: New_Element.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'DlgCore8.Initialize: New_Element.Start error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the new exit procedure }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'DlgCore8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'DLgCore8.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DlgCore8 started' );
   {$EndIf}
  End.


