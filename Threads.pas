(*****************************************************************************

  Threads
    Unit version 3.20

  This unit holds the basis of the thread routines.

  Purpose:
    To provide standard thread routines needed for programming on a multi-
      threaded operating system.

  How it works!
    This unit attempts to make the thread mechanism consistant across all the
      platforms and centralizes the code related to threads.

  Features:
    Handles the internals of thread management independent of the under-
      lying operating system.
    Ensures the underlying OS/2 concept of critical sections in which only one
      thread can be using at a single time and the thread is insured that it
      won't be cut off while it's inside.

  Warnings:
    No error handling internally, the program must handle them outside this
      unit. - This ensures that the program will be able to take care of
      affairs before it has to generate a run-time error.
    Virtual Pascal's BeginThread is implemented wrong in Windows, so this unit
      attempts to bypass it.
    While Freezing and Thawing threads are never encouraged, in SMP-OS/2 some-
      times it freezes the program completely, UNP-OS/2 doesn't appear to have
      this problem.
    Freezing and Thawing a thread in Posix is currently unsupported due to the
      fact that the system doesn't only send the signal to the specified
      thread, but to all the threads in the program including the main thread.
      Obviously, this proved to be disasterous.

  Versions:
    1.00 - Original version.
    1.01 - Updated code to disable range checking for Free Pascal.
    1.02 - Added support for Linux.
    1.03 - Added additional functions and safety code.
    1.04 - Attempted to fix freeze problem in SMP-OS/2 but failed, possibly
           an internal operating system bug. (OS/2 4.5)
    1.10 - Updated code to support Windows.
    2.00 - complete overhall of code to fix OS/2's reuse problem.
    2.01 - Updated code to compile with Sibyl and Delphi.
    2.10 - Updated code to support Windows64.
    2.11 - Updated code to fix elusive Multi-thread memory allocation problem.
    2.20 - Updated code to support newer version of Free Pascal.
    2.30 - Updated code to support 64 bit version of Linux.
    2.31 - Minor tweaks for debugging purposes.
    2.32 - Updated code to always commit entire stack in OS/2 to avoid random
           inexplicable thread failures.
    2.33 - Updated code for tracing.
    2.40 - Added routine for relinquishing thread time.
    3.00 - Added code for registering thread names and other improvements.
    3.10 - Updated code to disable Freeze_Thread in OS/2 due to SMP locking
           issue.
    3.11 - Updated code to deal with FreePascal OS/2 stack commitment problem.
    3.20 - Updated code for Arm64.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Turbo Pascal versions 5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Sibyl version 2.0+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Heiku (32)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  Copyright 2023, 2019-2021, 2015-2017, 2003 by Paul Renaud.

  Dedication:
    To Jesus Christ, Humanity's Saviour.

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

Unit Threads;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up the unit for overlay }
   {$EndIf}

    Const
     { These flags define how the thread is to be started,
       please note that they don't all work in every operating system and
       are ignored if the operating system doesn't support them }
      Start_Suspended = 1;
      Commit_Entire_Stack = 2;
      Start_Detached = 4;

    Type
     { This defines the thread function type }
     {$IfNDef Ver40}
      Thread_Function_Type = Function( P: Pointer ): LongInt;
     {$Else}
      Thread_Function_Type = Pointer;
     {$EndIf}

     { This defines the range of priorities }
      Priority_Range = ( Low, Medium, High );

     { This defines the thread handle type }
      Thread_Handle_Type = Pointer;

(***************************************

  Function:  Spawn thread.

    This function attempts to start the
    given function in its own thread.
    It returns a non-zero error code if
    it fails.

***************************************)

    Function Spawn_Thread( Var Thread_Handle: Thread_Handle_Type; Thread_Function: Thread_Function_Type;
                           Parameter: Pointer; Flags, Stack_Size: LongInt ): LongInt;

(***************************************

  Function:  Wait thread done.

    This function waits until the thread
    is done before returning.  It will
    reset the handle and return the
    thread's error code.  The function
    returns zero if successful.

   Note:
    In Windows, this routine also will
      dispose of the thread handle to
      reclaim the resources it use.

***************************************)

    Function Wait_Thread_Done( Var Thread_Handle: Thread_Handle_Type; Var Thread_Result: LongInt ): LongInt;

(***************************************

  Function:  Freeze thread.

    This function attempts to stop the
    execution of a thread temporary.  If
    successful the thread will remain in
    an inactive state until it's
    counterpart is called.  This
    function also ensures that the
    thread isn't in a critical section
    when the thread is frozen, exactly
    like in OS/2.  It returns a non-zero
    error code if it fails.

***************************************)

    Function Freeze_Thread( Thread_Handle: Thread_Handle_Type ): LongInt;

(***************************************

  Function:  Thaw thread.

    This function attempts to start the
    execution of a frozen thread.  If
    successful the thread will go into
    an active state, but not necessarily
    immediately.  It returns a non-zero
    error code if it fails.

***************************************)

    Function Thaw_Thread( Thread_Handle: Thread_Handle_Type ): LongInt;

(***************************************

  Function:  Slay thread.

    This function attempts to stop and
    destroy a thread immediately.  It
    also ensures that the thread isn't
    inside a critical section when it's
    invoked so that, like OS/2, the
    thread can be ensured not to be cut-
    off in a very important section of
    code. It returns zero if successful.

   Notes...
     It can be very harmful to slay a
     thread if you don't take pre-
     cautions to ensure the thread isn't
     in the middle of something
     important when you slay it.  The
     use of the critical section from
     the Semaphore unit is encouraged.

    Whenever possible, this routine will
      attempt to return the resources
      back to the system.

***************************************)

    Function Slay_Thread( Var Thread_Handle: Thread_Handle_Type ): LongInt;

(***************************************

  Function:  Change thread priority.

    This function attempts to alter the
    scheduling priority of a thread to
    the specified value.  Sending a
    handle value of nil sets the entire
    process to the given value.

***************************************)

    Function Change_Thread_Priority( Thread_Handle: Thread_Handle_Type; Priority: Priority_Range; Value: ShortInt ): LongInt;

(***************************************

  Function:  Get thread identity

    This function attempts to return to
    the current thread it's
    identification number.  It returns a
    zero if this isn't supported.

   Notes...
    I can't seem to find a appropriate
      system call that works properly in
      ALL versions of Windows.

***************************************)

    Function Get_Thread_Identity: LongInt;

(***************************************

  Function:  Relinquish time.

    This function yields the remainder
    of the thread's alocated time to
    another.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Relinquish_Time: LongInt;

(***************************************

  Function:  Register thread name.

    This function attempts to register a
    name for the thread so that it can
    be used if needed.  If the thread
    already has a name, the name will be
    changed. It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Register_Thread_Name( New_Name: String ): LongInt;

(***************************************

  Function:  Get thread name.

    This function attempts to retreive
    the registered name for a thread.
    It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Get_Thread_Name( Var Thread_Name: String ): LongInt;

{----------------------------------------------------------------------------}

  Implementation

   { Adds additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

   { Determines the system calls the semaphore unit will use under linux }
    {$IfDef Linux}
      {$IfDef FreePascal}
        {$Define FPOther}
      {$Else}
        {$S-} {Turn off stack checking for threads}
        {$Define Posix}  { Posix has no good mechanism for freezing and thawing seperate threads }
        {$Undef System5}
      {$EndIf} {FP}
    {$EndIf} {Lnx}

   { This option allows the thread freezing code }
    {$UnDef AllowFreeze}

    Uses
      ECodes,
     {$IfDef BeOS}
      BeKernel,
       {$UnDef ErrorDialog}  { BeOS version of error dialog not yet working }
     {$EndIf} {BeOS}
     {$IfDef Linux}
     {$IfDef FreePascal}
      CThreads,
      CTypes,
     {$EndIf} {FP}
      LinuxAPI,
     {$EndIf} {Lnx}
     {$IfDef MSDOS}
      DOS,
     {$EndIf}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      BseDOS,
      BseErr,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      OS2Def,
      DosCalls,
     {$EndIf} {FP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfDef Win95}
      WinBase,
     {$Else}
      Windows,
     {$EndIf} {W95}
     {$EndIf} {Win}
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfNDef MSDOS}
     {$IfNDef SpeedPascal}
      SysUtils,  { Needed for exception management }
     {$EndIf} {SP}
     {$EndIf} {DOS}
      MemLock,
      Semaphor,
      TName;

   { Defines far calls for early versions of Turbo Pascal }
    {$IfDef MSDOS}
     {$F+}
    {$EndIf}

    Const
     {$IfDef FreePascal}
      DCWW_Wait = 0;
      DCWW_NoWait = 1;
      {$R-}  { Disable range checking for Free Pascal compiler }
     {$EndIf} {FP}
     {$IfDef WindowsAll}
      Thread_Terminated = 1;
     {$IfDef Win95}
      Error_Invalid_Handle = 94;
     {$EndIf} {Win95}
     {$EndIf} {Win}
     { Defines the minimum stack size for linux }
     {$IfDef Arm64}
      Minimum_Stack_Size = 131584;
     {$Else}
      Minimum_Stack_Size = 16384;
     {$EndIf} {Arm64}

     { Defines an identifier to check for valid input }
      Identifier = 9998421;

    Type
     { Redefines the longword for certain compilers }
     {$IfDef VirtualPascal}
      LongWord = LongInt;
     {$EndIf}
     {$IfDef TurboPascal}
      LongWord = LongInt;
     {$EndIf}

     { Defines the structure used to hold thread information }
      Thread_Information_Type = Object( Semaphore_Object_Type )
                                 {$IfDef Posix}
                                  My_Handle: PThread_T;
                                 {$Else}
                                 {$IfDef FPOther}
                                  My_Handle: TThreadID;
                                 {$Else}
                                  My_Handle: LongWord;
                                 {$EndIf}
                                 {$EndIf}
                                  My_Thread_Function: Thread_Function_Type;
                                  My_Thread_Parameter: Pointer;
                                 {$IfDef System5}
                                  My_Stack_Pointer: Pointer;
                                  My_Stack_Size: LongInt;
                                 {$EndIf}
                                  My_Thread_Result: LongInt;
                                  Identity: LongWord;
                                  Active: Boolean;
                                End;
     { Defines a pointer to the thread information structure }
      Thread_Information_Pointer = ^Thread_Information_Type;

     {$IfDef FPOther}
      Thread_Result = PtrInt;
     {$Else}
     {$IfDef CPU64}
      Thread_Result = Int64;
     {$Else}
      Thread_Result = LongInt;
     {$EndIf} {CPU64}
     {$EndIf} {FPOther}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}
{$IfNDef MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread shell.

    This function defines the thread
    shell.

***************************************)

    Function Thread_Shell( P: Pointer ): LongInt;
     {$IfDef FreePascal} CDecL; {$EndIf}
     {$IfDef Delphi} STDCall; {$EndIf}
     {$IfDef VirtualPascal} {$IfDef Linux} Cdecl; {$EndIf} {$EndIf} Far;
      Const
        Title = 'Thread_Shell';
      Var
        My_Data: Thread_Information_Pointer absolute P;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for no parameters }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Threads.' + Title + ': Invalid pointer error', Invalid_Pointer );
             {$EndIf}
              Thread_Shell := Invalid_Pointer;
              Exit;
            End;
        With My_Data^ do
          Begin
           { Check for invalid parameters }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Threads.' + Title + ': Invalid Structure error', Out_Of_Range );
                 {$EndIf}
                  Thread_Shell := Out_Of_Range;
                  Exit;
                End;
           {$IfDef FreePascal}
           { Perform the task }
            My_Thread_Result := My_Thread_Function( My_Thread_Parameter );
           {$Else}
            Try
             { Perform the task }
              My_Thread_Result := My_Thread_Function( My_Thread_Parameter );
            Except
             {$IfDef SpeedPascal}
              On EGPFault do
                Raise;
              On EPageFault do
                Raise;
              On EStackFault do
                Raise;
             {$Else}
              On EAccessViolation do
                Raise;
              On EStackOverflow do
                Raise;
             {$EndIf} {SP}
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Exception Occured!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Threads.' + Title + ': Exception Occured!', Exception_Occured );
                 {$EndIf}
                  My_Thread_Result := Exception_Occured;
                  Raise;
                End;
            End;
           {$EndIf} {FP}
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ':  My_Thread_Function result is', My_Thread_Result );
           {$EndIf}
           { Set the return code }
            Thread_Shell := My_Thread_Result;
           { Signal inactive }
            Active := False;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thread shell 2.

    This function defines the thread
    shell.

***************************************)

    Function Thread_Shell2( P: Pointer ): Thread_Result; Far;
      Const
        Title = 'Thread_Shell2';
      Var
        My_Data: Thread_Information_Pointer absolute P;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Thread_Shell2 := 0;
       { Check for no parameters }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Threads.' + Title + ': Invalid pointer error', Invalid_Pointer );
             {$EndIf}
              Thread_Shell2 := Invalid_Pointer;
             {$IfDef FPOther}
              EndThread( Invalid_Pointer );
             {$Else}
              Exit;
             {$EndIf}
            End;
        With My_Data^ do
          Begin
           { Check for valid parameters }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Threads.' + Title + ': Invalid structure error', Invalid_Pointer );
                 {$EndIf}
                  Thread_Shell2 := Out_Of_Range;
                 {$IfDef FPOther}
                  EndThread( Out_Of_Range );
                 {$Else}
                  Exit;
                 {$EndIf}
                End;
           {$IfDef FreePascal}
           { Perform the task }
            My_Thread_Result := My_Thread_Function( My_Thread_Parameter );
           {$Else}
            Try
             { Perform the task }
              My_Thread_Result := My_Thread_Function( My_Thread_Parameter );
            Except
             {$IfDef SpeedPascal}
              On EGPFault do
                Raise;
              On EPageFault do
                Raise;
              On EStackFault do
                Raise;
             {$Else}
              On EAccessViolation do
                Raise;
              On EStackOverflow do
                Raise;
             {$EndIf} {SP}
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Exception Occured!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Threads.' + Title + ': Exception Occured!', Exception_Occured );
                 {$EndIf}
                  My_Thread_Result := Exception_Occured;
                  Raise;
                End;
            End;
           {$EndIf} {FP}
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ':  My_Thread_Function result is', My_Thread_Result );
           {$EndIf}
           { Signal inactive }
            Active := False;
           { Set the return code }
            Thread_Shell2 := My_Thread_Result;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Spawn thread.

    As previously defined.

