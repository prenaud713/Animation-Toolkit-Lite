(*****************************************************************************

  Thread Manager
    Unit version 2.32

  This unit manages threads, particularly for tasks that aren't needed the
    full duration of the program.

  Features:
    Allows the reuse of a single thread to perform many tasks.  This avoids
      the need to start a new thread for each task.  By reuseing the same
      thread, it allows the programmer to avoid the overhead that spawning a
      new thread inflicts on a certain dominate operating system.
    Contains a simulate parameter that can be used, so the the start call can
      simulate the call if for some reason, the structure wasn't initialized.
    Contains in itself, all the code needed for activating and deactivating
      the thread to ensure as little wasted cycles as possible.
    Catches the thread result for use if necessary.
    Attempts to use an available thread whenever possible, but if there is
      none available, will attempt to spawn a new one.
    When the thread is finished with the assigned task, it'll be put into a
      waiting queue where it waits until needed again or the program draws
      to it's conclusion.

  Limitations:
    Threads must be independent and able to deal with their own error
      handling.

  Warnings:
    Be sure that the thread can handle it's own errors/exceptions or it may
      stop/crash the main program, providing no feedback.

  Versions
    1.00 - Original version.
    2.00 - Added additional routines for creation and destruction that also
           will recycle the threads.
    2.10 - Updated code for Linux 64.
    2.11 - Minor code tweaking for debugging purposes
    2.20 - Updated code to deal with memory allocation bug.
    2.21 - Perform minor performance improvements.
    2.30 - Updated code to fix problem when different threads attempt to
           assign tasks to the same thread at the same time.
    2.31 - Updated code for tracing.
    2.32 - Minor updates in code.

  Authors:
    Paul Renaud - 2019-2022, 2015-2017, 2003.

  Dedication
    To God the Holy Spirit.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    Windows (32/64).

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

Unit ThrdMng;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      Threads,
      Semaphor;

    Const
     { This is the value returned by Get_Task_Result if the thread isn't finished }
      Not_Finished = 99999999;

    Type
     { This defines the thread function }
      Thread_Task_Type = Function( Data: Pointer ): LongInt;

     { Defines a pointer to the Thread manager structure }
      Thread_Manager_Pointer_Type = ^Thread_Manager_Structure;

     { Defines the thread manager structure }
      Thread_Manager_Structure = Object( Semaphore_Object_Type )
                                   Constructor Start( Stack_Size: LongInt; Var My_Result: Integer_Type );
                                  {$IfDef FreePascal}
                                   Destructor Finish;
                                  {$Else}
                                   Destructor Finish( Var My_Result: LongInt );
                                  {$EndIf}
                                   Function Get_Task_Result: LongInt;
                                   Function Start_Task( Task: Thread_Task_Type; Data: Pointer; Simulate: Boolean ): LongInt;
                                   Function Wait_Until_Done( Loop_Count: LongInt ): LongInt;
                                  Private
                                   Identity,
                                   Task_Result,
                                   The_Stack_Size: LongInt;
                                   Go_Thread,
                                   Task_Done,
                                   Task_Caught,
                                   Stop_Thread: Signal_Semaphore_Type;
                                   Thread_Handle: Thread_Handle_Type;
                                   New_Task: Thread_Task_Type;
                                   New_Data: Pointer;
                                   Next_Thread: Thread_Manager_Pointer_Type;
                                 End;

(***************************************

  Function:  Thread Creation.

    This function allocates the thread
    structure on the heap and returns
    the new structure pointer as well as
    starting the thread. This function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Thread_Creation( Var Thread: Thread_Manager_Pointer_Type; Stack_Size: LongInt ): LongInt;

(***************************************

  Function:  Thread Destruction.

    This function stops the thread and
    returns the structure back to the
    heap.  This function returns zero if
    successful, otherwise an error code.

***************************************)

    Function Thread_Destruction( Var Thread: Thread_Manager_Pointer_Type ): LongInt;

(***************************************

  Function:  Thread Assign Task.

    This function provides a way to
    assign a task to a thread
    indirectly.  It performs the same
    function as Start_Task.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Thread_Assign_Task( Var Thread: Thread_Manager_Pointer_Type; Task: Thread_Task_Type;
                                 Data: Pointer; Simulate: Boolean ): LongInt;

(***************************************

  Function:  Wait Task Finished.

    This function provides a simple way
    to wait until a task is finished.
    It returns the threads result code
    when the task is finished.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Wait_Task_Finished( Var Thread: Thread_Manager_Pointer_Type; Var Thread_Result: LongInt ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { this switch generates traces for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Linux}
      LinuxAPI,
     {$EndIf}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      BseDOS,
     {$EndIf} {SP}
     {$IfDef FreePascal}
      DosCalls,
     {$EndIf} {FP}
     {$IfDef VirtualPascal}
      OS2Base,
     {$EndIf} {VP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      WinBase,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {Win}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MemLock;

    Const
     { This defines the time to sleep the thread }
      Wait_Time = 1 {10};

     { Defines the internal structure checker value }
      Identifier = 10004;

     { This defines the maximum loops to try }
      Max_Loops = 200;

    Var
     { This holds the exit procedure }
      Old_Exit_Procedure: Pointer;

     { This points to the used Thread list }
      Thread_List: Thread_Manager_Pointer_Type;

     { This holds the unit semaphore }
      Unit_Semaphore: Semaphore_Type;

     {$IfDef Trace}
     { Used for debugging if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Internal thread.

    This function is designed to run as
    a seperate thread and waits until
    signed to either perform the given
    task or to end.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Internal_Thread( P: Pointer ): LongInt; Far;
      Const
        Title = 'Internal_Thread';
      Var
        My_Data: Thread_Manager_Pointer_Type absolute P;
        My_Result: LongInt;
        My_Name: String;
        Stop_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Str( Get_Thread_Identity, My_Name );
       { Set default return code }
        Internal_Thread := 0;
       { First check to see if the parameter was passed }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid parameter error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Invalid parameter error', Invalid_Pointer );
             {$EndIf}
              Internal_Thread := Invalid_Pointer;
              Exit;
            End;
       { Next check to see if the parameter is valid }
        If My_Data^.Identity <> Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Invalid structure error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Invalid structure error', Out_Of_Range );
             {$EndIf}
              Internal_Thread := Out_Of_Range;
              Exit;
            End;
        With My_Data^ do
          Begin
           { This repeats until the program is finished }
            Repeat
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': starting loop' );
             {$EndIf}
             { Now wait for the go_thread signal }
              My_Result := Wait_Signal_Semaphore( Go_Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ThrdMng.' + Title + ': Wait_Signal_Semaphore( Go_Thread ) error', My_Result );
                   {$EndIf}
                    Internal_Thread := My_Result;
                    Exit;
                  End;
             { Reset the go_thread signal }
              My_Result := Reset_Signal_Semaphore( Go_Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting: Reset_Signal_Semaphore( Go_Thread ) error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'ThrdMng.' + Title + ': Reset_Signal_Semaphore( Go_Thread ) error', My_Result );
                   {$EndIf}
                    Internal_Thread := My_Result;
                    Exit;
                  End;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Thread awakened' );
             {$EndIf}
             { Next check to see if the stop thread signal is activated }
              Stop_Result := Check_Signal_Semaphore( Stop_Thread ) = 0;
             { If not then do the operation }
              If Stop_Result
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Thread signaled to exit' );
                   {$EndIf}
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Thread starting process' );
                   {$EndIf}
                   { Reserve the structure for use }
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
                         {$EndIf}
                          Internal_Thread := My_Result;
                          Exit;
                        End;
                   { Signal back that the task is received }
                    My_Result := Post_Signal_Semaphore( Task_Caught );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting: Post_Signal_Semaphore( Task_Caught ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Task_Caught ) error', My_Result );
                         {$EndIf}
                          Internal_Thread := My_Result;
                          Exit;
                        End;
                   { Clear the task done semaphore }
                    My_Result := Reset_Signal_Semaphore( Task_Done );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting: Reset_Signal_Semaphore( Task_Done ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ThrdMng.' + Title + ': Reset_Signal_Semaphore( Task_Done ) error', My_Result );
                         {$EndIf}
                          Internal_Thread := My_Result;
                          Exit;
                        End;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' ... Starting Task...' );
                   {$EndIf}
                   { Do the task operation }
                    Task_Result := New_Task( New_Data );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' ... Finished Task, result is ', Task_Result );
                   {$EndIf}
                   { Signal that the task is complete }
                    My_Result := Post_Signal_Semaphore( Task_Done );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting: Post_Signal_Semaphore( Task_Done ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Task_Done ) error', My_Result );
                         {$EndIf}
                          Internal_Thread := My_Result;
                          Exit;
                        End;
                   { Release the structure from future use }
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ' exiting: Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
                         {$EndIf}
                          Internal_Thread := My_Result;
                          Exit;
                        End;
                   { Restore the original thread name }
                    My_Result := Register_Thread_Name( My_Name );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Register_Thread_Name error', My_Result );
                         {$EndIf}
                        End;
                  End;
            Until Stop_Result;
           { Signal that the task is complete }
            My_Result := Post_Signal_Semaphore( Task_Done );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting: Post_Signal_Semaphore( Task_Done ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Task_Done ) error', My_Result );
                 {$EndIf}
                  Internal_Thread := My_Result;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Thread manager structure - Start.

    This method initializes the thread manager
    structure and starts the thread.  It returns
    any error in the error variable.

*************************************************)

    Constructor Thread_Manager_Structure.Start( Stack_Size: LongInt; Var My_Result: Integer_Type );
      Const
        Title = 'Thread_Manager_Structure.Start';
      Var
        Flags: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { The entire stack must be committed only for certain compilers, but this is better }
        Flags := Commit_Entire_Stack;
       { Initialize the structure }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Semaphore_Object_Type.Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Set up the semaphores }
        My_Result := Start_Signal_Semaphore( Go_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Start_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Start_Signal_Semaphore( Task_Done, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Task_Done ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Start_Signal_Semaphore( Task_Done ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Start_Signal_Semaphore( Task_Caught, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Start_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Start_Signal_Semaphore( Stop_Thread, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Start_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Start_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize the variables }
        Identity := Identifier;
        New_Task := Nil;
        New_Data := Nil;
        Task_Result := Not_Finished;
        Next_Thread := Nil;
        The_Stack_Size := 0;
       { Start the thread }
        My_Result := Spawn_Thread( Thread_Handle,
                                  {$IfDef VirtualPascal}
                                   Internal_Thread,
                                  {$Else}
                                   @Internal_Thread,
                                  {$EndIf}
                                   @Self, Flags, Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SpawnThread error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': SpawnThread error', My_Result );
             {$EndIf}
              Exit;
            End;
        The_Stack_Size := Stack_Size;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Thread manager structure - Finish.

    This method decommissions the thread and stop
    the thread system as safely as possible.

*************************************************)

    Destructor Thread_Manager_Structure.Finish;
      Const
        Title = 'Thread_Manager_Structure.Finish';
      Var
       {$IfDef FreePascal}
        My_Result: LongInt;
       {$EndIf}
        Thread_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify that the structure is valid }
        If Identity <> Identifier
          then
            Begin
              My_Result := Out_Of_Range;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Identity error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Identity error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Signal to the thread to exit }
        My_Result := Post_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the thread, if suspended }
        My_Result := Post_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Wait for the thread to finish }
        Thread_Result := 0;
        My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Wait_Thread_Done error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Dispose of the semaphores }
        My_Result := End_Signal_Semaphore( Task_Caught );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': End_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := End_Signal_Semaphore( Task_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Task_Done ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': End_Signal_Semaphore( Task_Done ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := End_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': End_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := End_Signal_Semaphore( Stop_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': End_Signal_Semaphore( Stop_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Reinitialize the variables }
        Identity := 0;
        New_Task := Nil;
        New_Data := Nil;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Dispose of the structure }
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
              Error_Dialog( 'ThrdMng.' + Title + ': Semaphore_Object_Type.Uninitialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Thread manager structure - Start task.

    This method sets up the thread to perform the
    task and wait's until the thread has gotten
    it.  It returns zero if successful.

*************************************************)

    Function Thread_Manager_Structure.Start_Task( Task: Thread_Task_Type; Data: Pointer; Simulate: Boolean ): LongInt;
      Const
        Title = 'Thread_Manager_Structure.Start_Task';
      Var
        Test_Task: Pointer absolute Task;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify that the structure is valid }
        If Identity <> Identifier
          then
            If Simulate
              then
                Begin
                 {$IfDef SpeedPascal}
                  Beep( 2000, 1 );
                 {$EndIf}
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Manager not initialized, attempting simulation' );
                 {$EndIf}
                  My_Result := Task( Data );
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Simulation result is', My_Result );
                 {$EndIf}
                  Start_Task := My_Result;
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' finished' );
                 {$EndIf}
                  Exit;
                End
              else
                Begin
                  My_Result := Out_Of_Range;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Identity error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ThrdMng.' + Title + ': Identity error', My_Result );
                 {$EndIf}
                  Start_Task := My_Result;
                  Exit;
                End;
       { Reserve the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Start_Task := My_Result;
              Exit;
            End;
       { Load up the task pointer and data into the structure }
        If Test_Task <> Nil
          then
            Begin
              New_Task := Task;
              New_Data := Data;
              Task_Result := Not_Finished;
            End;
       { Set up the signal to verify }
        My_Result := Reset_Signal_Semaphore( Task_Caught );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
              Start_Task := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Signal that the thread can go }
        My_Result := Post_Signal_Semaphore( Go_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Post_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Post_Signal_Semaphore( Go_Thread ) error', My_Result );
             {$EndIf}
              Start_Task := My_Result;
              My_Result := Release_Fast;
              Exit;
            End;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Start_Task := My_Result;
              Exit;
            End;
       { Wait for the thread to signal that it caught the task }
        My_Result := Wait_Signal_Semaphore( Task_Caught );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Wait_Signal_Semaphore( Task_Caught ) error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Start_Task := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread manager structure - Get task result.

    This method gets the result from the last task done by
    the thread.   Please note that there is no guarantee
    that the last task was done by the calling thread.  It
    will return a negative error if the function generated
    an error.

***********************************************************)

    Function Thread_Manager_Structure.Get_Task_Result: LongInt;
      Const
        Title = 'Thread_Manager_Structure.Get_Task_Result';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify that the structure is valid }
        If Identity <> Identifier
          then
            Begin
              My_Result := Out_Of_Range;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Identity error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Identity error', My_Result );
             {$EndIf}
              Get_Task_Result := -My_Result;
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Get_Task_Result := -My_Result;
              Exit;
            End;
       { Retrieve the result of the thread }
        Get_Task_Result := Task_Result;
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Get_Task_Result := -My_Result;
              Exit;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Thread manager structure - Wait Until Done.

    This method waits until the thread task is done then
    will return the result back to the calling thread.  It
    returns a negative error code if the function has it's
    own error.

