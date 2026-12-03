(*****************************************************************************

  List Core
    Unit version 2.24

  This unit contains core elements for managing a linked list for the P. P.
  Toolkit graphical system dialog and menu system.

  Purpose:
    This unit contains code that handles a linked list of strings for a
    choice system.

  How it works:
    The structure is defined as an object for general use.

  Features:
    Object oriented nature of the list system.

  Versions
    1.00 - Original version derived from the PPToolkit unit.
    1.10 - Updated code.
    2.00 - Updated code to support Free Pascal compiler.
    2.10 - Updated code to use Trace unit and new Semaphore routines.
    2.20 - Updated code for Delphi and Windows64.
    2.21 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.22 - Updated code to eliminate error when Virtual Pascal
           compiled in AlignRec/Obj mode.
    2.23 - Updated code for tracing.
    2.24 - Tweaked code for additional speed.

  Authors:
    Paul Renaud - 2016-2023, 2002-2003, 1999-2000, 1996, 1994, 1992, 1989.

  Compilers
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit ListCore;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up to overlays }
   {$EndIf}

    Uses
      Semaphor;

    Const
     { This holds the code used to signal lines. }
      Line_Code = 65535;

    Type
     { This object type stores a list of strings. }
      List_Type = Object( Semaphore_Object_Type )
                    Top,
                    Last,
                    Bottom: Pointer;
                    Constructor Initialize( Var My_Result: Integer_Type );
                   {$IfDef FreePascal}
                    Destructor Destroy;
                   {$Else}
                    Destructor Destroy( Var My_Result: Integer_Type );
                   {$EndIf}
                    Function Get_Bottom: String;
                    Function Get_Last: String;
                    Function Get_Top: String;
                    Function Insert_Choice_Bottom( New_String: String; New_Code: Word ): Boolean;
                    Function Insert_Choice_Top( New_String: String; New_Code: Word ): Boolean;
                    Function Remove_Choice_Bottom: Boolean;
                    Function Remove_Choice_Top: Boolean;
                   Private
                    Procedure Eliminate_List;
                    Procedure Insert_Bottom( Var New_Item: Pointer );
                    Procedure Insert_Top( Var New_Item: Pointer );
                  End;

(***************************************

  Function:  Get data.

    This function returns the string
    data that is stored in the given
    pointer.

***************************************)

    Function Get_Data( Choice: Pointer ): String;

(***************************************

  Function:  Get next.

    This function returns the next
    pointer following the given pointer.

***************************************)

    Function Get_Next( Choice: Pointer ): Pointer;

(***************************************

  Function:  Get previous.

    This function returnss the previous
    pointer from given pointer memory.

***************************************)

    Function Get_Previous( Choice: Pointer ): Pointer;

{----------------------------------------------------------------------------}

  Implementation

  { This switch allows generation of additional tracing code }
   {$UnDef Trace}
   {$Define noTrace}

  { This switch generates additional debugging code }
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

    Type
     { This type holds the data for finding a single choice part }
      Node_Data_Type = packed Record  { Don't change for Virtual Pascal }
                         Next_List_Item,
                         Previous_List_Item: Pointer;
                         Code: Word;
                       End;

     { This type holds a single item choice for the list. }
      List_Node_Type = packed Record  { Don't change for Virtual Pascal }
                         Data: Node_Data_Type;
                         String_Data: String;
                       End;

     { Defines the list pointer }
      List_Node_Pointer_Type = ^List_Node_Type;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get data.

    As previously defined.

***************************************)

    Function Get_Data( Choice: Pointer ): String;
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Data starting' );
       {$EndIf}
        If Where <> Nil
          then
            Get_Data := Where^.String_Data
          else
            Get_Data := '';
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Data finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put Next.

    This procedure puts the given next
    pointer into the choice memory.

***************************************)

    Procedure Put_Next( Var Choice: Pointer; New_Pointer: Pointer );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Next starting' );
       {$EndIf}
        If Where <> Nil
          then
            Where^.Data.Next_List_Item := New_Pointer;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Next finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get next.

    As previously defined.

***************************************)

    Function Get_Next( Choice: Pointer ): Pointer;
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Next starting' );
       {$EndIf}
        If Where <> Nil
          then
            Get_Next := Where^.Data.Next_List_Item
          else
            Get_Next := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Next finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put previous.

    This procedure puts the given
    previous pointer into the choice
    memory.

***************************************)

    Procedure Put_Previous( Choice, New_Pointer: Pointer );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Previous starting' );
       {$EndIf}
        If Where <> Nil
          then
            Where^.Data.Previous_List_Item := New_Pointer;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Previous finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dispose list item node.

    This procedure disposes of the
    memory node of the given size.

***************************************)

    Procedure Dispose_List_Item_Node( Var Old_List_Item_Node_Type: Pointer; Size: Byte );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Dispose_List_Item_Node';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Old_List_Item_Node_Type <> Nil
          then
            FreeMem_Lock( Old_List_Item_Node_Type, SizeOf( Node_Data_Type ) + Size );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Down size data.

    This procedure gets rid of the
    strings trailing blank spaces.