***************************************)

    Function Spawn_Thread( Var Thread_Handle: Thread_Handle_Type; Thread_Function: Thread_Function_Type;
                           Parameter: Pointer; Flags, Stack_Size: LongInt ): LongInt;
      Const
        Title = 'Spawn_Thread';
      Var
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
       {$IfDef FPOther}
        Thread_Result: TThreadID;
       {$EndIf}
        Start_Flags: LongInt;
       {$IfDef WindowsAll}
       {$IfDef Windows64}
        Thread_Id: TThreadID;
       {$Else}
        Thread_Id: LongWord;
       {$EndIf} {Win64}
       {$EndIf} {Win}
        My_Result: Integer_Type;

     (* This sub-function does the posix thread *)
      Function Do_Posix_Thread: LongInt;
        Const
          Title = 'Spawn_Thread.Do_Posix_Thread';
        Var
         {$IfDef Posix}
          Thread_Attribute: PThread_Attr_T;
         {$EndIf}
          My_Result,
          Loop_Count: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize return code }
          Do_Posix_Thread := 0;
         {$IfDef Posix}
         { Initialize the thread attribute }
          My_Result := PThread_Attr_Init( Thread_Attribute );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, PThread_Attr_Init error', My_Result );
               {$EndIf}
                Do_Posix_Thread := My_Result;
                Exit;
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Attempting Posix thread.' );
         {$EndIf}
         { Set up the thread for starting suspended }
          If ( Flags and Start_Suspended ) <> 0
            then
              Begin
               { Currently, I don't think there is a way to do this in posix }
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, not able to start suspended' );
               {$EndIf}
                Do_Posix_Thread := EInval;
                Exit;
              End;
         { Set up the thread stack size }
          If Stack_Size > 0
            then
              Begin
               { Make the stack size at least the minimum }
                If Stack_Size < PThread_Stack_Min
                  then
                    Stack_Size := PThread_Stack_Min;
               { Attempt to find a suitable stack size }
                Loop_Count := 1000;
                Repeat
                  My_Result := PThread_Attr_SetStackSize( Thread_Attribute, Stack_Size );
                  Inc( Stack_Size, 2048 );
                  Dec( Loop_Count );
                Until ( My_Result = 0 ) or ( Loop_Count <= 0 );
               { Check for an error }
                If My_Result = 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Thread stack size is', Stack_Size - 2048 );
                     {$EndIf}
                    End
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + 'exiting, PThread_Attr_SetStackSize error', My_Result );
                     {$EndIf}
                      Do_Posix_Thread := My_Result;
                      Exit;
                    End;
              End;
        { Set up the thread for starting joinable or detached }
          If ( Flags and Start_Detached ) = 0
            then
              My_Result := PThread_Attr_SetDetachState( Thread_Attribute, PThread_Create_Joinable )
            else
              My_Result := PThread_Attr_SetDetachState( Thread_Attribute, PThread_Create_Detached );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + 'exiting, PThread_Attr_SetDetachState error', My_Result );
               {$EndIf}
                Do_Posix_Thread := My_Result;
                Exit;
              End;
         { Start the thread }
          With Thread_Pointer^ do
            Begin
              My_Result := PThread_Create( My_Handle, @Thread_Attribute,
                                          {$IfDef VirtualPascal}
                                           Thread_Shell, Thread_Pointer );
                                          {$Else}
                                           @Thread_Shell, Thread_Pointer );
                                          {$EndIf}
              If My_Result = 0
                then
                  Active := True
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': PThread_Create error', My_Result );
                   {$EndIf}
                  End;
            End;
         { Set the return code}
          Do_Posix_Thread := My_Result;
         { Dispose of the the thread attribute, we don't need it anymore }
          My_Result := PThread_Attr_Destroy( Thread_Attribute );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': PThread_Attr_Destroy error', My_Result );
               {$EndIf}
                Do_Posix_Thread := My_Result;
              End;
         {$EndIf} {Poxix}
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Spawn_Thread := Not_Supported;
       { Allocate memory for the thread }
        Memory_Lock;
        New( Thread_Pointer );
        Memory_Unlock;
        If Thread_Pointer = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of memory' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Threads.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Spawn_Thread := Out_Of_Memory;
              Exit;
            End;
       { Initialize values }
        My_Result := 0;
        Thread_Pointer^.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
              Spawn_Thread := My_Result;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Threads.' + Title + ': Thread_Pointer.Initialization error', Out_Of_Memory );
             {$EndIf}
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
           { Set up parameters }
            Identity := Identifier;
            Active := False;
            My_Handle := 0;
            My_Thread_Function := Thread_Function;
            My_Thread_Parameter := Parameter;

           { Start the thread }

           {$IfDef BeOS}
            My_Handle := BeKernel.Spawn_Thread( @Thread_Shell, Nil, B_Normal_Priority, Thread_Pointer );
            If LongInt( My_Handle ) < LongInt( B_No_Error )
              then
                Begin
                  My_Result := My_Handle;
                  My_Handle := 0;
                End
              else
                Begin
                  If ( Flags and Start_Suspended ) <> 0
                    then
                      My_Result := 0
                    else
                      My_Result := Resume_Thread( My_Handle );
                  Active := True;
                End;
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := Not_Supported;
           {$EndIf}

           {$IfDef OS2}
            Start_Flags := 0;
            If ( Flags and Start_Suspended ) <> 0
              then
                Start_Flags := Start_Flags or $1;
           { This avoids a lot of waisted debugging time when it doesn't work right. }
            Start_Flags := Start_Flags or $2; { Set flag to commit entire stack at beginning }
           {$IfDef VirtualPascal}
           { Using DosCreateThread will not work properly in Virtual Pascal OS/2 }
            My_Result := BeginThread( Nil, Stack_Size, Thread_Shell, Thread_Pointer, Start_Flags, My_Handle );
           {$Else}
           {$IfDef FreePascal}
           { We have to commit the entire stack for FreePascal because the exception handler is faulty }
            If BeginThread( Nil, Stack_Size, @Thread_Shell2, Thread_Pointer, Start_Flags, My_Handle ) = 0
              then
                My_Result := Out_Of_Memory { Or Out of Threads }
              else
                My_Result := 0;
           {$Else}
            My_Result := DosCreateThread( My_Handle, @Thread_Shell, Thread_Pointer, Start_Flags, Stack_Size );
           {$EndIf} {FP}
           {$EndIf} {VP}
            If My_Result = 0
              then
                Active := True;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': DosCreateThread result is', My_Result );
           {$EndIf}
           {$EndIf} {OS/2}

           {$IfDef Posix}
            My_Result := Do_Posix_Thread;
           {$EndIf} {Posix}

           {$IfDef System5}
            My_Stack_Size := 0;
            My_Stack_Pointer := Nil;
{t}         If ( Flags and Start_Suspended ) <> 0
{t}           then
{t}             Begin
{t}              { I don't think this operation system supports starting a thread in the suspended state }
{t}               Spawn_Thread := EInval;
{t}               Exit;
{t}             End;
           { First attempt to get the stack memory }
            GetMem_Lock( My_Stack_Pointer, Stack_Size );
            If My_Stack_Pointer <> Nil
              then
                Begin
                  My_Stack_Size := Stack_Size;
                 { Start the thread }
                  Start_Flags := Clone_VM or Clone_FS or Clone_Files or Clone_SigHand;
                 {$IfDef FreePascal}
                  My_Handle := Clone( @Thread_Shell, My_Stack_Pointer + My_Stack_Size, Start_Flags, Thread_Pointer );
                 {$Else}
                  My_Handle := Clone( Thread_Shell, My_Stack_Pointer + My_Stack_Size, Start_Flags, Thread_Pointer );
                 {$EndIf}
                  If My_Handle = -1
                    then
                      Begin
                       { Free the allocated memory and exit with an error code }
                        My_Handle := 0;
                        FreeMem_Lock( My_Stack_Pointer, My_Stack_Size );
                        My_Stack_Size := 0;
                        My_Stack_Pointer := Nil;
                        My_Result := Get_ErrNo;
                      End
                    else
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + '--- Using System5 Clone Threads ---' );
                       {$EndIf}
                       { Return okay to the program }
                        Active := True;
                        My_Result := 0;
                      End;
                End
              else
                Begin
                 { Stack allocation error, exit with an error code }
                  My_Result := ENoMem;
                End;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            Start_Flags := 0;
            If ( Flags and Start_Suspended ) <> 0
              then
                Start_Flags := Start_Flags or Create_Suspended;
           { The Virtual Pascal version of BeginThread doesn't return the needed thread handle,
             so it can't be used }
           {$IfDef FreePascal}
            My_Handle := BeginThread( Nil, Stack_Size, @Thread_Shell2, Thread_Pointer, Start_Flags, Thread_ID );
           {$Else}
            My_Handle := CreateThread( Nil, Stack_Size, @Thread_Shell, Thread_Pointer, Start_Flags, Thread_ID );
           {$EndIf} {FP}
            If My_Handle = 0
              then
                Begin
                  My_Result := GetLastError;
                  Case My_Result of
                    8:
                      Begin
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'Threads.' + Title +
                                      ': CreateThread: No resources available for thread!', My_Result );
                       {$EndIf}
                      End;
                    else
                      Begin
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'Threads.' + Title + ': CreateThread error', My_Result );
                       {$EndIf}
                      End;
                  End; {case}
                End
              else
                Begin
                  My_Result := 0;
                  Active := True;
                End;
           {$EndIf} {Win}

           {$IfDef FPOther}
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' --- Using FreePascal thread routines! ---' );
           {$EndIf}
           { Adjust stack size to head off problems }
            If Stack_Size < Minimum_Stack_Size
              then
                Stack_Size := Minimum_Stack_Size;
           { Start the thread }
            Thread_Result := BeginThread( @Thread_Shell2, Thread_Pointer, My_Handle, Stack_Size );
            If Thread_Result = 0
              then
                Begin
                  My_Result := ESrch;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': BeginThread error', My_Result );
                 {$EndIf}
                  Case My_Result of
                    8:
                      Begin
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'Threads.' + Title + ': BeginThread: No resources available!', My_Result );
                       {$EndIf}
                      End;
                    else
                      Begin
                       {$IfDef ErrorDialog}
                        Error_Dialog( 'Threads.' + Title + ': BeginThread error', My_Result );
                       {$EndIf}
                      End;
                  End; {case}
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': BeginThread successful!', My_Handle );
                 {$EndIf}
                  My_Result := 0;
                  Active := True;
                End;
           {$EndIf} {FPOther}

          End;
       { Set the return code }
        Spawn_Thread := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Wait thread done.

    As previously defined.

