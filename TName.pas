(*****************************************************************************

  Thread Name
    Unit version 2.10

  This unit holds the basis of the thread name system.

  Purpose:
    Provides a way to give a thread a name instead of relying on just a
      number.

  How it works:
    Provides a way to keep names associated with threads.

  Features:
    Simple to use.
    Thread safe.
    Use of binary tree ensures faster operation.

  Limitations:
    None.

  Warnings:
    None.

  Versions:
    1.00 - Original version designed for OS/2.
    2.00 - Updated code to use faster binary tree for storage.
    2.01 - Minor change.
    2.10 - Updated code to work with updated TreeBase.

  Authors:
    Paul Renaud - 2020-2022.

  Dedication:
    In the memory of St. Anthony.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Turbo Pascal versions 6+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Sibyl version 2.0+
    Delphi versions 4+

  Platforms:
    BeOS (Intel)
    Heiku (32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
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

Unit TName;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for overlays }
   {$EndIf}

    Type
     {$IfDef MSDOS}
      Result_Type = Integer;
     {$Else}
      Result_Type = LongInt;
     {$EndIf}

(***************************************

  Function:  Set thread name.

    This function gives a name to the
    thread that calls it.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Set_Thread_Name( New_Name: String ): Result_Type;

(***************************************

  Function:  Get thread name.

    This function gets a name for the
    thread that calls it, if it was set.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Get_Thread_Name( Var Thread_Name: String ): Result_Type;

{----------------------------------------------------------------------------}

  Implementation

    Uses
      ECodes,
      BaseTree,
      Semaphor;

    Const
     { This defines the name given to the main process thread }
      Main_Name = 'MainThread';

    Type
     { Defines a structure to hold the thread identifiers }
      Thread_Identifier_Type = packed Record
                                 Identity: Integer_Type;
                                 Thread_Name: String;
                               End;

     { Defines a structure for handling thread names }
      Thread_Name_Structure = Object( Tree_Type )
                                Constructor Start( Var My_Result: Integer_Type );
                                Destructor Finish;
                                Function  Get_Name( Var The_Name: String ): Integer_Type;
                                Function  Register_Name( The_Name: String ): Integer_Type;
                                Function  New_Pointer( Var Pointer: Tree_Point_Type ): Integer_Type; virtual;
                                Procedure Dispose_Pointer( Var Pointer: Tree_Point_Type ); virtual;
                                Function  Equal( Var Data_1, Data_2 ): Boolean; virtual;
                                Function  Less_Than( Var Data_1, Data_2 ): Boolean; virtual;
                               Private
                                Trash: Tree_Point_Type;
                              End;

    Var
     { This holds the thread identifer list }
      Thread_Name_List: Thread_Name_Structure;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Thread name structure - Start.

    This method starts up the name structure to
    hold the thread names.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Constructor Thread_Name_Structure.Start( Var My_Result: Integer_Type );
      Begin
        My_Result := 0;
       { Start the base structure }
        Initialize( My_Result );
       { Initialize the list }
        Trash := Nil;
        If My_Result = 0
          then
            My_Result := SetUp( SizeOf( Thread_Identifier_Type ), 1, 10 );
      End;

(*************************************************

  Destructor:  Thread name structure - Finish.

    This method finishes the name structure and
    returns the memory back to the system.

*************************************************)

    Destructor Thread_Name_Structure.Finish;
      Var
        Hold: Tree_Point_Type;
        My_Result: Integer_Type;
      Begin
       { Close the structure }
       {$IfDef FreePascal}
        Destroy;
       {$Else}
        Destroy( My_Result );
       {$EndIf}
       { Empty the recycle bin }
        While Trash <> Nil do
          Begin
           { Get memory chuck off the list }
            Hold := Trash;
            Trash := Hold^.Point.Previous_Node_Pointer;
           { Use the old type disposal to return chunk to the system }
            Tree_Type.Dispose_Pointer( Hold );
          End;
      End;

(*************************************************

  Function:  Thread name structure - New Pointer.

    This method allocates a new pointer off the
    heap or the recycle bin.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Thread_Name_Structure.New_Pointer( Var Pointer: Tree_Point_Type ): Integer_Type;
      Begin
       { Check the recycle bin }
        If Trash <> Nil
          then
            Begin
             { Get a chunk out of the bin }
              Pointer := Trash;
              Trash := Trash^.Point.Previous_Node_Pointer;
              If Pointer <> Nil
                then
                  FillChar( Pointer^, Record_Size, #0 );
              New_Pointer := 0;
            End
          else
            Begin
             { Get a fresh memory chunk }
              Pointer := Nil;
              New_Pointer := Tree_Type.New_Pointer( Pointer );
            End;
      End;

(***********************************************************

  Procedure:  Thread name structure - Dispose pointer.

    This method disposes of a pointer into the recycle bin.

***********************************************************)

    Procedure Thread_Name_Structure.Dispose_Pointer( Var Pointer: Tree_Point_Type );
      Begin
       { Put the chunk in the recycle bin }
        Pointer^.Point.Previous_Node_Pointer := Trash;
        Trash := Pointer;
        Pointer := Nil;
      End;

(*************************************************

  Function:  Thread name structure - Equal.

     This method returns true if the two elements
     have the same key.

*************************************************)

    Function Thread_Name_Structure.Equal( Var Data_1, Data_2 ): Boolean;
      Var
        Data1: Thread_Identifier_Type absolute Data_1;
        Data2: Thread_Identifier_Type absolute Data_2;
      Begin
        Equal := Data1.Identity = Data2.Identity;
      End;

(*************************************************

  Function:  Thread name structure - Less than.

    This method returns true if the two elements
    have the first key less than the second.

*************************************************)

    Function Thread_Name_Structure.Less_Than( Var Data_1, Data_2 ): Boolean;
      Var
        Data1: Thread_Identifier_Type absolute Data_1;
        Data2: Thread_Identifier_Type absolute Data_2;
      Begin
        Less_Than := Data1.Identity < Data2.Identity;
      End;

(*************************************************

  Function:  Thread name structure - Get name.

    This method attempts to retrieve a name for
    the thread that calls it.  It returns zero and
    the thread name if it's found, otherwise it
    returns an error code.

*************************************************)

    Function Thread_Name_Structure.Get_Name( Var The_Name: String ): Integer_Type;
      Var
        Data: Thread_Identifier_Type;
        My_Result: Integer_Type;
      Begin
        Data.Identity := Get_Thread_Identifier;
        My_Result := Find_In_Tree( Data );
        If My_Result = 0
          then
            The_Name := Data.Thread_Name
          else
            The_Name := 'Unregistered';
        Get_Name := My_Result;
      End;

(*************************************************

  Function:  Thread name structure - Register name.

    This method attempts to set a name for the
    current thread.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Thread_Name_Structure.Register_Name( The_Name: String ): Integer_Type;
      Var
        Data: Thread_Identifier_Type;
        Look,
        The_Result: Integer_Type;
      Begin
       { Determine the thread number }
        Look := Semaphor.Get_Thread_Identifier;
       { Set up for a search }
        Data.Identity := Look;
       { Search for the thread number }
        The_Result := Find_In_Tree( Data );
        If The_Result = 0
          then { Attempt to remove the old name }
            Register_Name := Update_In_Tree( Data )
          else
            Begin
             { Set up to put the new name in the tree }
              Data.Identity := Look;
              Data.Thread_Name := The_Name;
             { Put the new name in the tree }
              Register_Name := Insert_In_Tree( Data );
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set thread name.

    As previously defined.

***************************************)

    Function Set_Thread_Name( New_Name: String ): Result_Type;
      Begin
        Set_Thread_Name := Thread_Name_List.Register_Name( New_Name );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread name.

    As previously defined.

***************************************)

    Function Get_Thread_Name( Var Thread_Name: String ): Result_Type;
      Begin
        Get_Thread_Name := Thread_Name_List.Get_Name( Thread_Name );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure starts up the thread
    name structure and sets up the main
    thread name.

***************************************)

    Procedure Initialize;
      Var
        My_Result: Integer_Type;
      Begin
       { Set up the name list structure }
        Thread_Name_List.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'TName.Initialize: Start error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Register main thread }
        My_Result := Thread_Name_List.Register_Name( Main_Name );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'TName.Initialize: Register_Name error ', My_Result );
             {$EndIf}
            End;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'TName starting' );
   {$EndIf}
    Initialize;
   {$IfDef PTrace}
    WriteOut( 'TName started' );
   {$EndIf}
  End.