***************************************)

    Procedure DownSize_Data( Var The_String: String );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        String_Length: Byte absolute The_String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DownSize_Data starting' );
       {$EndIf}
        While ( String_Length > 0 ) and ( The_String[ String_Length ] = ' ' ) do
          Dec( String_Length );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DownSize_Data finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get list item node.

    This function allocates a new node
    of the given size for the List.  If
    it fails, it returns false;

***************************************)

    Function Get_List_Item_Node( Var New_List_Item: Pointer; Size: Word ): Boolean;
      Const
        Title = 'Get_List_Item_Node';
      Var
        Total_Size: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Determine block size }
        Total_Size := SizeOf( Node_Data_Type ) + Size;
       { Attempt memory allocation }
        If Total_Size > BlockAvail
          then
            New_List_Item := Nil
          else
            GetMem_Lock( New_List_Item, Total_Size );
       { Check the allocation }
        If New_List_Item = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Memory allocation error' );
             {$EndIf}
              Get_List_Item_Node := False;
            End
          else
            Begin
              Put_Next( New_List_Item, Nil );
              Put_Previous( New_List_Item, Nil );
              Get_List_Item_Node := True;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put data.

    This procedure puts the given string
    data into the memory referred to by
    choice.  It takes care to only copy
    the portion of the string that
    matters.

***************************************)

    Procedure Put_Data( Choice: Pointer; Var Data: String );
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Data starting' );
       {$EndIf}
        If Where <> Nil
          then
            Where^.String_Data := Copy( Data, 1, Length( Data ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Data finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Put code.

    This procedure puts the given code
    into the choice memory.

***************************************)

    Procedure Put_Code( Choice: Pointer; Code: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Code starting' );
       {$EndIf}
        If Where <> Nil
          then
            Where^.Data.Code := Code;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Put_Code finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get previous.

    As previously defined.

***************************************)

    Function Get_Previous( Choice: Pointer ): Pointer;
      Var
        Where: List_Node_Pointer_Type absolute Choice;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Previous starting' );
       {$EndIf}
        If Where <> Nil
          then
            Get_Previous := Where^.Data.Previous_List_Item
          else
            Get_Previous := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Previous finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  List type - Initialize.

    This method initializes the list
    structure for use.

***************************************)

    Constructor List_Type.Initialize( Var My_Result: Integer_Type );
      Const
        Title = 'List_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize base object }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
            End;
       { Set the variables }
        Top := Nil;
        Bottom := Nil;
        Last := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  List type - Destroy.

    This method disposes of all the
    elements of the list structure and
    resets it for possible reuse.

***************************************)

    Destructor List_Type.Destroy;
      Const
        Title = 'List_Type.Dispose';
      Var
        Old_Node_Pointer: Pointer;
       {$IfDef FreePascal}
        My_Result: Integer_Type;
       {$EndIf}
        The_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Dispose of base object }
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
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Semaphore_Object_Type.Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Purge the list }
        While Top <> Nil do
          Begin
            Old_Node_Pointer := Top;
            Top := Get_Next( Top );
            The_String := Get_Data( Old_Node_Pointer );
            Dispose_List_Item_Node( Old_Node_Pointer, Succ( Length( The_String ) ) );
          End;
       { Reset the pointers }
        Bottom := Nil;
        Last := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  List type - Eliminate list.

    This routine is called when the last
    node of the list is supposed to be
    eliminated.

***************************************)

    Procedure List_Type.Eliminate_List;
      Const
        Title = 'List_Type.Eliminate_List';
      Var
        The_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        The_String := Get_Data( Top );
        Dispose_List_Item_Node( Top, Succ( Length( The_String ) ) );
        Bottom := Nil;
        Top := Nil;
        Last := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  List type - Insert bottom.

    This procedure inserts the given
    node into the list structure at the
    bottom.

***************************************)

    Procedure List_Type.Insert_Bottom( Var New_Item: Pointer );
      Const
        Title = 'List_Type.Insert_Bottom';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Top = Nil
          then
            Begin
              Top := New_Item;
              Bottom := New_Item;
              Last := New_Item;
            End
          else
            Begin
              Put_Next( Bottom, New_Item );
              Put_Previous( New_Item, Bottom );
              Put_Next( New_Item, Nil );
              Bottom := New_Item;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  List type - Insert top.

    This procedure inserts the given
    node into the list structure at the
    top.

***************************************)

    Procedure List_Type.Insert_Top( Var New_Item: Pointer );
      Const
        Title = 'List_Type.Insert_Top';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Top = Nil
          then
            Begin
              Top := New_Item;
              Bottom := New_Item;
            End
          else
            Begin
              Put_Next( New_Item, Top );
              Put_Previous( Top, New_Item );
              Put_Previous( New_Item, Nil );
              Top := New_Item;
            End;
        Last := Top;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  List type - Insert choice top.

    This function inserts a choice element on the
    top of the list structure.  It returns true
    if successful, otherwise false.