***************************************)

    Function Wait_Thread_Done( Var Thread_Handle: Thread_Handle_Type; Var Thread_Result: LongInt ): LongInt;
      Const
        Title = 'Wait_Thread_Done';
      Var
       {$IfDef BeOS}
        Thread_Exit_Value: LongInt;
       {$EndIf}
       {$IfDef System5}
        Status: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameter }
        If Thread_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid handle' );
             {$EndIf}
              Wait_Thread_Done := Invalid_Pointer;
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
           { Check for valid structure }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Thread_Pointer uninitialized' );
                 {$EndIf}
                  Wait_Thread_Done := Out_Of_Range;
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
                  Wait_Thread_Done := My_Result;
                  Exit;
                End;

           {$IfDef BeOS}
            If My_Handle <> 0
              then
                Begin
                 { Initialize the exit value }
                  Thread_Exit_Value := -1;
                 { Wait for thread to finish }
                  My_Result := Wait_For_Thread( My_Handle, Thread_Exit_Value );
                 { If the thread has already stopped, B_Bad_Thread_ID is returned }
                  If My_Result = LongInt( B_Bad_Thread_ID )
                    then
                      My_Result := B_Okay;
                 { If okay then reassign the handle }
                  If My_Result = B_Okay
                    then
                      My_Handle := 0;
                End
              else
                My_Result := LongInt( B_Bad_Thread_ID );
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := Not_Supported;
           {$EndIf}

           {$IfDef OS2}
            If My_Handle <> 0
              then
                If Active
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': starting wait...' );
                     {$EndIf}
                     {$IfDef FreePascal}
                      WaitForThreadTerminate( My_Handle, 0 );
                      My_Result := 0;
                      My_Handle := 0;
                     {$Else}
                      My_Result := DosWaitThread( My_Handle, DCWW_Wait );
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': DOSWaitThread returned', My_Result );
                     {$EndIf}
                     { If the thread was already finished, Error_Invalid_ThreadID can be returned, unless the system reused
                       the thread id. }
                      If My_Result = Error_Invalid_ThreadID
                        then
                          My_Result := No_Error;
                     { If okay then reassign the handle }
                      If My_Result = No_Error
                        then
                          My_Handle := 0;
                     {$EndIf} {FP}
                    End
                  else
                    Begin
                      My_Handle := 0;
                      My_Result := 0;
                    End
              else
                My_Result := Error_Invalid_ThreadID;
           {$EndIf} {OS/2}

           {$IfDef Posix}
            If My_Handle <> 0
              then
                Begin
                  My_Result := PThread_Join( My_Handle, Nil );
                  If My_Result = 0
                    then
                      My_Handle := 0;
                End
              else
                My_Result := Invalid_Pointer;
           {$EndIf} {Posix}

           {$IfDef System5}
            If My_Handle > 0
              then { Attempt to wait for the thread to end }
                If WaitPID( My_Handle, Status, WUntraced or __WClone ) = -1
                  then
                    Begin
                      My_Result := Get_ErrNo; {echild, eintr, einval}
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': WaitPID error', My_Result );
                     {$EndIf}
                    End
                  else
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': WaitPID successful' );
                     {$EndIf}
                      If My_Stack_Pointer <> Nil
                        then
                          Begin
                           { Release the stack space back to the system }
                            FreeMem_Lock( My_Stack_Pointer, My_Stack_Size );
                            My_Stack_Pointer := Nil;
                            My_Stack_Size :=  0;
                          End;
                     { Signal that the thread is finished }
                      My_Handle := 0;
                      My_Result := 0;
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': Finished stack release' );
                     {$EndIf}
                    End
              else
                My_Result := ESrch;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            If My_Handle <> 0
              then
                Begin
                  My_Result := WaitForSingleObject( My_Handle, Infinite );
                  If My_Result > 0
                    then
                      My_Result := GetLastError
                    else
                      If CloseHandle( My_Handle )
                        then
                          Begin
                            My_Result := 0;
                            My_Handle := 0;
                          End
                        else
                          My_Result := GetLastError;
                End
              else
                My_Result := Wait_Failed;
           {$EndIf} {Win}

           {$IfDef FPOther}
            If My_Handle <> 0
              then
                Begin
                  My_Result := WaitForThreadTerminate( My_Handle, 0 );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLnInt( Trace_File, Title + ' WaitForThreadTermineate error:', My_Result );
                       {$EndIf}
                      End;
                  My_Handle := 0;
{change}
                 { The return code may contain the thread result or the function error code,
                   but isn't reliable across different platforms }
                  My_Result := 0;
{change}
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' Nul handle error!' );
                 {$EndIf}
                  My_Result := Invalid_Pointer;
                End;
           {$EndIf} {FPOther}

            Wait_Thread_Done := My_Result;
            Active := False;
            Thread_Result := My_Thread_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Wait_Thread_Done := My_Result;
                  Exit;
                End;
          End;
       {$IfDef FreePascal}
        Thread_Pointer^.Finish;
        My_Result := Thread_Pointer^.Get_Error_Code;
       {$Else}
        Thread_Pointer^.Uninitialize( My_Result );
       {$EndIf}
        Memory_Lock;
        Dispose( Thread_Pointer );
        Memory_Unlock;
        Thread_Pointer := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Slay Thread.

    As previously defined.

