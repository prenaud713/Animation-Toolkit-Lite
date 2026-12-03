(*****************************************************************************

  BaseTree
    Unit version 2.04

  This unit holds many procedures for creating and  managing binary data
    trees.

  Purpose:
    To allow easy implementation of a binary tree structure in main memory
      for quickest data access.

  How it works!
    First the structure is created in memory.
    Next the data is inserted into the structure with calls to insert it.
    After that, the data can be easily accessed through various searches.

  Features:
    Thread safe on a unit basis.
    Using undefined pointers allow use of various data structure types.
    Automatically attempts to keep the tree as balanced as possible.

  Limitations
    None.

  Versions
    1.00 - Original version derived partially from Structure unit.
    1.01 - Minor updates of code.
    2.00 - Major rewrite to return error codes through calls.
    2.01 - Rewrote certain routines in assembler for increased speed.
    2.02 - Added Arm32 assembler code.
    2.03 - Minor improvements and added Arm64 assembler code.
    2.04 - Optimized assembler code for speed.

  Authors
    2021-2024 by Paul R. Renaud.

  Dedication:
    To the memory of my aunt Socorro. RIP

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+
    Delphi versions 4+
    Turbo Pascal versions 6+
    Speed Pascal/2 versions 1.5+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS PC-DOS
    IBM OS/2, EComStation
    Windows (32/64).

  This unit is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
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

Unit BaseTree;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    {$IfDef TurboPascal}
     {$O+,F+}  { Set up unit for overlay }
    {$EndIf}

    Uses
      Semaphor;

    Const
     { Maximum allowed record size.  Shouldn't exceed heap space }
     {$IfDef MSDOS}
      Maximum_Record_Size = 6144;
     {$Else}
      Maximum_Record_Size = 50000;
     {$EndIf}

    Type
     {$IfDef MSDOS}
      Word_Type = Word;
     {$Else}
     {$IfDef SpeedPascal}
      Word_Type = LongWord;
     {$Else}
      Word_Type = Cardinal;
     {$EndIf} {SP}
     {$EndIf} {MSDOS}

     { Structure that holds the data }
      Data_Type = packed Array[ 1 .. Maximum_Record_Size ] of Byte;

     { Structure that holds the binary tree node }
      Tree_Point_Type = ^Tree_Node;
      Look_Type = Record
                    Left_Node_Pointer,
                    Right_Node_Pointer,
                    Previous_Node_Pointer: Tree_Point_Type;
                    Height: Integer_Type;
                  End;
      Tree_Node = Record
                    Point: Look_Type;
                    Data: Data_Type;
                  End;

     { Structure that holds the necessary tree information }
      Tree_Type = Object( Semaphore_Object_Type )
                    Start_,
                    Finish_,
                    Data_Size,
                    Record_Size: Word_Type;
                    Top,
                    Where: Tree_Point_Type;
                    Prime_Factor: Word_Type;
                    Constructor Create( Total_Data_Size, Key_Offset, Key_Length: Word_Type; Var My_Result: Integer_Type );
                   {$IfDef FreePascal}
                    Destructor Destroy;
                   {$Else}
                    Destructor Destroy( Var My_Result: Integer_Type );
                   {$EndIf}
                    Function  Delete_From_Tree( Var Old_Data ): Integer_Type;
                    Function  Find_First_In_Tree( Var Data ): Integer_Type;
                    Function  Find_In_Tree( Var Data ): Integer_Type;
                    Function  Find_Last_In_Tree( Var Data ): Integer_Type;
                    Function  Find_Next_In_Tree( Var Data ): Integer_Type;
                    Function  Find_Previous_In_Tree( Var Data ): Integer_Type;
                    Function  Insert_In_Tree( Var New_Data ): Integer_Type;
                    Function  Prune_Tree: Integer_Type;
                    Function  Update_In_Tree( Var Data ): Integer_Type;
                   { These don't lock the structure semaphore }
                    Function  Internal_Find_First_In_Tree( Var Data ): Integer_Type;
                    Function  Internal_Find_Next_In_Tree( Var Data ): Integer_Type;
                    Function  Internal_Find_Last_In_Tree( Var Data ): Integer_Type;
                    Function  Internal_Find_Previous_In_Tree( Var Data ): Integer_Type;
                    Procedure Internal_Prune_Tree;
                    Function  Internal_Update_In_Tree( Var Data ): Integer_Type;
                    Function  SetUp( Total_Data_Size, Key_Offset, Key_Length: Word_Type ): Integer_Type;
                   { These can be overriden if desired }
                    Procedure Dispose_Pointer( Var Pointer: Tree_Point_Type ); virtual;
                    Function  Equal( Var Data_1, Data_2 ): Boolean; virtual;
                    Function  Less_Than( Var Data_1, Data_2 ): Boolean; virtual;
                    Function  New_Pointer( Var Pointer: Tree_Point_Type ): Integer_Type; virtual;
                   private
                    Function  Add_To_Branch( Var Branch: Tree_Point_Type; Previous: Tree_Point_Type;
                                             Var New_Data: Data_Type ): Integer_Type;
                    Procedure Adjust( Var Branch: Tree_Point_Type );
                    Function  Balanced( Var Branch: Tree_Point_Type; Var Way: Boolean ): Integer_Type;
                    Function  Delete_From_Branch( Var Branch: Tree_Point_Type; Var Data: Data_Type ): Integer_Type;
                    Function  Find_In_Branch( Branch: Tree_Point_Type; Var Data: Data_Type ): Boolean;
                    Function  Find_Way( Var Branch: Tree_Point_Type ): Boolean;
                    Function  Get_Data( Address: Tree_Point_Type; Var Data: Data_Type ): Integer_Type;
                    Function  Height( Branch: Tree_Point_Type ): Integer_Type;
                    Procedure Initialize_Tree( Total_Record_Size, Total_Data_Size: Word_Type );
                    Function  Put_Data( Address: Tree_Point_Type; var Data: Data_Type ): Integer_Type;
                    Procedure Prune_Branch( Var Branch: Tree_Point_Type );
                    Procedure Rearrange_1( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
                    Procedure Rearrange_2( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
                    Procedure Rearrange_3( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
                    Procedure Rearrange_4( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
                  End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional debugging code }
    {$Define noErrorDialog}

    {$IfDef BeOS}
     {$UnDef ErrorDialog}
    {$EndIf}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock;

    Const
     { Enables the best balance of the binary tree }
      Prime_Factor_Default = 2;
     { This is a bit of a cheat, but neither Free Pascal, nor Delphi have this function }
     {$IfNDef TurboPascal}
     {$IfNDef SpeedPascal}
     {$IfNDef VirtualPascal}
      MaxAvail: LongWord = $00FFFFFF;
     {$EndIf} {VP}
     {$EndIf} {SP}
     {$EndIf} {TP}

    Type
     { Pointer used to allocate storage space }
      Data_Point = ^Data_Type;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Tree Type - Create.

    This Method initializes the tree
    structure for use.  The tree must be
    initialize before it is used.
    The values passed are...
      Total_Data_Size: holds the size of
        the data to be put on the tree.
      Key_Offset: Holds the offset of
        the data key in the data record.
      Key_Length: Holds the length of
        the data key in the data record.

***************************************)

    Constructor Tree_Type.Create( Total_Data_Size, Key_Offset, Key_Length: Word_Type; Var My_Result: Integer_Type );
      Begin
       { Start the root structure }
        Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'BaseTree.Tree_Type.Create: Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := SetUp( Total_Data_Size, Key_Offset, Key_Length );
      End;

(***************************************

  Destructor: Tree Type - Destroy.

    Disposes of the entire tree and
    resets it for rebuilding.

***************************************)

    Destructor Tree_Type.Destroy;
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       { Lock and destroy the semaphore }
       {$IfDef FreePascal}
        Finish;
       {$Else}
        Uninitialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'BaseTree.Tree_Type.Destroy exiting, Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {FP}
       { Clear the tree }
        Prune_Branch( Top );
        Top := Nil;
      End;

(***************************************

  Function:  Tree Type - Setup.

    This Method sets up the tree
    structure for use.  It returns zero
    if successful, otherwise an error
    code.

    The values passed are...
      Total_Data_Size: holds the size of
        the data to be put on the tree.
      Key_Offset: Holds the offset of
        the data key in the data record.
      Key_Length: Holds the length of
        the data key in the data record.

***************************************)

    Function Tree_Type.SetUp( Total_Data_Size, Key_Offset, Key_Length: Word_Type ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.SetUp';
      Var
        Total_Record_Size: Word_Type;
      Begin
       { Set default return value }
        SetUp := 0;
       { Initialize the tree structures }
        Total_Record_Size := SizeOf( Look_Type ) + Total_Data_Size;
        Initialize_Tree( Total_Record_Size, Total_Data_Size );
        Start_ := Key_Offset;
        Finish_ := Pred( Key_Length + Key_Offset );
        If Start_ > Total_Data_Size
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Key offset beyond record size', Out_Of_Range );
             {$EndIf}
              SetUp := Out_Of_Range;
            End
          else
            If Finish_ > Total_Data_Size
              then
                Begin
                 {$IfDef ErrorDialog}
                  Error_Dialog( Title + ': Key size beyond end of record', Out_Of_Range );
                 {$EndIf}
                  SetUp := Out_Of_Range;
                End
              else
                If Start_ > Finish_
                  then
                    Begin
                     {$IfDef ErrorDialog}
                      Error_Dialog( Title + ': Key size invalid', Out_Of_Range );
                     {$EndIf}
                      SetUp := Out_Of_Range;
                    End
                  else
                    If Total_Data_Size > Maximum_Record_Size
                      then
                        Begin
                         {$IfDef ErrorDialog}
                          Error_Dialog( Title + ': Record size too large', Out_Of_Range );
                         {$EndIf}
                          SetUp := Out_Of_Range;
                        End
                      else
                        If Start_ < 1
                          then
                            Start_ := 1;
        Prime_Factor := Prime_Factor_Default;
      End;

(***************************************

  Function:  Tree Type - Height.

    This function returns the height of
    the given branch.

***************************************)

    Function Tree_Type.Height( Branch: Tree_Point_Type ): Integer_Type;
      Var
        The_Height,
        Left_Height,
        Right_Height,
        First_Height: Integer_Type;
      Begin
       { Check for valid pointer }
        If Branch = Nil
          then
            The_Height := 0
          else
            With Branch^ do
              Begin
               { Calculate the height }
                First_Height := Point.Height;
                If First_Height = 0
                  then
                    Begin
                      Right_Height := Height( Point.Right_Node_Pointer );
                      Left_Height := Height( Point.Left_Node_Pointer );
                      If Right_Height > Left_Height
                        then
                          The_Height := Succ( Right_Height )
                        else
                          The_Height := Succ( Left_Height );
                      Point.Height := The_Height;
                    End
                  else
                    The_Height := First_Height;
              End;
       { Set the return value }
        Height := The_Height;
      End;

(***************************************

  Function:  Tree Type - Balanced.

    This function returns a value
    showing how off balance the
    particular branch is.  Way shows
    which direction the branch is off
    balance.

***************************************)

    Function Tree_Type.Balanced( Var Branch: Tree_Point_Type; Var Way: Boolean ): Integer_Type;
      Var
        Left_Height,
        Right_Height: Integer_Type;
      Begin
       { Check for valid pointer }
        If Branch = Nil
          then
            Balanced := 0
          else
            With Branch^ do
              Begin
               { Determine the return value }
                Right_Height := Height( Point.Right_Node_Pointer );
                Left_Height := Height( Point.Left_Node_Pointer );
                Balanced := Abs( Left_Height - Right_Height );
                Way := Left_Height > Right_Height;
              End;
      End;

(***************************************

  Function:  Tree Type - Find way.

    This function returns true if the
    left branch is heavier then the
    right branch.

***************************************)

    Function Tree_Type.Find_Way( Var Branch: Tree_Point_Type ): Boolean;
      Var
        Left_Height,
        Right_Height: Integer_Type;
      Begin
       { Get height of both branches }
        With Branch^ do
          Begin
            Right_Height := Height( Point.Right_Node_Pointer );
            Left_Height := Height( Point.Left_Node_Pointer );
          End;
       { Determine result value }
        Find_Way := Left_Height > Right_Height;
      End;

(***************************************

  Procedure:  Tree Type - Rearrange 1.

    This procedure rearranges the branch
    according to case 1.

***************************************)

    Procedure Tree_Type.Rearrange_1( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
      Var
        Hold: Tree_Point_Type;
      Begin
        Hold := Pointer_2^.Point.Right_Node_Pointer;
        Branch := Pointer_2;
        With Pointer_2^.Point do
          Begin
            Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
            Right_Node_Pointer := Pointer_1;
            Left_Node_Pointer := Pointer_3;
          End;
        With Pointer_1^.Point do
          Begin
            Previous_Node_Pointer := Pointer_2;
            Left_Node_Pointer := Hold;
          End;
        Pointer_3^.Point.Previous_Node_Pointer := Pointer_2;
        If Hold <> Nil
          then
            Hold^.Point.Previous_Node_Pointer := Pointer_1;
      End;

(***************************************

  Procedure:  Tree Type - Rearrange 2.

    This procedure rearranges the branch
    according to case 2.

***************************************)

    Procedure Tree_Type.Rearrange_2( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
      Var
        Hold_1,
        Hold_2: Tree_Point_Type;
      Begin
        With Pointer_3^.Point do
          Begin
            Hold_1 := Left_Node_Pointer;
            Hold_2 := Right_Node_Pointer;
          End;
        Branch  := Pointer_3;
        With Pointer_3^.Point do
          Begin
            Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
            Right_Node_Pointer := Pointer_1;
            Left_Node_Pointer := Pointer_2;
          End;
        With Pointer_1^.Point do
          Begin
            Previous_Node_Pointer := Pointer_3;
            Left_Node_Pointer := Hold_2;
          End;
        With Pointer_2^.Point do
          Begin
            Previous_Node_Pointer := Pointer_3;
            Right_Node_Pointer := Hold_1;
          End;
        If Hold_1 <> Nil
          then
            Hold_1^.Point.Previous_Node_Pointer := Pointer_2;
        If Hold_2 <> Nil
          then
            Hold_2^.Point.Previous_Node_Pointer := Pointer_1;
      End;

(***************************************

  Procedure:  Tree Type - Rearrange 3.

    This procedure rearranges the branch
    according to case 3.

***************************************)

    Procedure Tree_Type.Rearrange_3( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
      Var
        Hold: Tree_Point_Type;
      Begin
        Hold := Pointer_2^.Point.Left_Node_Pointer;
        Branch  := Pointer_2;
        With Pointer_2^.Point do
          Begin
            Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
            Left_Node_Pointer := Pointer_1;
            Right_Node_Pointer := Pointer_3;
          End;
        With Pointer_1^.Point do
          Begin
            Previous_Node_Pointer := Pointer_2;
            Right_Node_Pointer := Hold;
          End;
        Pointer_3^.Point.Previous_Node_Pointer := Pointer_2;
        If Hold <> Nil
          then
            Hold^.Point.Previous_Node_Pointer := Pointer_1;
      End;

(***************************************

  Procedure:  Tree Type - Rearrange 4.

    This procedure rearranges the branch
    according to case 4.

***************************************)

    Procedure Tree_Type.Rearrange_4( Var Branch, Pointer_1, Pointer_2, Pointer_3: Tree_Point_Type );
      Var
        Hold_1,
        Hold_2: Tree_Point_Type;
      Begin
        With Pointer_3^.Point do
          Begin
            Hold_1 := Left_Node_Pointer;
            Hold_2 := Right_Node_Pointer;
          End;
        Branch  := Pointer_3;
        With Pointer_3^.Point do
          Begin
            Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
            Left_Node_Pointer := Pointer_1;
            Right_Node_Pointer := Pointer_2;
          End;
        With Pointer_1^.Point do
          Begin
            Previous_Node_Pointer := Pointer_3;
            Right_Node_Pointer := Hold_1;
          End;
        With Pointer_2^.Point do
          Begin
            Previous_Node_Pointer := Pointer_3;
            Left_Node_Pointer := Hold_2;
          End;
        If Hold_1 <> Nil
          then
            Hold_1^.Point.Previous_Node_Pointer := Pointer_1;
        If Hold_2 <> Nil
          then
            Hold_2^.Point.Previous_Node_Pointer := Pointer_2;
      End;

(*************************************************

  Procedure:  Tree Type - Initialize the tree.

    This procedure initialized the basic tree data
    structure.

*************************************************)

    Procedure Tree_Type.Initialize_Tree( Total_Record_Size, Total_Data_Size: Word_Type );
      Begin
        Top := Nil;
        Record_Size := Total_Record_Size;
        Data_Size := Total_Data_Size;
        Start_ := 1;
        Finish_ := Total_Data_Size;
      End;

(***************************************

  Function:  Tree Type - Equal?

    This function returns true if
    data1's key and data2's keys are
    equal.

***************************************)

    Function Tree_Type.Equal( Var Data_1, Data_2 ): Boolean;
     {$IfDef AMD64}
      Var
        S,
        F: Word_Type;
      Begin
       { Make these values local }
        S := Start_;
        F := Finish_;
        Asm
          MovZX RAx, S
          MovZX RCx, F
          Mov RSi, Data_1
          Mov RDi, Data_2
          Sub RCx, RAx
          JBE @Out
          LEA RSi, [ RSi + RAx - 1 ]
          LEA RDi, [ RDi + RAx - 1 ]
          ClD
{$IfDef Old}
          RepE
            CmpSB
{$Else}
          ShR RCx, 1
          JNC @Over1
          CmpSB
          JNE @Over4
          @Over1:
          ShR RCx, 1
          JNC @Over2
          CmpSW
          JNE @Over4
          @Over2:
          ShR RCx, 1
          JNC @Over3
          CmpSD
          JNE @Over4
          @Over3:
          JRCxZ @Over4
          RepE
            CmpSQ
          @Over4:
{$EndIf}
          SetZ @Result
          @Out:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
      End;
     {$Else}
     {$IfDef Intel32}
      Var
        S,
        F: Word_Type;
       {$IfDef SpeedPascal}
        Temporary: Boolean;
       {$EndIf}
      Begin
       { Make these values local }
        S := Start_;
        F := Finish_;
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, S
          Mov ESi, Data_1
          Mov EDi, Data_2
          Mov ECx, F
          Add ESi, EAx
          Add EDi, EAx
          Dec ESi
          Dec EDi
          Sub ECx, EAx
          JBE !Out
          ClD
          RepE
            CmpSB
          SetZ Al
          Mov Temporary, Al
          !Out:
        End;
        Equal := Temporary;
       {$Else}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov EAx, S
          Mov ESi, Data_1
          Mov EDi, Data_2
          Mov ECx, F
          LEA ESi, [ ESi + EAx - 1 ]
          LEA EDi, [ EDi + EAx - 1 ]
          Sub ECx, EAx
          JBE @Out
          ClD
{$IfDef Old}
          RepE
            CmpSB
{$Else}
          ShR ECx, 1
          JNC @Over1
          CmpSB
          JNE @Over3
          @Over1:
          ShR ECx, 1
          JNC @Over2
          CmpSW
          JNE @Over3
          @Over2:
          JECxZ @Over3
          RepE
            CmpSD
          @Over3:
{$EndIf}
          SetZ @Result
          @Out:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$EndIf} {SP}
      End;
     {$Else}
      Var
       {$IfDef Arm}
        S,
        F: LongInt;
       {$Else}
        Data1: Data_Type absolute Data_1;
        Data2: Data_Type absolute Data_2;
        Indexer: Word_Type;
       {$EndIf}
      Begin
       { Go through the data until we get an unequal value }
       {$IfDef Arm}
       { Make these values local }
        S := Start_;
        F := Finish_;
       {$IfDef Arm32}
{$IfDef Old}
        Asm
          LdR R0, S
          LdR R1, Data_1
          LdR R2, Data_2
          Sub R4, R0, #1
          LdR R3, F
          Add R1, R1, R4
          Add R2, R2, R4
          .LLoop:
          Cmp R0, R3
          BGt .LOutLoop
          LdRB R4, [ R1 ], #1
          LdRB R5, [ R2 ], #1
          Cmp R4, R5
          BNE .LOutLoop
          Add R0, R0, #1
          B .LLoop
          .LOutLoop:
          Cmp R0, R3
          MovGt R1, True
          MovLE R1, False
          StRB R1, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
{$Else}
        Asm
          LdR R0, S
          LdR R1, Data_1
          LdR R2, Data_2
          Sub R4, R0, #1
          LdR R3, F
          Add R1, R1, R4
          Add R2, R2, R4
          Mov R6, True
          .Loop:
          Cmp R0, R3
          BGt .LOutLoop
          LdRB R4, [ R1 ], #1
          LdRB R5, [ R2 ], #1
          Cmp R4, R5
          BNE .LIsFalse
          Add R0, R0, #1
          B .Loop
          .LIsFalse:
          Mov R6, False
          .LOutLoop:
          StRB R6, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, S
          LdR X1, Data_1
          LdR X2, Data_2
          Sub X4, X0, #1
          LdR W3, F
          Add X1, X1, X4
          Add X2, X2, X4
          Mov W6, True
          .LLoop:
          Cmp W0, W3
          B.Gt .LOutLoop
          LdRB W4, [ X1 ], #1
          LdRB W5, [ X2 ], #1
          Cmp W4, W5
          B.NE .LIsFalse
          Add W0, W0, #1
          B .LLoop
          .LIsFalse:
          Mov W6, False
          .LOutLoop:
          StRB W6, __Result
        End [ 'X0', 'X1', 'X2', 'W3', 'X4', 'W5', 'W6' ];
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$Else}
        Indexer := Start_;
        While ( Indexer <= Finish_ ) and ( Data1[ Indexer ] = Data2[ Indexer ] ) do
          Inc( Indexer );
       { Set the return code }
        Equal := Indexer > Finish_;
       {$EndIf} {Arm}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

(***************************************

  Function:  Tree Type - Less than?

    This function returns true if
    data1's key is less than that of
    data2's.

***************************************)

    Function Tree_Type.Less_Than( Var Data_1, Data_2 ): Boolean;
     {$IfDef AMD64}
      Var
        S,
        F: Word_Type;
      Begin
       { Make these values local }
        S := Start_;
        F := Finish_;
        Asm
          MovZX RAx, S
          Mov RSi, Data_1
          Mov RDi, Data_2
          MovZX RCx, F
          LEA RSi, [ RSi + RAx - 1 ]
          LEA RDi, [ RDi + RAx - 1 ]
          Sub RCx, RAx
          JBE @Out
          ClD
          RepE
            CmpSB
          SetB @Result
          @Out:
        End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
      End;
     {$Else}
     {$IfDef Intel32}
      Var
        S,
        F: Word_Type;
       {$IfDef SpeedPascal}
        Temporary: Boolean;
       {$EndIf}
      Begin
       { Make these values local }
        S := Start_;
        F := Finish_;
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, S
          Mov ESi, Data_1
          Mov EDi, Data_2
          Mov ECx, F
          Add ESi, EAx
          Add EDi, EAx
          Dec ESi
          Dec EDi
          Sub ECx, EAx
          JBE !Out
          ClD
          RepE
            CmpSB
          SetB Al
          Mov Temporary, Al
          !Out:
        End;
        Less_Than := Temporary;
       {$Else}
        Asm
          Push ECx
          Push ESi
          Push EDi
          Mov EAx, S
          Mov ESi, Data_1
          Mov EDi, Data_2
          Mov ECx, F
          LEA ESi, [ ESi + EAx - 1 ]
          LEA EDi, [ EDi + EAx - 1 ]
          Sub ECx, EAx
          JBE @Out
          ClD
          RepE
            CmpSB
          SetB @Result
          @Out:
          Pop EDi
          Pop ESi
          Pop ECx
        End;
       {$EndIf} {SP}
      End;
     {$Else}
      Var
       {$IfDef Arm}
        S,
        F: Word_Type;
       {$Else}
        Data1: Data_Type absolute Data_1;
        Data2: Data_Type absolute Data_2;
        Indexer: Word_Type;
       {$EndIf}
      Begin
       {$IfDef Arm}
        S := Start_;
        F := Finish_;
       {$IfDef Arm32}
{$IfDef Old}
        Asm
          LdR R0, S
          LdR R1, Data_1
          LdR R2, Data_2
          LdR R3, F
          Sub R4, R0, #1
          Add R1, R1, R4
          Add R2, R2, R4
          .LLoop:
          Cmp R0, R3
          BGt .LOutLoop
          LdRB R4, [ R1 ], #1
          LdRB R5, [ R2 ], #1
          Cmp R4, R5
          BNE .LOutLoop
          Add R0, R0, #1
          B .LLoop
          .LOutLoop:
          Mov R6, False
          Cmp R0, R3
          BGt .LDone
          LdRB R4, [ R1, #-1 ]
          LdRB R5, [ R2, #-1 ]
          Cmp R4, R5
          MovLt R6, True
          .LDone:
          StrB R6, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
{$Else}
        Asm
          LdR R0, S
          LdR R1, Data_1
          LdR R2, Data_2
          Sub R4, R0, #1
          LdR R3, F
          Add R1, R1, R4
          Add R2, R2, R4
          Mov R6, False
          .LLoop:
          Cmp R0, R3
          BGt .LOutLoop
          LdRB R4, [ R1 ], #1
          LdRB R5, [ R2 ], #1
          Cmp R4, R5
          BLt .LIsTrue
          BNE .LOutLoop
          Add R0, R0, #1
          B .LLoop
          .LIsTrue:
          Mov R6, True
          .LOutLoop:
          StrB R6, __Result
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
{$EndIf}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, S
          LdR X1, Data_1
          LdR X2, Data_2
          Sub X4, X0, #1
          LdR W3, F
          Add X1, X1, X4
          Add X2, X2, X4
          Mov W6, False
          .LLoop:
          Cmp W0, W3
          B.Gt .LOutLoop
          LdRB W4, [ X1 ], #1
          LdRB W5, [ X2 ], #1
          Cmp W4, W5
          B.Lt .LIsTrue
          B.NE .LOutLoop
          Add W0, W0, #1
          B .LLoop
          .LIsTrue:
          Mov W6, True
          .LOutLoop:
          StrB W6, __Result
        End [ 'X0', 'X1', 'X2', 'W3', 'X4', 'W5', 'W6' ];
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$Else}
       { Go through the data while we get an equal value }
        Indexer := Start_;
        While ( Indexer <= Finish_ ) and ( Data1[ Indexer ] = Data2[ Indexer ] ) do
          Inc( Indexer );
       { Set the return value }
        Less_Than := ( Indexer <= Finish_ ) and ( Data1[ Indexer ] < Data2[ Indexer ] );
       {$EndIf} {Arm}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

(***************************************

  Function:  Tree Type - Add to branch.

    This function takes care of adding
    new data to a particular branch of
    the tree.  It determines which side
    of the tree the new data will go
    and then calls itself recursively to
    add it to that sub branch.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Tree_Type.Add_To_Branch( Var Branch: Tree_Point_Type; Previous: Tree_Point_Type;
                                      Var New_Data: Data_Type ): Integer_Type;

     (* This sub-function starts an empty branch *)
      Function Start_Branch: Integer_Type;
        Var
          My_Result: Integer_Type;
        Begin
         { Allocate a new branch }
          My_Result := New_Pointer( Branch );
          If My_Result <> 0
            then
              Begin
                Start_Branch := My_Result;
                Exit;
              End;
         { Check for valid branch }
          If Branch = Nil
            then
              Begin
                Start_Branch := Invalid_Pointer;
                Exit;
              End;
         { Put the data in the branch }
          My_Result := Put_Data( Branch, New_Data );
          With Branch^.Point do
            Begin
              Left_Node_Pointer := Nil;
              Right_Node_Pointer := Nil;
              Previous_Node_Pointer := Previous;
              Height := 1;
            End;
          Where := Branch;
         { Set the return code }
          Start_Branch := My_Result;
        End;

     (* This sub-function puts data in the branch *)
      Function Fill_Branch: Integer_Type;
        Var
          Temporary: Tree_Point_Type;
          My_Result: Integer_Type;
        Begin
          Branch^.Point.Height := 0;
          If Less_Than( New_Data, Branch^.Data )
            then
              Begin
                Temporary := Branch^.Point.Left_Node_Pointer;
                My_Result := Add_To_Branch( Temporary, Branch, New_Data );
                If My_Result = 0
                  then
                    Branch^.Point.Left_Node_Pointer := Temporary;
                Fill_Branch := My_Result;
              End
            else
              Begin
                Temporary := Branch^.Point.Right_Node_Pointer;
                My_Result := Add_To_Branch( Temporary, Branch, New_Data );
                If My_Result = 0
                  then
                    Branch^.Point.Right_Node_Pointer := Temporary;
                Fill_Branch := My_Result;
              End;
          Branch^.Point.Height := Height( Branch );
          Adjust( Branch );
        End;

      Begin
        If Branch = Nil
          then
            Add_To_Branch := Start_Branch
          else
            Add_To_Branch := Fill_Branch;
      End;

(*************************************************

  Function:  Tree Type - Delete from branch.

    This function takes care of deleting old data
    from the given branch.  It determines which
    side of the tree the branch is on and may call
    itself recursively.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Tree_Type.Delete_From_Branch( Var Branch: Tree_Point_Type; Var Data: Data_Type ): Integer_Type;
      Var
        Old_Data:  Data_Point;
        Pointer_1,
        Pointer_2: Tree_Point_Type;
        My_Result: Integer_Type;
        Hold: Boolean;
      Begin
       { Exit if empty branch }
        If Branch = Nil
          then
            Begin
              Delete_From_Branch := Invalid_Pointer;
              Exit;
            End;
       { Attempt memory allocation }
        GetMem_Lock( Old_Data, Data_Size );
        If Old_Data = Nil
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'BaseTree.Tree_Type.Delete_From_Branch: Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Delete_From_Branch := Out_Of_Memory;
              Exit;
            End;
       { Get data }
        My_Result := Get_Data( Branch, Old_Data^ );
        If My_Result <> 0
          then
            Begin
              Delete_From_Branch := Invalid_Pointer;
              Exit;
            End;
       { Set default return value }
        Delete_From_Branch := My_Result;
        Hold := Equal( Old_Data^, Data );
        If Hold
          then
            Begin
              If Branch^.Point.Left_Node_Pointer = Nil
                then
                  If Branch^.Point.Right_Node_Pointer = Nil
                    then
                      Begin
                        Dispose_Pointer( Branch );
                        Branch := Nil;
                      End
                    else
                      Begin
                        Pointer_1 := Branch;
                        Branch := Branch^.Point.Right_Node_Pointer;
                        If Branch <> Nil
                          then
                            Branch^.Point.Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
                        Dispose_Pointer( Pointer_1 );
                      End
                else
                  If Branch^.Point.Right_Node_Pointer = Nil
                    then
                      Begin
                        Pointer_1 := Branch;
                        Branch := Branch^.Point.Left_Node_Pointer;
                        If Branch <> Nil
                          then
                            Branch^.Point.Previous_Node_Pointer := Pointer_1^.Point.Previous_Node_Pointer;
                        Dispose_Pointer( Pointer_1 );
                      End
                    else
                      Begin
                        Pointer_2 := Branch;
                        Pointer_1 := Branch^.Point.Right_Node_Pointer;
                        While ( Pointer_1 <> Nil ) and ( Pointer_1^.Point.Left_Node_Pointer <> Nil ) do
                          Begin
                            Pointer_2 := Pointer_1;
                            Pointer_1 := Pointer_1^.Point.Left_Node_Pointer;
                          End;
                        My_Result := Get_Data( Pointer_1, Old_Data^ );
                        If My_Result <> 0
                          then
                            Begin
                              Delete_From_Branch := My_Result;
                              Exit;
                            End;
                        My_Result := Delete_From_Branch( Pointer_1, Old_Data^ );
                        If My_Result = 0
                          then
                            Begin
                              My_Result := Put_Data( Branch, Old_Data^ );
                              If Pointer_2 = Branch
                                then
                                  Pointer_2^.Point.Right_Node_Pointer := Pointer_1
                                else
                                  Pointer_2^.Point.Left_Node_Pointer := Pointer_1;
                            End;
                        Delete_From_Branch := My_Result;
                      End;
              If Branch <> Nil
                then
                  Branch^.Point.Height := 0;
            End
          else
            Begin
              Hold := Less_Than( Data, Old_Data^ );
              If Hold
                then
                  Begin
                    With Branch^.Point do
                      Begin
                        Pointer_1 := Left_Node_Pointer;
                        My_Result := Delete_From_Branch( Pointer_1, Data );
                        Left_Node_Pointer := Pointer_1;
                        Height := 0;
                      End;
                  End
                else
                  With Branch^.Point do
                    Begin
                      Pointer_1 := Right_Node_Pointer;
                      My_Result := Delete_From_Branch( Pointer_1, Data );
                      Right_Node_Pointer := Pointer_1;
                      Height := 0;
                    End;
              Delete_From_Branch := My_Result;
            End;
       { Dispose of the data }
        FreeMem_Lock( Old_Data, Data_Size );
       { Adjust branch if needed }
        If Branch <> Nil
          then
            Begin
              Branch^.Point.Height := 0;
              Adjust( Branch );
            End;
      End;

(***************************************

  Function:  Tree Type - Find in branch.

    This function searches the branches
    for the data containing the
    specified key.  It returns true if
    successful, otherwise false.

***************************************)

    Function Tree_Type.Find_In_Branch( Branch: Tree_Point_Type; Var Data: Data_Type ): Boolean;
      Var
        Hold,
        Not_Found: Boolean;
      Begin
        Not_Found := True;
        While ( Branch <> Nil ) and Not_Found do
          Begin
            Where := Branch;
            Hold := Equal( Data, Branch^.Data );
            If Hold
              then
                Begin
                  Move( Branch^.Data, Data, Data_Size );
                  Not_Found := False;
                End
              else
                Begin
                  Hold := Less_Than( Data, Branch^.Data );
                  If Hold
                    then
                      Branch := Branch^.Point.Left_Node_Pointer
                    else
                      Branch := Branch^.Point.Right_Node_Pointer;
                End;
          End;
       { Set the return value }
        Find_In_Branch := not Not_Found;
      End;

(***************************************

  Function:  Tree Type - Insert in tree.

    This function takes the new data and
    inserts in into the tree in proper
    order.  This function returns zero
    if successful, otherwise false.

***************************************)

    Function Tree_Type.Insert_In_Tree( Var New_Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Insert_In_Tree';
      Var
        Data_Storage: Data_Type absolute New_Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Insert_In_Tree := My_Result;
              Exit;
            End;
       { Add the data to the tree }
        Insert_In_Tree := Add_To_Branch( Top, Nil, Data_Storage );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Insert_In_Tree := My_Result;
            End;
      End;

(***************************************

  Function:  Tree Type - Delete from tree.

    This function deletes the given data
    from the tree.  The given data must
    match exactly what is found in the
    tree to be considered valid.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Tree_Type.Delete_From_Tree( Var Old_Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Delete_From_Tree';
      Var
        Data_Storage: Data_Type absolute Old_Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structue }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Delete_From_Tree := My_Result;
              Exit;
            End;
       { Attempt removal }
        Delete_From_Tree := Delete_From_Branch( Top, Data_Storage );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Delete_From_Tree := My_Result;
            End;
      End;

(***************************************

  Function:  Tree Type - Find In Tree.

    This function tries to find the
    given key value in the data record.
    If it finds it,then the whole record
    is returned in data.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Tree_Type.Find_In_Tree( Var Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Find_In_Tree';
      Var
        Data_Storage: Data_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Find_In_Tree := My_Result;
              Exit;
            End;
       { Search in the tree }
        Where := Nil;
        If Find_In_Branch( Top, Data_Storage )
          then
            Find_In_Tree := 0
          else
            Find_In_Tree := Unavailable;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Find_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Function:  Tree Type - Find first in tree.

    This function will look for the first value in
    the tree and return it in data.  It is
    especially useful for creating ordered
    listing.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Find_First_In_Tree( Var Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Find_First_In_Tree';
      Var
        Data_Storage: Data_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       { Lock the tree }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Find_First_In_Tree := My_Result;
              Exit;
            End;
       { Set default return code }
        Find_First_In_Tree := Unavailable;
       { Search the tree }
        Where := Top;
        If Where <> Nil
          then
            Begin
              While Where^.Point.Left_Node_Pointer <> Nil do
                Where := Where^.Point.Left_Node_Pointer;
              Find_First_In_Tree := Get_Data( Where, Data_Storage );
            End;
       { Release the tree }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Find_First_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Function:  Tree Type - Find next in tree.

    This function is a complement to the
    Find_First_In_Tree function and will return
    the next record it finds in the tree if it
    exists.  If successful, it returns zero,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Find_Next_In_Tree( Var Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Find_Next_In_Tree';
      Var
        Data_Storage: Data_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Find_Next_In_Tree := My_Result;
              Exit;
            End;
       { Set default return value }
        Find_Next_In_Tree := Unavailable;
       { Search in the tree }
        If Where <> Nil
          then
            If Where^.Point.Right_Node_Pointer <> Nil
              then
                Begin
                  Where := Where^.Point.Right_Node_Pointer;
                  While ( Where <> Nil ) and ( Where^.Point.Left_Node_Pointer <> Nil ) do
                    Where := Where^.Point.Left_Node_Pointer;
                  Find_Next_In_Tree := Get_Data( Where, Data_Storage );
                End
              else
                Begin
                  While ( Where <> Nil ) and ( Where^.Point.Previous_Node_Pointer <> Nil ) and
                        ( Where^.Point.Previous_Node_Pointer^.Point.Right_Node_Pointer = Where ) do
                    Where := Where^.Point.Previous_Node_Pointer;
                  If Where <> Nil
                    then
                      If Where^.Point.Previous_Node_Pointer <> Nil
                        then
                          Begin
                            Where := Where^.Point.Previous_Node_Pointer;
                            If Where <> Nil
                              then
                                Find_Next_In_Tree := Get_Data( Where, Data_Storage );
                          End;
                End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Find_Next_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Function:  Tree Type - Find last in tree.

    This function will look for the last value in
    the tree and return it in data.  It is
    especially useful for creating reverse ordered
    listing.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Find_Last_In_Tree( Var Data ): Integer_Type;
      Const
        TItle = 'BaseTree.Tree_Type.Find_Last_In_Tree';
      Var
        Data_Storage: Data_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Find_Last_In_Tree := My_Result;
              Exit;
            End;
       { Set default return code }
        Find_Last_In_Tree := Unavailable;
       { Search the tree }
        Where := Top;
        If Where <> Nil
          then
            Begin
              While Where^.Point.Right_Node_Pointer <> Nil do
                Where := Where^.Point.Right_Node_Pointer;
              Find_Last_In_Tree := Get_Data( Where, Data_Storage );
            End;
       { Release the tree }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Find_Last_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Function:  Tree Type - Find previous in tree.

    This function is a complement to the
    Find_Last_In_Tree function and will return the
    previous record it finds in the tree if it
    exists.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Tree_Type.Find_Previous_In_Tree( Var Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Find_Previous_In_Tree';
      Var
        Data_Storage: Data_Type absolute Data;
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Find_Previous_In_Tree := My_Result;
              Exit;
            End;
       { Set default return code }
        Find_Previous_In_Tree := Unavailable;
       { Search the tree }
        If Where <> Nil
          then
            If Where^.Point.Left_Node_Pointer <> Nil
              then
                Begin
                  Where := Where^.Point.Left_Node_Pointer;
                  While ( Where <> Nil ) and ( Where^.Point.Right_Node_Pointer <> Nil ) do
                    Where := Where^.Point.Right_Node_Pointer;
                  Find_Previous_In_Tree := Get_Data( Where, Data_Storage );
                End
              else
                Begin
                  While ( Where <> Nil ) and ( Where^.Point.Previous_Node_Pointer <> Nil ) and
                        ( Where^.Point.Previous_Node_Pointer^.Point.Left_Node_Pointer = Where ) do
                    Where := Where^.Point.Previous_Node_Pointer;
                  If Where <> Nil
                    then
                      If Where^.Point.Previous_Node_Pointer <> Nil
                        then
                          Begin
                            Where := Where^.Point.Previous_Node_Pointer;
                            If Where <> Nil
                              then
                                Find_Previous_In_Tree := Get_Data( Where, Data_Storage );
                          End;
                End;
       { Release the tree }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Find_Previous_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Procedure:  Tree Type - Dispose the pointer.

    This procedure is designed to dispose of an
    unused node pointer;  This can be overriden
    if desired.

*************************************************)

    Procedure Tree_Type.Dispose_Pointer( Var Pointer: Tree_Point_Type );
      Begin
       { Dispose of the memory }
        FreeMem_Lock( Pointer, Record_Size );
       { Reinitialize the pointer }
        Pointer := Nil;
      End;

(*************************************************

  Function:  Tree Type - Get a new pointer.

    This function allocates a new node for the
    tree.  This can be overriden if desired.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Tree_Type.New_Pointer( Var Pointer: Tree_Point_Type ): Integer_Type;
      Const
        TItle = 'BaseTree.Tree_Type.New_Pointer';
      Begin
        Pointer := Nil;
       { Check for space }
        If MaxAvail < Record_Size
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Out of memory', Out_Of_Memory );
             {$EndIf}
              New_Pointer := Out_Of_Memory;
              Exit;
            End;
       { Allocate data }
        GetMem_Lock( Pointer, Record_Size );
       { Check result }
        If Pointer = Nil
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              New_Pointer := Out_Of_Memory;
              Exit;
            End;
       { Clear the memory }
        FillChar( Pointer^, Record_Size, #0 );
       { Set return code }
        New_Pointer := 0;
      End;

(***************************************

  Function:  Tree Type - Get data.

    This function gets the data in the
    node pointed to by address and
    returns the data in the Data
    variable.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Tree_Type.Get_Data( Address: Tree_Point_Type; Var Data: Data_Type ): Integer_Type;
      Begin
        If Address = Nil
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'BaseTree.Tree_Type.Get_Data: Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Get_Data := Invalid_Pointer;
              Exit;
            End;
        Move( Address^.Data, Data, Data_Size );
       { Set the return code }
        Get_Data := 0;
      End;

(***************************************

  Function:  Tree Type - Put data.

    This function replaced the data
    referred to by address with the
    supplied new data.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Tree_Type.Put_Data( Address: Tree_Point_Type; Var Data: Data_Type ): Integer_Type;
      Begin
        If Address = Nil
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( 'BaseTree.Tree_Type.Put_Data: Invalid pointer', Invalid_Pointer );
             {$EndIf}
              Put_Data := Invalid_Pointer;
              Exit;
            End;
        Move( Data, Address^.Data, Data_Size );
       { Set the return code }
        Put_Data := 0;
      End;

(***************************************

  Procedure:  Tree Type - Prune branch.

    Deletes the current branch.

***************************************)

    Procedure Tree_Type.Prune_Branch( Var Branch: Tree_Point_Type );
      Begin
        If Branch <> Nil
          then
            Begin
              With Branch^.Point do
                Begin
                  Prune_Branch( Left_Node_Pointer );
                  Prune_Branch( Right_Node_Pointer );
                End;
              Dispose_Pointer( Branch );
            End;
      End;

(***************************************

  Function:  Tree Type - Prune Tree.

    This function restores the tree to
    it's newly created state, but
    doesn't destroy it completely.

***************************************)

    Function Tree_Type.Prune_Tree: Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Prune_Tree';
      Var
        My_Result: Integer_Type;
      Begin
       { End the tree semaphore }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Prune_Tree := My_Result;
              Exit;
            End;
       { Clear the tree }
        Prune_Branch( Top );
        Where := Nil;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Prune_Tree := My_Result;
      End;

(*************************************************

  Function:  Tree Type - Internal Find first in tree.

    This function will look for the first value in
    the tree and return it in data.  It is
    especially useful for creating ordered
    listing.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Internal_Find_First_In_Tree( Var Data ): Integer_Type;
      Var
        Data_Storage: Data_Type absolute Data;
      Begin
       { Set default return code }
        Internal_Find_First_In_Tree := Unavailable;
       { Search the tree }
        Where := Top;
        If Where <> Nil
          then
            Begin
              While Where^.Point.Left_Node_Pointer <> Nil do
                Where := Where^.Point.Left_Node_Pointer;
              Internal_Find_First_In_Tree := Get_Data( Where, Data_Storage );
            End;
      End;

(*************************************************

  Function:  Tree Type - Internal find next in tree.

    This function is a complement to
    Internal_Find_First_In_Tree function and will
    return the next record it finds in the tree if
    it exists.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Internal_Find_Next_In_Tree( Var Data ): Integer_Type;
      Var
        Data_Storage: Data_Type absolute Data;
      Begin
       { Set default return value }
        Internal_Find_Next_In_Tree := Unavailable;
       { Search in the tree }
        If Where <> Nil
          then
            If Where^.Point.Right_Node_Pointer <> Nil
              then
                Begin
                  Where := Where^.Point.Right_Node_Pointer;
                  While ( Where <> Nil ) and ( Where^.Point.Left_Node_Pointer <> Nil ) do
                    Where := Where^.Point.Left_Node_Pointer;
                  Internal_Find_Next_In_Tree := Get_Data( Where, Data_Storage );
                End
              else
                Begin
                  While ( Where <> Nil ) and ( Where^.Point.Previous_Node_Pointer <> Nil ) and
                        ( Where^.Point.Previous_Node_Pointer^.Point.Right_Node_Pointer = Where ) do
                    Where := Where^.Point.Previous_Node_Pointer;
                  If Where <> Nil
                    then
                      If Where^.Point.Previous_Node_Pointer <> Nil
                        then
                          Begin
                            Where := Where^.Point.Previous_Node_Pointer;
                            If Where <> Nil
                              then
                                Internal_Find_Next_In_Tree := Get_Data( Where, Data_Storage );
                          End;
                End;
      End;

(*************************************************

  Function:  Tree Type - Internal find last in tree.

    This function will look for the last value in
    the tree and return it in data.  It is
    especially useful for creating reverse ordered
    listing.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Tree_Type.Internal_Find_Last_In_Tree( Var Data ): Integer_Type;
      Var
        Data_Storage: Data_Type absolute Data;
      Begin
       { Set default return code }
        Internal_Find_Last_In_Tree := Unavailable;
       { Search the tree }
        Where := Top;
        If Where <> Nil
          then
            Begin
              While Where^.Point.Right_Node_Pointer <> Nil do
                Where := Where^.Point.Right_Node_Pointer;
              Internal_Find_Last_In_Tree := Get_Data( Where, Data_Storage );
            End;
      End;

(***********************************************************

  Function:  Tree Type - Internal find previous in tree.

    This function is a complement to the Find_Last_In_Tree
    function and will return the previous record it finds
    in the tree if it exists.  It returns zero if success-
    ful, otherwise an error code.

***********************************************************)

    Function Tree_Type.Internal_Find_Previous_In_Tree( Var Data ): Integer_Type;
      Var
        Data_Storage: Data_Type absolute Data;
      Begin
       { Set default return code }
        Internal_Find_Previous_In_Tree := Unavailable;
       { Search the tree }
        If Where <> Nil
          then
            If Where^.Point.Left_Node_Pointer <> Nil
              then
                Begin
                  Where := Where^.Point.Left_Node_Pointer;
                  While ( Where <> Nil ) and ( Where^.Point.Right_Node_Pointer <> Nil ) do
                    Where := Where^.Point.Right_Node_Pointer;
                  Internal_Find_Previous_In_Tree := Get_Data( Where, Data_Storage );
                End
              else
                Begin
                  While ( Where <> Nil ) and ( Where^.Point.Previous_Node_Pointer <> Nil ) and
                        ( Where^.Point.Previous_Node_Pointer^.Point.Left_Node_Pointer = Where ) do
                    Where := Where^.Point.Previous_Node_Pointer;
                  If Where <> Nil
                    then
                      If Where^.Point.Previous_Node_Pointer <> Nil
                        then
                          Begin
                            Where := Where^.Point.Previous_Node_Pointer;
                            If Where <> Nil
                              then
                                Internal_Find_Previous_In_Tree := Get_Data( Where, Data_Storage );
                          End;
                End;
      End;

(*************************************************

  Procedure:  Tree Type - Internal prune tree.

    This procedure restores the tree to it's just
    created state, but doesn't destroy it
    completely.

*************************************************)

    Procedure Tree_Type.Internal_Prune_Tree;
      Begin
       { Clear the tree }
        Prune_Branch( Top );
        Where := Nil;
      End;

(***************************************

  Procedure: Tree Type - Adjust.

    This procedure is designed to
    correct any inbalance in the
    particular branch of the tree.

***************************************)

    Procedure Tree_Type.Adjust( Var Branch: Tree_Point_Type );
      Const
        Title = 'BaseTree.Tree_Type.Adjust';
      Var
        Pointer_1,
        Pointer_2,
        Pointer_3: Tree_Point_Type;
        First_Way: Boolean;
      Begin
        If ( Prime_Factor >= Prime_Factor_Default ) and ( Balanced( Branch, First_Way ) > Prime_Factor )
          then
            Begin
              Pointer_1 := Branch;
              If First_Way
                then
                  Pointer_2 := Pointer_1^.Point.Left_Node_Pointer
                else
                  Pointer_2 := Pointer_1^.Point.Right_Node_Pointer;
              If Pointer_2 = Nil
                then
                  Begin
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( Title + ': Fatal error with Pointer_2', Invalid_Pointer );
                   {$EndIf}
                    RunError( Invalid_Pointer );
                  End;
              If Find_Way( Pointer_2 )
                then
                  Pointer_3 := Pointer_2^.Point.Left_Node_Pointer
                else
                  Pointer_3 := Pointer_2^.Point.Right_Node_Pointer;
              If Pointer_3 = Nil
                then
                  Begin
                   {$IfDef ErrorDialog}
                    Severe_Error_Dialog( Title + ': Fatal error with Pointer_3', Invalid_Pointer );
                   {$EndIf}
                    RunError( Invalid_Pointer );
                  End;
              Pointer_1^.Point.Height := 0;
              Pointer_2^.Point.Height := 0;
              Pointer_3^.Point.Height := 0;
              If Pointer_1^.Point.Left_Node_Pointer = Pointer_2
                then
                  If Pointer_2^.Point.Left_Node_Pointer = Pointer_3
                    then
                      Rearrange_1( Branch, Pointer_1, Pointer_2, Pointer_3 )
                    else
                      Rearrange_2( Branch, Pointer_1, Pointer_2, Pointer_3 )
                else
                  If Pointer_2^.Point.Right_Node_Pointer = Pointer_3
                    then
                      Rearrange_3( Branch, Pointer_1, Pointer_2, Pointer_3 )
                    else
                      Rearrange_4( Branch, Pointer_1, Pointer_2, Pointer_3 );
            End;
      End;

(***************************************

  Function: Tree Type - Update In Tree.

    This function tries to update the
    element of the tree that matches the
    supplied key.  If it finds it, the
    record is updated to the new values,
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Tree_Type.Update_In_Tree( Var Data ): Integer_Type;
      Const
        Title = 'BaseTree.Tree_Type.Update_In_Tree';
      Var
        My_Result: Integer_Type;
      Begin
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Update_In_Tree := My_Result;
              Exit;
            End;
       { Set default return value }
        Update_In_Tree := Internal_Update_In_Tree( Data );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Update_In_Tree := My_Result;
            End;
      End;

(*************************************************

  Function:  Tree Type - Internal Update In Tree.

    This function tries to update the element of
    the tree that matches the supplied key.  If it
    finds it, the record is updated to the new
    values.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Tree_Type.Internal_Update_In_Tree( Var Data ): Integer_Type;
      Var
        New_Data: Data_Type absolute Data;

     (* This sub-function handles the case where the pointer was moved *)
      Function Search_And_Rescue: Integer_Type;
        Var
          Old_Data: Data_Type;
        Begin
         { Fill in the search data }
          Move( New_Data, Old_Data, Data_Size );
         { Attempt to find the location }
          If Find_In_Branch( Top, Old_Data )
            then { Location found, double check the pointer }
              If Where <> Nil
                then { Pointer okay, double check the location }
                  If Equal( Where^.Data, Data )
                    then { Put the new data on the tree }
                      Search_And_Rescue := Put_Data( Where, New_Data )
                    else { This shouldn't happen, but just in case }
                      Search_And_Rescue := Invalid_Handle
                else { This shouldn't happen, but just in case }
                  Search_And_Rescue := Invalid_Pointer
            else
              Search_And_Rescue := Add_To_Branch( Top, Nil, New_Data );
        End;

      Begin
        If Where = Nil
          then
            Internal_Update_In_Tree := Search_And_Rescue
          else
            If Equal( Where^.Data, Data )
              then
                Internal_Update_In_Tree := Put_Data( Where, New_Data )
              else
                Internal_Update_In_Tree := Search_And_Rescue;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

***************************************)

 {$IfDef PTrace}
  Begin
    WriteOut( 'BaseTree initialized' );
   {$EndIf}
  End.