***********************************************************)

    Function Thread_Manager_Structure.Wait_Until_Done( Loop_Count: LongInt ): LongInt;
      Const
        Title = 'Thread_Manager_Structure.Wait_Until_Done';
      Var
        Counter,
        My_Result,
        My_Task_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Verify that the structure is valid }
        If Identity <> Identifier
          then
            Begin
              My_Result := Out_Of_Range;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Identity error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Identity error', My_Result );
             {$EndIf}
              Wait_Until_Done := -My_Result;
              Exit;
            End;
       { First check and see if the thread is finished }
        My_Result := Wait_Signal_Semaphore( Task_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Wait_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Wait_Signal_Semaphore error', My_Result );
             {$EndIf}
              Wait_Until_Done := -My_Result;
              Exit;
            End;
       { Otherwise we wait in a loop until it's ready }
        Counter := Loop_Count;
        Repeat
         { Lock the structure }
          My_Result := Reserve_Fast;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
               {$EndIf}
                Wait_Until_Done := -My_Result;
                Exit;
              End;
         { Retrieve the result of the thread }
          My_Task_Result := Task_Result;
         { Release the structure }
          My_Result := Release_Fast;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
               {$EndIf}
               {$IfDef ErrorDialog}
                Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
               {$EndIf}
                Wait_Until_Done := -My_Result;
                Exit;
              End;
          If My_Task_Result = Not_Finished
            then
              Delay( Wait_Time );
          Dec( Counter );
        Until ( My_Task_Result <> Not_Finished ) or ( Counter <= 0 );
       { Set the return code }
        Wait_Until_Done := My_Task_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Task_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread Creation.

    As previously defined.

***************************************)

    Function Thread_Creation( Var Thread: Thread_Manager_Pointer_Type; Stack_Size: LongInt ): LongInt;
      Var
        Found_Thread,
        Checked_Threads: Thread_Manager_Pointer_Type;
        My_Result: LongInt;

     (* This sub-procedure goes through the thread list and extracts a match
        if possible.  It places the unacceptable ones on the checked_threads
        list *)
      Procedure Get_Thread;
        Const
          Title = 'Thread_Creation.Get_Thread';
        Var
          Hold: Thread_Manager_Pointer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          While Thread_List <> Nil do
            If Thread_List^.The_Stack_Size >= Stack_Size
              then
                Begin
                 { We found an available thread with a good stack size }
                  Found_Thread := Thread_List;
                  Thread_List := Thread_List^.Next_Thread;
                  Found_Thread^.Next_Thread := Nil;
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, thread found!' );
                 {$EndIf}
                  Exit;
                End
              else
                Begin
                 { Let's continue through the list }
                  Hold := Thread_List;
                  Thread_List := Hold^.Next_Thread;
                  Hold^.Next_Thread := Checked_Threads;
                  Checked_Threads := Hold;
                End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure restores the checked_Thread list back to the
        normal thread list *)
      Procedure Restore_Threads;
        Const
          Title = 'Thread_Creation.Restore_Threads';
        Var
          Hold: Thread_Manager_Pointer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          While Checked_Threads <> Nil do
            Begin
             { Remove the topmost thread off of the list }
              Hold := Checked_Threads;
              Checked_Threads := Hold^.Next_Thread;
             { Place the thread back on the normal thread list }
              Hold^.Next_Thread := Thread_List;
              Thread_List := Hold;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Thread_Creation';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the unit semaphore }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Thread_Creation := My_Result;
              Exit;
            End;
       { Initialize the variables }
        Found_Thread := Nil;
        Checked_Threads := Nil;
       { Search the thread list for a matching thread }
        Get_Thread;
       { Check the results... }
        If Found_Thread <> Nil
          then
            Begin
             { We found a match, we'll return that thread to the caller }
              Thread := Found_Thread;
              Thread_Creation := 0;
            End
          else
            Begin
             { Create a new thread since there aren't any available }
              Thread := Nil;
             {$IfDef Old}
              New( Thread, Start( Stack_Size, My_Result ) );
             {$Else}
              Memory_Lock;
              New( Thread );
              Memory_Unlock;
              If Thread <> Nil
                then
                  Thread^.Start( Stack_Size, My_Result )
                else
                  My_Result := Memory_Allocation_Error;
             {$EndIf}
              Thread_Creation := My_Result;
            End;
       { Restore the checked threads back to the list }
        Restore_Threads;
       { Release the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Thread_Creation := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread Destruction.

    As previously defined.

***************************************)

    Function Thread_Destruction( Var Thread: Thread_Manager_Pointer_Type ): LongInt;
      Const
        Title = 'Thread_Destruction';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Wait until the thread is finished }
        My_Result := Wait_Signal_Semaphore( Thread^.Task_Done );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Wait_Signal_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Wait_Signal_Semaphore error', My_Result );
             {$EndIf}
              Thread_Destruction := My_Result;
              Exit;
            End;
       { Lock the thread }
        My_Result := Thread^.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting: Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Thread_Destruction := My_Result;
              Exit;
            End;
       { Lock the unit semaphore }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Thread_Destruction := My_Result;
              My_Result := Thread^.Release_Fast;
              Exit;
            End;
       { Set the return code }
        Thread_Destruction := 0;
       { Put the thread on the thread list }
        Thread^.Next_Thread := Thread_List;
        Thread_List := Thread;
       { Release the thread }
        My_Result := Thread^.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Thread_Destruction := My_Result;
            End;
        Thread := Nil;
       { Release the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Thread_Destruction := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread Assign Task.

    As previously defined.

***************************************)

    Function Thread_Assign_Task( Var Thread: Thread_Manager_Pointer_Type; Task: Thread_Task_Type;
                                 Data: Pointer; Simulate: Boolean ): LongInt;
      Const
        Title = 'Thread_Assign_Task';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { use the unit semaphore to prevent thread conflicts }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Thread_Assign_Task := My_Result;
              Exit;
            End;
       { Start the task }
        My_Result := Thread^.Start_Task( Task, Data, Simulate );
       { Set the return code }
        Thread_Assign_Task := My_Result;
       { Release the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Wait Task Finished.

    As previously defined.

***************************************)

    Function Wait_Task_Finished( Var Thread: Thread_Manager_Pointer_Type; Var Thread_Result: LongInt ): LongInt;
      Const
        Title = 'Wait_Task_Finished';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Wait until the thread is finished with the task }
        My_Result := Thread^.Wait_Until_Done( Max_Loops );
        If My_Result < 0
          then
            Begin
              Thread_Result := 0;
              Wait_Task_Finished := -My_Result;
            End
          else
            Begin
              Thread_Result := My_Result;
              Wait_Task_Finished := 0;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure returns any resources
    that the program is using back to
    the system.

***************************************)

    Procedure Uninitialize; Far;
      Var
        Thread_Pointer: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       { Restore overriden exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'ThrdMng.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { End the unit semaphore }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'ThrdMng.Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       { Clear the thread list }
        While Thread_List <> Nil do
          Begin
           { Get the top of the list }
            Thread_Pointer := Thread_List;
           { Assign the top of the next to the next down }
            Thread_List := Thread_Pointer^.Next_Thread;
           {$IfDef FreePascal}
            Thread_Pointer^.Finish;
           {$Else}
            Thread_Pointer^.Finish( My_Result );
           {$EndIf}
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'Uninitialize: Finish error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'ThrdMng.Uninitialize: Finish error', My_Result );
                 {$EndIf}
                  My_Result := 0;
                End;
           { Return the memory back to the system }
            Memory_Lock;
            Dispose( Thread_Pointer );
            Memory_Unlock;
          End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'ThrdMng.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure allocates resources
    from the system for the program.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize the thread list }
        Thread_List := Nil;
       { Chreate the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'ThrdMng.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Put new exit procedure in the exit chain }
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
    WriteOut( 'ThrdMng starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'ThrdMng.txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'ThrdMng finished' );
   {$EndIf}
  End.