***************************************)

    Function Slay_Thread( Var Thread_Handle: Thread_Handle_Type ): LongInt;
      Const
        Title = 'Slay_Thread';
      Var
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
       {$IfDef Posix}
        Return_Pointer: Pointer;
       {$EndIf}
       {$IfDef System5}
        Status: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameter }
        If Thread_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid handle' );
             {$EndIf}
              Slay_Thread := Invalid_Pointer;
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
           { Check for valid structure }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Thread_Pointer uninitialized' );
                 {$EndIf}
                  Slay_Thread := Out_Of_Range;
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
                  Slay_Thread := My_Result;
                  Exit;
                End;

           {$IfDef BeOS}
            If My_Handle <> 0
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                  My_Result := Kill_Thread( My_Handle );
                  Exit_Critical_Section;
                  If My_Result = B_Okay
                    then
                      My_Handle := 0;
                End
              else
                My_Result := LongInt( B_Bad_Thread_ID );
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := Not_Supported;
           {$EndIf}

           {$IfDef OS2}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Starting the kill...' );
                 {$EndIf}
                  Enter_Critical_Section;
                 {$IfDef VirtualPascal}
                  My_Result := KillThread( My_Handle );
                 {$Else}
                  My_Result := DosKillThread( My_Handle );
                 {$EndIf} {VP}
                  Exit_Critical_Section;
                  If My_Result = No_Error
                    then
                      My_Handle := 0;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': DosKillThread result is', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Error_Invalid_ThreadID;
           {$EndIf} {OS/2}

           {$IfDef Posix}
            Return_Pointer := Nil;
            If My_Handle <> 0
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                 { And signal the thread to quit }
                  My_Result := PThread_Cancel( My_Handle );
                  If My_Result = 0
                    then
                      My_Result := PThread_Join( My_Handle, Return_Pointer );
                 { Wait until the thread is rejoined before returning the critical section }
                  Exit_Critical_Section;
                { If My_Result = ESrch
                    then
                      My_Result := 0; }
                  My_Handle := 0;
                End
              else
                My_Result := ESrch;
           {$EndIf} {Posix}

           {$IfDef System5}
            If My_Handle <> 0
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                  If Kill( My_Handle, SigKill ) = 0
                    then { Attempt to wait for the thread to end }
                      If WaitPID( My_Handle, Status, WUntraced or __WClone ) = -1
                        then
                          My_Result := Get_ErrNo {echild, eintr, einval}
                        else
                          Begin
                           { Reclaim the stack memory }
                            FreeMem_Lock( My_Stack_Pointer, My_Stack_Size );
                            My_Stack_Pointer := Nil;
                            My_Stack_Size := 0;
                           { Signal that the thread is finished }
                            My_Handle := 0;
                            My_Result := 0;
                          End
                    else
                      My_Result := Get_ErrNo;
                  Exit_Critical_Section;
                End
              else
                My_Result := ESrch;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            IF My_Handle <> 0
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                  If TerminateThread( My_Handle, Thread_Terminated )
                    then
                      If CloseHandle( My_Handle )
                        then
                          Begin
                            My_Result := 0;
                            My_Handle := 0;
                          End
                        else
                          My_Result := GetLastError
                    else
                      My_Result := GetLastError;
                  Exit_Critical_Section;
                End
              else
                My_Result := Error_Invalid_Handle;
           {$EndIf} {Win}

           {$IfDef FPOther}
            If My_Handle <> 0
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                 { Kill the thread }
                  My_Result := KillThread( My_Handle );
                  Exit_Critical_Section;
                  My_Handle := 0;
                End
              else
                My_Result := Invalid_Pointer;
           {$EndIf} {FPOther}

            Slay_Thread := My_Result;
            Active := False;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Slay_Thread := My_Result;
                  Exit;
                End;
          End;
       {$IfDef FreePascal}
        Thread_Pointer^.Finish;
        My_Result := Thread_Pointer^.Get_Error_Code;
       {$Else}
        Thread_Pointer^.Uninitialize( My_Result );
       {$EndIf}
       { Release the memory }
        Memory_Lock;
        Dispose( Thread_Pointer );
        Memory_Unlock;
        Thread_Pointer := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Freeze Thread.

    As previously defined.