*************************************************)

    Function List_Type.Insert_Choice_Top( New_String: String; New_Code: Word ): Boolean;
      Const
        Title = 'List_Type.Insert_Choice_Top';
      Var
        New_List_Item_Node: Pointer;
        My_Result: Integer_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        DownSize_Data( New_String );
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Insert_Choice_Top := False;
              Exit;
            End;
       { Get the data }
        Okay := Get_List_Item_Node( New_List_Item_Node, Succ( Length( New_String ) ) );
        If Okay
          then
            Begin
              Put_Data( New_List_Item_Node, New_String );
              Put_Code( New_List_Item_Node, New_Code );
              Insert_Top( New_List_Item_Node );
            End;
       { Unlock the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Insert_Choice_Top := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

(*************************************************

  Function:  List type - Insert choice bottom.

    This function inserts a list choice on the
    bottom of the list structure.  It returns
    true if successful, otherwise false.

*************************************************)

    Function List_Type.Insert_Choice_Bottom( New_String: String; New_Code: Word ): Boolean;
      Const
        Title = 'List_Type.Insert_Choice_Bottom';
      Var
        New_List_Item_Node: Pointer;
        My_Result: Integer_Type;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        DownSize_Data( New_String );
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Insert_Choice_Bottom := False;
              Exit;
            End;
       { Get the data }
        Okay := Get_List_Item_Node( New_List_Item_Node, Succ( Length( New_String ) ) );
        If Okay
          then
            Begin
              Put_Data( New_List_Item_Node, New_String );
              Put_Code( New_List_Item_Node, New_Code );
              Insert_Bottom( New_List_Item_Node )
            End;
       { Unlock structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Insert_Choice_Bottom := Okay;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, result is', Okay );
       {$EndIf}
      End;

(*************************************************

  Function:  List type - Remove choice bottom.

    This function removes the bottom choice from
    the list structure if any.  It returns true
    if successful, otherwise false.

*************************************************)

    Function List_Type.Remove_Choice_Bottom: Boolean;
      Const
        Title = 'List_Type.Remove_Choice_Bottom';
      Var
        Old_List_Item_Node: Pointer;
        My_Result: Integer_Type;
        The_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Remove_Choice_Bottom := False;
       { Lock structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the data }
        If Bottom <> Nil
          then
            If Bottom <> Top
              then
                Begin
                  Old_List_Item_Node := Bottom;
                  If Last = Bottom
                    then
                      Last := Get_Previous( Bottom );
                  Bottom := Get_Previous( Bottom );
                  Put_Next( Bottom, Nil );
                  The_String := Get_Data( Old_List_Item_Node );
                  Dispose_List_Item_Node( Old_List_Item_Node, Succ( Length( The_String ) ) );
                  Remove_Choice_Bottom := True;
                End
              else
                Begin
                  Eliminate_List;
                  Remove_Choice_Bottom := True;
                End;
       { Unlock structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  List type - Remove choice top.

    This function removes the top choice from the
    list structure if any.  It returns true if
    successful, otherwise false.

*************************************************)

    Function List_Type.Remove_Choice_Top: Boolean;
      Const
        Title = 'List_Type.Remove_Choice_Top';
      Var
        Old_List_Item_Node: Pointer;
        My_Result: Integer_Type;
        The_String: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Remove_Choice_Top := False;
       { Lock structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the data }
        If Top <> Nil
          then
            If Bottom <> Top
              then
                Begin
                  Old_List_Item_Node := Top;
                  If Last = Top
                    then
                      Last := Get_Next( Top );
                  Top := Get_Next( Top );
                  Put_Previous( Top, Nil );
                  The_String := Get_Data( Old_List_Item_Node );
                  Dispose_List_Item_Node( Old_List_Item_Node, Succ( Length( The_String ) ) );
                  Remove_Choice_Top := True;
                End
              else
                Begin
                  Eliminate_List;
                  Remove_Choice_Top := True;
                End;
       { Unlock structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  List type - Get top.

    This function returns the string
    that identifies the top choice of
    the list structure.

***************************************)

    Function List_Type.Get_Top: String;
      Const
        Title = 'List_Type.Get_Top';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Get_Top := '';
       { Lock structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the data }
        If Top <> Nil
          then
            Get_Top := Get_Data( Top );
       { Unlock structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  List type - Get bottom.

    This function returns the string
    that identifies the bottom choice of
    the list structure.

***************************************)

    Function List_Type.Get_Bottom: String;
      Const
        Title = 'List_Type.Get_Bottom';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Get_Bottom := '';
       { Lock structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the data }
        If Bottom <> Nil
          then
            Get_Bottom := Get_Data( Bottom );
       { Unlock structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  List type - Get last.

    This function returns the string
    that identifies the last highlighted
    choice of the list structure.

***************************************)

    Function List_Type.Get_Last: String;
      Const
        Title = 'List_Type.Get_Last';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Get_Last := '';
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Get the data }
        If Last <> Nil
          then
            Get_Last := Get_Data( Last );
       { Unlock the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ListCore.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Start the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ListCore.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ListCore initialized' );
   {$EndIf}
  End.