***************************************)

    Function Freeze_Thread( Thread_Handle: Thread_Handle_Type ): LongInt;
      Const
        Title = 'Freeze_Thread';
      Var
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
        My_Result: LongInt;
       {$IfDef OS2}
        Other_Result: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameter }
        If Thread_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid handle' );
             {$EndIf}
              Freeze_Thread := Invalid_Pointer;
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
           { Check for valid structure }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Thread_Pointer uninitialized' );
                 {$EndIf}
                  Freeze_Thread := Out_Of_Range;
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
                  Freeze_Thread := My_Result;
                  Exit;
                End;

           {$IfDef BeOS}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 { We must ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                  My_Result := Suspend_Thread( My_Handle );
                  Exit_Critical_Section;
                End
              else
                My_Result := LongInt( B_Bad_Thread_ID );
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := Not_Supported;
           {$EndIf}

           {$IfDef OS2}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Starting the freeze...' );
                 {$EndIf}
                  Enter_Critical_Section;
                 { This code may freeze the system in SMP-OS2 }
                 {$IfDef AllowFreeze}
                 {$IfDef FreePascal}
                  My_Result := SuspendThread( My_Handle );
                 {$Else}
                 {$IfDef VirtualPascal}
                  My_Result := SuspendThread( My_Handle );
                 {$Else}
                  Other_Result := DosEnterCritSec;
                  My_Result := DosSuspendThread( My_Handle );
                  If Other_Result = 0
                    then
                      Other_Result := DosExitCritSec;
                 {$EndIf} {VP}
                 {$EndIf} {FP}
                 {$Else}
                  My_Result := Not_Supported;
                 {$EndIf} {AllowFreeze}
                  Exit_Critical_Section;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': DosSuspendThread result is', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Error_Invalid_ThreadID;
           {$EndIf} {OS/2}

           {$IfDef Posix}
           { We must ensure that the thread isn't in a critical section }
            If Active and ( My_Handle <> 0 )
              then
                Begin
                  Enter_Critical_Section;
                 {$IfNDef Linux}
                  My_Result := PThread_Suspend( My_Handle );
                 {$Else}
                  My_Result := EAcces;
                 {$EndIf}
                  Exit_Critical_Section;
                End
              else
                My_Result := ESrch;
           {$EndIf} {Posix}

           {$IfDef System5}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 { Ensure that the thread isn't in a critical section }
                  Enter_Critical_Section;
                  If Kill( My_Handle, SigStop ) = 0
                    then
                      My_Result := 0
                    else
                      My_Result := Get_ErrNo;
                  Exit_Critical_Section;
                End
              else
                My_Result := ESrch;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 { Ensure that the thread isn't inside a critical section }
                  Enter_Critical_Section;
                  My_Result := SuspendThread( My_Handle );
                  If My_Result < 0
                    then
                      My_Result := GetLastError
                    else
                      My_Result := 0;
                  Exit_Critical_Section;
                End
              else
                My_Result := Error_Invalid_Handle;
           {$EndIf} {Win}

           {$IfDef FPOther}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 { Ensure that the thread isn't in a critical secion }
                  Enter_Critical_Section;
                  My_Result := SuspendThread( My_Handle );
                  Exit_Critical_Section;
                End
              else
                My_Result := Invalid_Pointer;
           {$EndIf} {FPOther}

            Freeze_Thread := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Freeze_Thread := My_Result;
                  Exit;
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thaw Thread.

    As previously defined.

***************************************)

    Function Thaw_Thread( Thread_Handle: Thread_Handle_Type ): LongInt;
      Const
        Title = 'Thaw_Thread';
      Var
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid parameter }
        If Thread_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid handle' );
             {$EndIf}
              Thaw_Thread := Invalid_Pointer;
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
           { Check for valid structure }
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Thread_Pointer uninitialized' );
                 {$EndIf}
                  Thaw_Thread := Out_Of_Range;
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
                  Thaw_Thread := My_Result;
                  Exit;
                End;

           {$IfDef BeOS}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                  My_Result := Resume_Thread( My_Handle );
                  Case LongWord( My_Result ) of
                    B_Bad_Thread_Id: { The thread may have already exited }
                      My_Result := 0;
                    B_Bad_Thread_State: { The thread may not be frozen }
                      My_Result := 0;
                  End; {case}
                End
              else
                My_Result := LongInt( B_Bad_Thread_ID );
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := 0;
           {$EndIf}

           {$IfDef OS2}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Starting the thaw...' );
                 {$EndIf}
                 {$IfDef VirtualPascal}
                  My_Result := ResumeThread( My_Handle );
                 {$Else}
                  My_Result := DosResumeThread( My_Handle );
                 {$EndIf} {VP}
                  If My_Result = Error_Not_Frozen
                    then
                      My_Result := No_Error;
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': DosResumeThread result is', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Error_Invalid_ThreadID;
           {$EndIf} {OS/2}

           {$IfDef Posix}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                 {$IfNDef Linux}
                  My_Result := PThread_Continue( My_Handle );
                 {$Else}
                  My_Result := EAcces;
                 {$EndIf}
                End
              else
                My_Result := ESrch;
           {$EndIf} {Posix}

           {$IfDef System5}
            If Active and ( My_Handle <> 0 )
              then
                If Kill( My_Handle, SigCont ) = 0
                  then
                    My_Result := 0
                  else
                    My_Result := Get_ErrNo
              else
                My_Result := ESrch;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            If Active and ( My_Handle <> 0 )
              then
                Begin
                  My_Result := ResumeThread( My_Handle );
                  If My_Result < 0
                    then
                      My_Result := GetLastError
                    else
                      My_Result := 0;
                End
              else
                My_Result := Error_Invalid_Handle;
           {$EndIf} {Win}

           {$IfDef FPOther}
            If Active and ( My_Handle <> 0 )
              then
                My_Result := ResumeThread( My_Handle )
              else
                My_Result := Invalid_Pointer;
           {$EndIf} {FPOther}

            Thaw_Thread := My_Result;
           { Release the structure }
            My_Result := Release_Fast;
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                 {$EndIf}
                  Thaw_Thread := My_Result;
                  Exit;
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Change thread priority.

    As previously defined.

***************************************)

    Function Change_Thread_Priority( Thread_Handle: Thread_Handle_Type; Priority: Priority_Range; Value: ShortInt ): LongInt;
      Const
        Title = 'Change_Thread_Priority';
       {$IfDef FreePascal}
        PrtyS_Process = 0;
        PrtyS_ProcessTree = 1;
        PrtyS_Thread = 2;
        PrtyC_NoChange = 0;
        PrtyC_IdleTime = 1;
        PrtyC_Regular = 2;
        PrtyC_TimeCritical = 3;
        PrtyC_ForegroundServer = 4;
        PrtyC_Mimimum = -31;
        PrtyD_Maximum = 31;
      {$EndIf}
      Var
        Thread_Pointer: Thread_Information_Pointer absolute Thread_Handle;
        Extra,
        My_Result: LongInt;
       {$IfDef BeOS}
        New_Priority: LongInt;
       {$EndIf}
       {$IfDef OS2}
        Scope,
        Priority_Class,
        Priority_Delta: LongInt;
       {$EndIf}
       {$IfDef System5}
        New_Scope,
        New_Priority: LongInt;
       {$EndIf}
       {$IfDef Posix}
        New_Policy,
        Maximum_Value,
        Minimum_Value: LongInt;
        New_Param: Sched_Param;
       {$EndIf}
       {$IfDef WindowsAll}
        New_Priority: LongInt;
       {$EndIf}
       {$IfDef FPOther}
        New_Priority: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Change_Thread_Priority := 0;
       { Initialize variable }
        My_Result := 0;
        If Thread_Handle = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': **** Using Nil handle code ***' );
             {$EndIf}

             {$IfDef BeOS}
             { Set the priority to one of the default values }
              Case Priority of
                Low:
                  New_Priority := B_Low_Priority;
                Medium:
                  New_Priority := B_Normal_Priority;
                High:
                  New_Priority := B_Display_Priority;
              End; {case}
             { Set the thread priority }
              My_Result := Set_Thread_Priority( Find_Thread( Nil ), New_Priority );
             {$EndIf} {BeOS}

             {$IfDef MSDOS}
              My_Result := 0;
             {$EndIf}

             {$IfDef OS2}
             { Set the scope to PrtyS_Process }
              Scope := PrtyS_Process;
             { Set the class to PrtyC_NoChange, PrtyC_IdleTime, PrtyC_Regular, PrtyC_TimeCritical or PrtyC_ForgroundServer }
              Case Priority of
                Low:
                  Priority_Class := PrtyC_IdleTime;
                Medium:
                  Priority_Class := PrtyC_Regular;
                High:
                  Priority_Class := PrtyC_TimeCritical;
                else
                  Priority_Class := PrtyC_NoChange;
              End; {case}
             { Set the delta value to PrtyD_Minimum .. PrtyD_Maximum }
              Priority_Delta := ( Value and $1F );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Starting the change...' );
             {$EndIf}
             { Set the thread/process priority }
              My_Result := DosSetPriority( Scope, Priority_Class, Priority_Delta, 0 );
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DosSetPriority result is', My_Result );
             {$EndIf} {Trace}
             {$EndIf} {OS/2}

             {$IfDef Posix}
             { let operating system determine the scheduling policy }
              New_Policy := Sched_Other;
             {Get maximum_value of priority}
              Maximum_Value := Sched_Get_Priority_Max( New_Policy );
             {Get minimum_value of priority}
              Minimum_Value := Sched_Get_Priority_Min( New_Policy );
              If ( Maximum_Value > Minimum_Value )
                then
                  Begin
                    Case Priority of
                      Low:
                        New_Param.__sched_priority := Minimum_Value;
                      Medium:
                        New_Param.__sched_priority := ( Maximum_Value - Minimum_Value ) div 2;
                      High:
                        New_Param.__sched_priority := Maximum_Value;
                    End; {case}
                    My_Result := PThread_SetSchedParam( 0, New_Policy, New_Param );
                  End
                else
                  Begin
                   { This may be linux, don't even bother trying to change the schedule }
                    My_Result := 0;
                  End;
             {$EndIf} {Posix}

             {$IfDef System5}
              New_Scope := Prio_PGrp;
              Case Priority of
                Low:
                  New_Priority := -10 + Round( Value * 0.07874 );
                Medium:
                  New_Priority := Round( Value * 0.07874 );
                High:
                  New_Priority := 10 + Round( Value * 0.07874 );
              End; {case}
              SetPriority( New_Scope, GetGID, New_Priority );
              My_Result := Get_ErrNo;
             {$EndIf} {Sys5}

             {$IfDef WindowsAll}
              Case Priority of
                Low:
                  New_Priority := Thread_Priority_Lowest;
                Medium:
                  New_Priority := Thread_Priority_Normal;
                High:
                  New_Priority := Thread_Priority_Highest;
                else
                  New_Priority := 0;
              End; {case}
              If SetThreadPriority( GetCurrentThread, New_Priority )
                then
                  My_Result := 0
                else
                  My_Result := GetLastError;
             {$EndIf} {Win}

             {$IfDef FPOther}
              Case Priority of
                Low:
                  New_Priority := -15;
                Medium:
                  New_Priority := 0;
                High:
                  New_Priority := 15;
                else
                  New_Priority := 0;
              End; {case}
              If ThreadSetPriority( GetCurrentThreadID, New_Priority )
                then
                  Begin
                    My_Result := 0;
                  End
                else
                  Begin
                    My_Result := 1;
                  End;
             {$EndIf} {FPOther}

             { Set return code }
              Change_Thread_Priority := My_Result;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
        With Thread_Pointer^ do
          Begin
            If Identity <> Identifier
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Thread_Pointer uninitialized' );
                 {$EndIf}
                  Change_Thread_Priority := Out_Of_Range;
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
                  Change_Thread_Priority := My_Result;
                  Exit;
                End;
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': **** Using regular code ***' );
           {$EndIf}

           {$IfDef BeOS}
            If My_Handle = 0
              then
                My_Handle := Find_Thread( Nil );
           { Set the priority to one of the default values }
            Case Priority of
              Low:
                New_Priority := B_Low_Priority;
              Medium:
                New_Priority := B_Normal_Priority;
              High:
                New_Priority := B_Display_Priority;
            End; {case}
           { Set the thread priority }
            My_Result := Set_Thread_Priority( My_Handle, New_Priority );
           {$EndIf} {BeOS}

           {$IfDef MSDOS}
            My_Result := 0;
           {$EndIf}

           {$IfDef OS2}
           { Set the scope to PrtyS_Process, PrtyS_ProcessTree or PrtyS_Thread }
            If My_Handle = 0
              then
                Scope := PrtyS_Process
              else
                Scope := PrtyS_Thread;
           { Set the class to PrtyC_NoChange, PrtyC_IdleTime, PrtyC_Regular, PrtyC_TimeCritical or PrtyC_ForgroundServer }
            Case Priority of
              Low:
                Priority_Class := PrtyC_IdleTime;
              Medium:
                Priority_Class := PrtyC_Regular;
              High:
                Priority_Class := PrtyC_TimeCritical;
              else
                Priority_Class := PrtyC_NoChange;
            End; {case}
           { Set the delta value to PrtyD_Minimum .. PrtyD_Maximum }
            Priority_Delta := ( Value and $1F );
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ': Starting the change...' );
           {$EndIf}
           { Set the thread/process priority }
            My_Result := DosSetPriority( Scope, Priority_Class, Priority_Delta, My_Handle );
           {$IfDef Trace}
            TWriteLnInt( Trace_File, Title + ': DosSetPriority result is', My_Result );
           {$EndIf} {Trace}
           {$EndIf} {OS/2}

           {$IfDef Posix}
           { let operating system determine the scheduling policy }
            New_Policy := Sched_Other;
           {Get maximum_value of priority}
            Maximum_Value := Sched_Get_Priority_Max( New_Policy );
           {Get minimum_value of priority}
            Minimum_Value := Sched_Get_Priority_Min( New_Policy );
            If ( Maximum_Value > Minimum_Value )
              then
                Begin
                  Case Priority of
                    Low:
                      New_Param.__sched_priority := Minimum_Value;
                    Medium:
                      New_Param.__sched_priority := ( Maximum_Value - Minimum_Value ) div 2;
                    High:
                      New_Param.__sched_priority := Maximum_Value;
                  End; {case}
                  My_Result := PThread_SetSchedParam( My_Handle, New_Policy, New_Param );
                End
              else
                Begin
                 { This may be linux, don't even bother trying to change the schedule }
                  My_Result := 0;
                End;
           {$EndIf} {Posix}

           {$IfDef System5}
            If My_Handle = 0
              then
                Begin
                  New_Scope := Prio_PGrp;
                  My_Handle := GetGID;
                End
              else
                Begin
                  New_Scope := Prio_Process;
                  { for some weird reason, upping the priority starves the other threads completely in linux }
                  Exit;
                End;
            Case Priority of
              Low:
                New_Priority := -10 + Round( Value * 0.07874 );
              Medium:
                New_Priority := Round( Value * 0.07874 );
              High:
                New_Priority := 10 + Round( Value * 0.07874 );
            End; {case}
            SetPriority( New_Scope, My_Handle, New_Priority );
            My_Result := Get_ErrNo;
           {$EndIf} {Sys5}

           {$IfDef WindowsAll}
            If My_Handle = 0
              then
                My_Handle := GetCurrentThread;
            Case Priority of
              Low:
                New_Priority := Thread_Priority_Lowest;
              Medium:
                New_Priority := Thread_Priority_Normal;
              High:
                New_Priority := Thread_Priority_Highest;
              else
                New_Priority := 0;
            End; {case}
            If SetThreadPriority( My_Handle, New_Priority )
              then
                My_Result := 0
              else
                My_Result := GetLastError;
           {$EndIf} {Win}

           {$IfDef FPOther}
            If My_Handle = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Reacquiring handle!' );
                 {$EndIf}
                  My_Handle := GetCurrentThreadID;
                End;
            Case Priority of
              Low:
                New_Priority := -15;
              Medium:
                New_Priority := 0;
              High:
                New_Priority := 15;
              else
                New_Priority := 0;
            End; {case}
            If ThreadSetPriority( My_Handle, New_Priority )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Priority change successful!' );
                 {$EndIf}
                  My_Result := 0;
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Priority change failed!' );
                 {$EndIf}
                  My_Result := 1;
                End;
           {$EndIf} {FPOther}

           { Set the return code }
            Change_Thread_Priority := My_Result;
           { Release the structure }
            Extra := Release_Fast;
            If Extra <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Release_Fast error', Extra );
                 {$EndIf}
                  Change_Thread_Priority := Extra;
                End;
          End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread Identity.

    As previously defined.

***************************************)

    Function Get_Thread_Identity: LongInt;
      Const
        Title = 'Get_Thread_Identity';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the thread number }
        My_Result := Semaphor.Get_Thread_Identifier;
       { Set the return value }
        Get_Thread_Identity := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Relinquish time.

    As previously defined.

***************************************)

    Function Relinquish_Time: LongInt;
      Const
        Title = 'Relinquish_Time';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        My_Result := Snooze( 1 );
       {$EndIf}

       {$IfDef Linux}
        My_Result := USleep( 1 );
       {$EndIf}

       {$IfDef OS2}
       {$IfDef FreePascal}
        Try
          DosSleep( 10 );
          My_Result := 0;
        Except
          My_Result := Exception_Occured;
        End;
       {$Else}
        My_Result := DosSleep( 1 );
       {$EndIf} {FP}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        Delay( 1 );
        My_Result := 0;
       {$EndIf}

       {$IfDef FPOther}
        ThreadSwitch;
       {$EndIf}

       { Set the return code }
        Relinquish_Time := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Register thread name.

    As previously defined.

***************************************)

    Function Register_Thread_Name( New_Name: String ): LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Register_Thread_Name starting' );
       {$EndIf}
        Register_Thread_Name := Set_Thread_Name( New_Name );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Register_Thread_Name finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread name.

    As previously defined.

***************************************)

    Function Get_Thread_Name( Var Thread_Name: String ): LongInt;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Thread_Name starting' );
       {$EndIf}
        Get_Thread_Name := TName.Get_Thread_Name( Thread_Name );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Thread_Name finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dummy thread.

    This thread does nothing.

***************************************)

    Function Dummy_Thread( P: Pointer ): LongInt; Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Thread starting' );
       {$EndIf}
       { Set default return code }
        Dummy_Thread := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Thread finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    If using virtual pascal, this
    procedure starts up a dummy thread
    to get the system unit into multi-
    threaded mode so that additional
    threads can be safely used.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
       {$IfDef VirtualPascal}
        Thread_Handle: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       {$IfDef VirtualPascal}
       { Start a dummy thread which set-up virtual Pascal's multi-thread features }
        My_Result := BeginThread( Nil, 10000, Dummy_Thread, Nil, 0, Thread_Handle );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Threads starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'Threads.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Threads started' );
   {$EndIf}
  End.


