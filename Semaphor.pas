(*****************************************************************************

  Semaphore
    Unit version 10.22

  This unit holds all the standard semaphore processing routines.

  Purpose:
    To provide a standard set of semaphore routines necessary for multi-
      threaded programs.

  How it works!
    This unit defines either the standard or the alternate semaphore system
      for programs.  The system will use the standard operating systems calls
      when possible to minimize operating system overhead.

  Features:
    A dynamic semaphore system with semaphore wait options to ensure a smooth
      flowing for multithreaded applications.
    Use of operating system semaphore calls when possible to ensure the
      minimal amount of system overhead is used.  Most operating systems will
      bypass giving a thread time slices while it's waiting on a semaphore.
      This ensures better performance from the program and is much more
      efficient then the old method of having the code periodically polling
      the semaphore until it's available.
    Defines a semaphore object type to make it easy to create self locking
      objects.

  Warnings:
    No semaphore error handling internally, the program must handle this
      itself. This ensures that the program will be able to take care of
      affairs before it has to generate a run-time error.
    However the Critical section must generate run-time errors when necessary.
    The routines that return the error codes directly don't alter the internal
      error codes retreived through Semaphore_Error_Code, but are much faster
      and more efficient.

  Notes:
    Enter_Critical_Section & Exit_Critial_Section don't work properly for
        SMP OS/2.
    Classes are a Delphi invention and therefore not supported on many Object-
    Pascal complient compilers.  Turbo Pascal doesn't support them and neither
    does the the normal verson of FreePascal (unless it's put in Delphi mode.)

  Versions:
    1.00  - Original version.
    1.10  - Added assembly code for faster service.
    2.00  - Updated code to use 32-bit semaphore services instead of 16 bit.
            (OS/2)
    3.00  - Added extra code to support Windows32.
    3.10  - Added extra debugging code.
    3.20  - Added extra code for Virtual Pascal.
    4.00  - Added new routines to handle event semaphores - Virtual Pascal
            can't rely on memory location semaphores like Speed Pascal can.
    4.10  - Altered code to compile with Sibyl
    5.00  - Added definition support for locking object types.
    5.10  - Updated code to use critical sections for the tracing mechanism.
    6.00  - Updated code to allow use of critical section routines outside the
            unit.
    6.10  - Updated code to allow better performance with Windows.
    6.20  - Updated code to support Free Pascal compiler.
    6.30  - Updated code to support BeOS.
    7.00  - Added support for multi-semaphore requests.
    7.10  - Added semaphore error mapping routine for debugging purposes.
    7.20  - Updated code to support Linux.
    7.21  - Updated code to get better timing in PC-DOS.
    8.00  - Completely revamped for better thread protection and added better
            direct interfaces for the semaphore.  But strived to maintain
            backwards compatability.
    8.01  - Updated code to support new version of Free Pascal and consolidate
            code.
    8.02  - Updated code to support Delphi
    9.00  - Updated code to export the error list structure for new units.
    9.10  - Updated code to support 64 bit windows.
    9.11  - Updated code to fix elusive Multi-thread memory allocation
            problem.
    9.20  - Updated code to support 64 bit Linux.
    9.30  - Updated code for BeOS & Haitu.
    10.0  - Added class type structure.
    10.01 - Updated code for tracing and stopping FreePascal memory problems.
    10.10 - Altered code to use mutex semaphore for critical sections in OS/2
            to reduce hard lockups in SMP versions of the kernal lockups.
    10.20 - Altered code to increase speed at expense of code size.
    10.21 - Removed inline directive due to problems with BeOS version.
    10.22 - Small optimization for Turbo Pascal.

  Dedication:
    To God, the almighty father.

  Compilers:
    Turbo Pascal versions 4+
    Speed Pascal/2 version 1.5+
    Virtual Pascal version 2.1+
    Sibyl version 2+
    Free Pascal versions 1.0.4+
    Delphi compiler version 4+

  Systems:
    BeOS, Heiku Intel(32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  Copyright 2026, 2017-2023, 2015, 1999-2003, 1996-1997 by Paul Renaud.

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

Unit Semaphor;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for Overlays }
   {$EndIf}

    Uses
     {$IfDef BeOS}
      BeKernel;
     {$EndIf}
     {$IfDef Linux}
     {$IfDef FreePascal}
      CTypes,
     {$EndIf} {FP}
      LinuxAPI;
     {$EndIf} {Lnx}
     {$IfDef MSDOS}
      DOS;
     {$EndIf}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
     {$IfDef Sibyl}
      BSetIB,
     {$EndIf} {Sibyl}
      BseDOS,
      BseErr;
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base;
     {$EndIf} {VP}
     {$IfDef FreePascal}
      OS2Def,
      DOSCalls;
     {$EndIf} {FP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      WinNT,
      WinBase;
     {$Else}
     {$IfDef VirtualPascal}
      Use16, { Restore use of the 16 bit integer }
     {$EndIf} {VP}
      Windows;
     {$EndIf} {SP}
     {$IfDef FreePascal} {$R-} {$EndIf}
     {$EndIf} {Win}

   { Determines the system calls the semaphore unit will make under linux }
   {$IfDef Linux}
    {$S-} {Turn off stack checking}
    {$Define Posix}
    {$UnDef System5} {System 5 has major problems with reserving 2 semaphores at the same time }
   {$EndIf} {Lnx}

(***********************************************************

  Types...

    Integer_Type - Basic type used to define the machine
                   word size Integer.

    Semaphore_Type - is a basic mutually exclusive semaphore
                     used to reserve access to program
                     variables.

    Signal_Semaphore_Type,
    Event_Semaphore_Type - is a basic signal semaphore used
                           to communicate between threads.

    Semaphore_Object_Type - is an object type that can
                            handle it's own locking and
                            unlocking.

***********************************************************)

    Type
     { Defines the various semaphores }
     {$IfDef BeOS}
      Semaphore_Type = Sem_Id;
      Signal_Semaphore_Type = Boolean;
      Result_Type = LongWord;
     {$EndIf}
     {$IfDef Linux}
      Result_Type = LongInt;
     {$EndIf}
     {$IfDef MSDOS}
      Integer_Type = Integer;
      Semaphore_Type = Byte;
      Signal_Semaphore_Type = Boolean;
      Result_Type = Word;
     {$Else}
      Integer_Type = LongInt;
     {$EndIf} {MSDOS}
     {$IfDef OS2}
      Semaphore_Type = HMTX;
      Result_Type = LongInt;
     {$IfDef FreePascal}
      Signal_Semaphore_Type = THandle;
     {$Else}
      LongWord = LongInt;
      Signal_Semaphore_Type = HEV;
     {$EndIf} {FP}
     {$EndIf} {OS/2}
     {$IfDef WindowsAll}
     {$IfDef VirtualPascal}
      LongWord = LongInt;
     {$EndIf} {VP}
     {$IfDef Delphi}
      Handle = THandle;
     {$EndIf} {D}
      Semaphore_Type = Handle;
      Signal_Semaphore_Type = Handle;
      Result_Type = LongWord;
     {$EndIf} {Win}
     {$IfDef Posix}
      Semaphore_Type = ^Sem_T;
      Signal_Semaphore_Type = ^Sem_T;
     {$EndIf}
     {$IfDef System5}
      Semaphore_Type = ^Semaphore_Record_Type;
      Semaphore_Record_Type = Record
                                Semaphore_Id: LongInt;
                                Next_Link: Semaphore_Type;
                                Semaphore_Number: Word;
                              End;
      Signal_Semaphore_Type = Semaphore_Type;
     {$EndIf} {Sys5}

     { Defines an event seamphore }
      Event_Semaphore_Type = Signal_Semaphore_Type;

     {$IfDef ObjectSupport}
     { This object defines a base object type for a lockable object }
      Semaphore_Object_Type = Object
                                Constructor Start( Var Okay: Boolean );
                                Constructor Initialize( Var My_Result: Integer_Type );
                               {$IfDef FreePascal}
                                Destructor Finish;
                               {$Else}
                                Destructor Finish( Var Okay: Boolean );
                                Destructor Uninitialize( Var My_Result: Integer_Type );
                               {$EndIf}
                                Function Get_Error_Code: Integer_Type;
                                Function Internal_Set_Fast: Integer_Type;
                                Function Internal_Set_Semaphore: Boolean;
                                Function Release: Boolean;
                                Function Release_Fast: Integer_Type;
                                Function Reserve: Boolean;
                                Function Reserve_Fast: Integer_Type;
                                Function Reserve_With( Var Another: Semaphore_Object_Type ): Boolean;
                                Function Reserve_With_Fast( Var Another: Semaphore_Object_Type ): Integer_Type;
                               Private
                                Semaphore: Semaphore_Type;
                              End;
     {$EndIf} {ObjectSupport}

     {$IfDef ClassSupport}
     { This class defines a base object type for a lockable class }
      Semaphore_Class_Type = Class
                                Constructor Initialize( Var My_Result: Integer_Type );
                                Constructor Create;
                                Destructor Destroy; virtual;
                                Destructor Uninitialize( Var My_Result: Integer_Type );
                                Function Get_Error_Code: Integer_Type;
                                Function Internal_Set_Semaphore: Integer_Type;
                                Function Release: Integer_Type;
                                Function Release_Fast: Integer_Type;
                                Function Reserve: Integer_Type;
                                Function Reserve_Fast: Integer_Type;
                                Function Reserve_With( Var Another: Semaphore_Class_Type ): Integer_Type;
                                Function Reserve_With_Fast( Var Another: Semaphore_Class_Type ): Integer_Type;
                               Private
                                Semaphore: Semaphore_Type;
                              End;

     {$EndIf} {ClassSupport}

    Var
     { This holds the memory semaphore for the memlock unit }
      Memory_Semaphore: Semaphore_Type;

(***************************************

  Function:  Start semaphore.

    This function merely sets up the
    semaphore for use.  A semaphore is
    started in the clear state. It will
    return true if it succeeds, other-
    wise false. The error code is
    accessable through the
    Semaphore_Error_Code function.  If
    possible, use the mutex routines
    instead.

***************************************)

    Function Start_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;

(***************************************

  Function:  End semaphore.

    This function disposes of a given
    semaphore for use. It returns true
    if successful, otherwise false and
    the error code is accessable through
    the Semaphore_Error_Code function.
    If possible, use the mutex routines
    instead.

***************************************)

    Function End_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;

(***************************************

  Function:  Request semaphore.

    This function waits until the
    semaphore is clear, then takes
    owner-ship of it, setting it for the
    thread.  It returns true if success-
    ful, otherwise false and any error
    code is accessable through the
    Semaphore_Error_Code function.  If
    it returns false, the function may
    have timed out.

***************************************)

    Function Request_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;

(***************************************

  Function:  Request semaphores.

    This function waits until both
    semaphores are clear, then takes
    ownership of both of them, setting
    them for the thread.  It returns
    true if it succeeds and any error
    codes are accessable through the
    Semaphore_Error_Code function.  If
    it returns false, the function may
    have timed out.

***************************************)

    Function Request_Semaphores( Var Semaphore1, Semaphore2: Semaphore_Type ): Boolean;

(***************************************

  Function:  Set semaphore.

    This function merely sets the
    semaphore unconditionally.  It
    returns true if successful, other-
    wise false and the error code is
    accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function Set_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;

(***************************************

  Function:  Clear semaphore.

    This function merely clear the
    semaphore. It returns true if
    successful, otherwise false and any
    error code is accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function Clear_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;

(***************************************

  Procedure:  Delay

    This procedure does nothing for the
    specified time.   Note that the time
    is supplied in thousandths of a
    second, that is 1sec = 1000;

***************************************)

    Procedure Delay( Amount: LongInt );

(***************************************

  Function:  Start event semaphore.

    This function creates and starts the
    event semaphore.  It returns false
    if it fails and any error code is
    accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function Start_Event_Semaphore( Var Semaphore: Event_Semaphore_Type; Start_Posted: Boolean ): Boolean;

(***************************************

  Function:  End event semaphore.

    This function disposes of the event
    semaphore and makes it unusable.  It
    returns false if it fails and any
    error code is accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function End_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;

(***************************************

  Function:  Wait event semaphore.

    This function waits for the event
    semaphore to trip before returning,
    but it does not alter the semaphore
    in any way.  It returns true if
    successful, otherwise any error code
    is accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function Wait_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;

(***************************************

  Function:  Post event semaphore.

    This function sets the signal on the
    semaphore so that any thread
    checking it or waiting for it will
    trip.  It returns true if success-
    ful, otherwise false.  Any error
    code is accessable through the
    Semaphore_Error_Code function.

***************************************)

    Function Post_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;

(***************************************

  Function:  Reset event semaphore.

    This function clears the signal on
    the semaphore so that any thread
    checking it or waiting on it will
    not trip.  It returns true if
    successful, otherwise false for
    errors or when the semaphore is
    already clear.  It returns an error
    code through the
    Semaphore_Error_Code function.

***************************************)

    Function Reset_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;

(***************************************

  Function:  Check event semaphore.

    This function checks the semaphore
    signal but doesn't wait on it or
    alter it.  It returns true if the
    signal is tripped, otherwise false.
    It returns any error codes through
    the Semaphore_Error_Code function.

***************************************)

    Function Check_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;

(***************************************

  Function:  Semaphore error code.

    This function returns the last error
    code for the semaphore system
    pretaining to the calling thread of
    course.

***************************************)

    Function Semaphore_Error_Code: Integer_Type;

(***************************************

  Procedure:  Enter critical section.

    This procedure starts use of the
    critical section.  This mechanism is
    used to prevent switching to another
    thread during the operation of the
    code inside the two procedures
    Enter_Critical_Section and
    Exit_Critical_Section.

***************************************)

    Procedure Enter_Critical_Section;

(***************************************

  Procedure:  Exit critical section.

    This procedure finishes use of the
    critical section. This mechanism is
    used to prevent switching to another
    thread during the operation of the
    code inside the two procedures
    Enter_Critical_Section and
    Exit_Critical_Section.

***************************************)

    Procedure Exit_Critical_Section;

(***************************************

  Function:  Map semaphore error.

    This function returns a string
    explanation for the given semaphore
    error code.

***************************************)

    Function Map_Semaphore_Error( Error_Code: Result_Type ): String;

(***************************************

  Function:  Start mutex semaphore.

    This function attempts to set up a
    semaphore for use.  A mutex
    semaphore must be started before it
    can be used.  It starts in a clear
    (unreserved) state.  This function
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Start_Mutex_Semaphore( Var Semaphore: Semaphore_Type; Start_Set: Boolean ): Integer_Type;

(***************************************

  Function:  End mutex semaphore.

    This function attempts to end a
    semaphore and return the resources
    back to the system.  It returns zero
    if successful, an error code
    otherwise.

***************************************)

    Function End_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Request mutex semaphore.

    This function attempts to reserve
    the mutex semaphore for use.  If
    it's not immediately available, the
    function will wait until the
    semaphore is released at which time
    it takes ownership of it.  It
    returns zero if successful, an error
    code otherwise.

***************************************)

    Function Request_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Request mutex semaphores.

    This function attemtps to aquire
    ownership of two mutex semaphores at
    the same time.  If they are not
    immediately available, the function
    waits until they are both available
    and takes them both before it
    returns.  It returns zero if
    successful, an error code otherwise.

***************************************)

    Function Request_Mutex_Semaphores( Var Semaphore1, Semaphore2: Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Release mutex semaphore.

    This function attempts to release
    the semaphore back for use.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Release_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Set mutex semaphore.

    This function sets the semaphore
    unconditionally,  possibly waiting
    if it needs to.  It returns zero if
    successful, an error code otherwise.

***************************************)

    Function Set_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Start signal semaphore.

    This function creates and starts the
    signal semaphore.  It returns zero
    if it successful, otherwise an error
    code.

***************************************)

    Function Start_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type; Start_Posted: Boolean ): Integer_Type;

(***************************************

  Function:  End signal semaphore.

    This function disposes of the signal
    semaphore and makes it unusable.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function End_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Wait signal semaphore.

    This function waits for the signal
    semaphore to trip before returning,
    but it does not alter the semaphore
    in any way.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Wait_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Post signal semaphore.

    This function sets the signal on the
    semaphore so that any thread
    checking it or waiting for it will
    trip.  It returns an error code if
    any error occurs, otherwise it
    returns zero.

***************************************)

    Function Post_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Reset signal semaphore.

    This function clears the signal on
    the semaphore so that any thread
    checking it or waiting on it will
    not trip. It returns the error code
    for errors or if the semaphore is
    already clear, otherwise it returns
    zero.

***************************************)

    Function Reset_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Check signal semaphore.

    This function checks the semaphore
    signal but doesn't wait on it or
    alter it.  It returns an error code
    if the signal is tripped, otherwise
    it returns zero.

***************************************)

    Function Check_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;

(***************************************

  Function:  Get thread Identifier.

    This function returns the current
    thread identifier.  This is used
    internally for identifing threads.

***************************************)

    Function Get_Thread_Identifier: Integer_Type;

(***********************************************************

  These following functions and procedures allow the unit to
  export the error_structure code for other units.  It was
  designed to use the Get_Thread_Idendifier function as the
  Handle, but something else can also be used if you like.

  Function:  Error Structure Create.

    This function must be called before anything can be put
    into the error structure.  It returns an error code if
    it fails.

  Procedure:  Error Structure Destroy.

    This function should be called as soon as the error
    structure is finished being used to release system
    resources and disposed of the acquired memory.

  Function:  Error Structure Add.

    This function stores the given error code under the
    given handle (Thread Identifier ) so that it can be
    retrieved with the find routine.  It returns an error
    code if it fails.

  Function:  Error Structure Find.

    This function retreives the error code under the given
    handle.  If there is an error, such as an invalid
    handle or something else, it will return zero,
    otherwise it returns the stored error code.

***********************************************************)

   {$IfNDef MSDOS}
    Function Error_Structure_Create( Var Structure: Pointer ): LongInt;

    Procedure Error_Structure_Destroy( Var Structure: Pointer );

    Function Error_Structure_Add( Structure: Pointer; Handle, Code: LongInt ): LongInt;

    Function Error_Structure_Find( Structure: Pointer; Handle: LongInt ): LongInt;
   {$EndIf}

{----------------------------------------------------------------------------}

  Implementation

   { This option generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { This option generates additional debugging code }
    {$UnDef Debug}
    {$Define noDebug}

   { this option generates testing code that tests the error system }
    {$UnDef Test}
    {$Define noTest}

   { This option generates code to exit on certain errors instead of halting the program }
    {$UnDef ExitOnError}
    {$Define ExitOnError}

   { Determine it the compiler supports thread specific variables }
   {$UnDef UseThreadVariable}
   {$IfDef VirtualPascal}
    {$Define UseThreadVariable}
   {$EndIf}
   {$IfDef Delphi}
    {$Define UseThreadVariable}
   {$EndIf}

    Uses
      ECodes;

    Const
     { Defines the maximum waiting time in the request loop. }
      Maximum_Wait = 1000;

     { Defines the wait time after a semaphore clears. }
      Semaphore_Wait_Time = 5;

     {$IfDef OS2}
     {$IfDef FreePascal}
      DC_Sem_Shared = 1;  { for some weird reason this isn't defined }
     {$EndIf} {FP}
     {$EndIf} {OS/2}

     {$IfDef Posix}
      SemInitValue = 1;
     {$EndIf}

     {$IfDef System5}
     { these define the permission values for the segments }
      Perm_URead = 256;
      Perm_UWrite = 128;
      Perm_GRead = 32;
      Perm_GWrite = 16;
      Perm_ORead = 4;
      Perm_OWrite = 2;

     { This defines the maximum number of semaphores allowed per semaphore set }
      Sem_Set_Size = 250;

     { This defines the permissions necessary or creation }
      Perms = IPC_Excl or IPC_Creat or Perm_URead or Perm_UWrite or Perm_GRead or Perm_GWrite;

     { These are used internally as predefined semaphore operation values }
      SemAcquire = -1;
      SemWait = 0;
      SemClear = 1;

     { This is used to check for errors }
      Non_Lock = -1;

     { These define the internal semaphores locations }
      Critical_Lock = 0;
      Mutex_Lock = 1;
      Signal_Lock = 2;
     {$EndIf} {Sys5}

     { Used for the internal error holder system }
      Start_Amount = 1000;
      Add_Amount = 500;

     { Defined internal error codes}
      Out_Of_Memory = 1999;
      Invalid_Address = 2000;

    Type
     {$IfNDef MSDOS}
     { Defines a node on the error list }
      Error_List_Node = Record
                          Identifier,
                          Error_Code: LongInt;
                        End;

     { Defines the error list }
      Error_List_Array = Array[ 1 .. 1000000 ] of Error_List_Node;

     { Defines a pointer to the error list }
      Error_List_Array_Pointer = ^Error_List_Array;

     { Defines the error list structure }
      Error_Structure = Object
                          Constructor Start( Start_Size: LongInt; Var My_Result: LongInt );
                          Destructor Finish;
                          Function  Add( New_Identifier, New_Error_Code: LongInt ): LongInt;
                          Function  Search( Look_Identifier: LongInt ): LongInt;
                          Procedure Test;
                         private
                          Semaphore: Semaphore_Type;
                          Current_Amount,
                          Current_Maximum,
                          Current_Memory_Used: Integer_Type;
                          List: Error_List_Array_Pointer;
                        End;

     { Defines a pointer to the error structure }
      Error_Structure_Pointer = ^Error_Structure;
     {$EndIf} {MSDOS}

      WordArray2 = packed Array[ 0 .. 1 ] of Word;

    Var
     { This points to the hold exit procedure }
      Old_Exit_Procedure: Pointer;

     { A unit semaphore used for the lock }
     {$IfDef BeOS}
      Lock: Semaphore_Type;
     {$EndIf}
     {$IfDef OS2}
      Lock: Semaphore_Type;
     {$EndIf}
     {$IfDef Posix}
      Lock: Sem_T;
     {$EndIf}
     {$IfDef System5}
      Lock: LongInt;
      Unused_Mutex_Semaphores,
      Unused_Event_Semaphores: Semaphore_Type;
     {$EndIf}
     {$IfDef WindowsAll}
     {$IfDef Win95}
      Lock: Critical_Section;
     {$Else}
      Lock: TRTLCriticalSection;
     {$EndIf} {Win95}
     {$EndIf} {Win}

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Text;
     {$EndIf}

   {$IfDef MSDOS}
    Var
     { Defines a simple single thread error holder }
      Internal_Error_Code: Integer;

     { Defines a simple single thread semaphore }
      Semaphore_Wait: Boolean;
   {$Else}
   {$IfDef UseThreadVariable}
    ThreadVar
      Internal_Error_Code: LongInt;
   {$Else}
    Var
     { Defines a multi-thread error holder system }
      Error_List: Error_Structure;
   {$EndIf} {VP}
   {$EndIf} {MSDOS}


{----------------------------------------------------------------------------}
{$IfDef System5}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Semaphore Lock 5.

    This function locks the unit
    semaphores.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function SemLock5( Number: LongInt ): LongInt;
      Var
        Count,
        My_Result: LongInt;
        Semaphore_Operation: SemBuf;
      Begin
        Semaphore_Operation.Sem_Num := Number;
        Semaphore_Operation.Sem_Op := SemAcquire;
        Semaphore_Operation.Sem_Flg := 0;
        Count := Maximum_Wait;
        Repeat
          If SemOp( Lock, Semaphore_Operation, 1 ) = -1
            then
              My_Result := Get_ErrNo
            else
              My_Result := 0;
          Dec( Count );
        Until ( My_Result <> EIntr ) or ( Count <= 0 );
        SemLock5 := My_Result;
      End;

(***************************************

  Function:  Semaphor Clear 5.

    This function unlocks the unit
    semaphore.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function SemClear5( Number: LongInt ): LongInt;
      Var
        Count,
        My_Result: LongInt;
        Semaphore_Operation: SemBuf;
      Begin
        Semaphore_Operation.Sem_Num := Number;
        Semaphore_Operation.Sem_Op := SemClear;
        Semaphore_Operation.Sem_Flg := IPC_NoWait;
        If SemOp( Lock, Semaphore_Operation, 1 ) = -1
          then
            My_Result := Get_ErrNo
          else
            My_Result := 0;
        SemClear5 := My_Result;
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Sys5}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Get thread Identifier.

    As previously defined.

***************************************)

    Function Get_Thread_Identifier: Integer_Type;
      Var
       {$IfDef OS2}
        My_Result: LongInt;
       {$IfDef FreePascal}
        Thread_Information_Block_Pointer: PPThreadInfoBlock;
        Process_Information_Block_Pointer: PPProcessInfoBlock;
        Thread_Information_Block: PThreadInfoBlock;
        Process_Information_Block: PProcessInfoBlock;
       {$Else}
        Thread_Information_Block: PTIB;
        Process_Information_Block: PPIB;
       {$EndIf} {FP}
       {$EndIf} {OS/2}
        Hold: Integer_Type;
      Begin
        Hold := 0;

       {$IfDef BeOS}
        Hold := Find_Thread( Nil );
       {$EndIf}

       {$IfDef MSDOS}
        Hold := 1; {only single threaded anyway}
       {$EndIf}

       {$IfDef OS2}
       {$IfDef FreePascal}
        Thread_Information_Block_Pointer := @Thread_Information_Block;
        Process_Information_Block_Pointer := @Process_Information_Block;
        DosGetInfoBlocks( Thread_Information_Block_Pointer, Process_Information_Block_Pointer );
        Hold := Thread_Information_Block^.Tib2^.TID;
       {$Else}
        My_Result := DosGetInfoBlocks( Thread_Information_Block, Process_Information_Block );
        Hold := Thread_Information_Block^.Tib_PTib2^.Tib2_UlTId;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              DOSBeep( 1000, 100 );
             {$EndIf}
            End;
       {$EndIf} {FP}
       {$EndIf} {OS/2}

       {$IfDef Posix}
        Hold := Integer_Type( PThread_Self );
       {$EndIf}

       {$IfDef System5}
        Hold := Integer_Type( Get_PID );
       {$EndIf}

       {$IfDef WindowsAll}
        Hold := GetCurrentThreadID;
       {$EndIf}

        Get_Thread_Identifier := Hold;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Trace write line.

    This procedure writes the given
    string to the trace file.

***************************************)

    Procedure TWriteLn( Var Trace_File: Text; Data: String );
      Var
        My_Thread_Number: Integer_Type;
      Begin
        My_Thread_Number := Get_Thread_Identifier;
       {$IfDef Trace}
        Enter_Critical_Section;
       {$I-} { Disable I/O error checking }
        Append( Trace_File );
        If IOResult = 0
          then
            Begin
              WriteLn( Trace_File, '[', My_Thread_Number, '] ', Data );
              Close( Trace_File );
            End;
       {$I+} { Enable I/O error checking }
        Exit_Critical_Section;
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure: Trace write line & integer.

    This procedure writes the given
    string and integer value to the
    trace file.

***************************************)

    Procedure TWriteLnInt( Var Trace_File: Text; Data: String; Data2: LongInt );
      Var
        My_Thread_Number: Integer_Type;
      Begin
        My_Thread_Number := Get_Thread_Identifier;
       {$IfDef Trace}
        Enter_Critical_Section;
       {$I-} { Disable I/O error checking }
        Append( Trace_File );
        If IOResult = 0
          then
            Begin
              WriteLn( Trace_File, '[', My_Thread_Number, '] ', Data, ' ', Data2 );
              Close( Trace_File );
            End;
       {$I+} { Enable I/O error checking }
        Exit_Critical_Section;
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get wait time.

    This function returns a random
    amount of waiting time.

***************************************)

    Function Get_Wait_Time: LongInt;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Wait_Time starting' );
       {$EndIf}
        Get_Wait_Time := Semaphore_Wait_Time * Random( 10 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Wait_Time finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Lock mutex semaphore.

    This function locks the semaphore.
    This is intended for internal use
    only.

***************************************)

    Function Lock_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Lock_Mutex_Semaphore';
      Var
        My_Result: Result_Type;
       {$IfDef BeOS}
        Count: LongInt;
       {$EndIf}
       {$IfDef MSDOS}
        Count: Integer;
        Change: Boolean;
       {$EndIf}
       {$IfDef Posix}
        Count: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Semaphore );
          Dec( Count );
        Until ( My_Result <> B_Interrupted ) or ( Count <= 0 );
       {$EndIf} {BeOS}

       {$IfDef MSDOS}
       { This loop takes control if the semaphore is locked by another thread. }
        Count := Maximum_Wait;
        Repeat
         {$IfDef UseAssembler}
          Asm
            LEs Di, Semaphore
            Mov Al, 1
            Lock
              XChg Al, [ Es:Di ]
            Test Al, Al
            Mov Change, False
            JNE @Done
            Mov Change, True
            @Done:
          End;
         {$Else}
          Change := Semaphore = 0;
          If Change
            then
              Semaphore := 1;
         {$EndIf} {Assembler}
          If not Change
            then
              Begin
                Semaphore_Wait := True;
                Delay( Get_Wait_Time );
              End;
           Dec( Count );
        Until Change or ( Count <= 0 );
        Semaphore_Wait := False;
        If Change
          then
            My_Result := 0
          else
            My_Result := 106;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
        Repeat
         {$IfDef FreePascal}
          My_Result := DosRequestMutexSem( Semaphore, LongWord( Sem_Indefinite_Wait ) );
         {$Else}
          My_Result := DosRequestMutexSem( Semaphore, Sem_Indefinite_Wait );
         {$EndIf} {FP}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DosRequestMutxSem returned', My_Result );
               {$EndIf}
              End;
        Until My_Result <> Error_Interrupt;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              Count := Maximum_Wait;
              Repeat
                If Sem_Wait( Semaphore^ ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                 Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to acquire the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemAcquire;
              Semaphore_Operation.Sem_Flg := 0;
              Count := Maximum_Wait;
              Repeat
                If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                 Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        My_Result := WaitForSingleObject( Semaphore, Infinite );
        Case My_Result of
          Wait_Abandoned:
            My_Result := 0;
          Wait_Failed:
            My_Result := GetLastError;
        End; {case}
       {$EndIf} {Win}

       { Set the return code }
        Lock_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Unlock mutex semaphore.

    This function releases the
    semaphore.  This is intended for
    internal use only.

***************************************)

    Function Unlock_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Unlock_Mutex_Semaphore';
      Var
        My_Result: Integer_Type;
       {$IfDef System5}
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        My_Result := Release_Sem( Semaphore );
       {$EndIf}

       {$IfDef MSDOS}
        If Semaphore = 0
          then
            My_Result := 1
          else
            My_Result := 0;
        Semaphore := 0;
       {$EndIf}

       {$IfDef OS2}
        My_Result := DosReleaseMutexSem( Semaphore );
       {$EndIf}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              If Sem_Post( Semaphore^ ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
            End
          else
            My_Result := EFault;
       {$EndIf}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to clear the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemClear;
              Semaphore_Operation.Sem_Flg := IPC_NoWait;
              If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If ReleaseMutex( Semaphore )
          then
            My_Result := 0
          else
            My_Result := GetLastError;
       {$EndIf} {Win}

       { Set the return code }
        Unlock_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start mutex semaphore.

    As previously defined.

***************************************)

    Function Start_Mutex_Semaphore( Var Semaphore: Semaphore_Type; Start_Set: Boolean ): Integer_Type;
      Const
        Title = 'Start_Mutex_Semaphore';
      Var
       {$IfDef BeOS}
        Start_Value: LongInt;
       {$EndIf}
       {$IfDef Posix}
        Start_Value: LongInt;
       {$EndIf}
       {$IfDef System5}
        Start_Value,
        Semaphore_Id: LongInt;
        Index: 0..Sem_Set_Size;
        Semaphore_Node: Semaphore_Type;
       {$EndIf} {System5}
       {$IfDef OS2}
        Start_Value: LongWord;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;

       {$IfDef BeOS}
        Case Start_Set of
          True: Start_Value := 0;
          False: Start_Value := 1;
        End; {case}
        Semaphore := Create_Sem( Start_Value, Nil );
        Case Semaphore of
          LongInt( B_Bad_Value ):
            My_Result := LongInt( B_Bad_Value );
          LongInt( B_No_Memory ):
            My_Result := LongInt( B_No_Memory );
          LongInt( B_No_More_Sems ):
            My_Result := LongInt( B_No_More_Sems );
          else
            My_Result := B_No_Error;
        End; {case}
       {$EndIf} {BeOS}

       {$IfDef MSDOS}
        If Start_Set
          then
            Semaphore := 1
          else
            Semaphore := 0;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       {$IfDef FreePascal}
        If Start_Set
          then
            Start_Value := 1
          else
            Start_Value := 0;
        My_Result := DOSCreateMutexSem( Nil, LongInt( Semaphore ), DC_Sem_Shared, Start_Value );
       {$Else}
        My_Result := DOSCreateMutexSem( Nil, Semaphore, DC_Sem_Shared, Start_Set );
       {$EndIf} {FP}
       {$EndIf} {OS/2}

       {$IfDef Posix}
       { Allocate the memory record }
        If Memory_Semaphore = Nil
          then
            Begin
              Semaphore := Nil;
              New( Semaphore )
            End
          else
            Begin
              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
              If My_Result = 0
                then
                  Begin
                    Semaphore := Nil;
                    New( Semaphore );
                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                  End;
            End;
        If ( Semaphore <> Nil ) and ( My_Result = 0 )
          then
            Begin
              Case Start_Set of
                True:
                  Start_Value := 0;
                False:
                  Start_Value := 1;
              End; {case}
              If Sem_Init( Semaphore^, 0, Start_Value ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
            End
          else
            My_Result := ENoMem;
       {$EndIf} {Posix}

       {$IfDef System5}
        Semaphore := Nil;
       { Attempt to lock the mutex semaphore }
        If Lock = Non_Lock
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Lock error ', EFault );
             {$EndIf}
              Start_Mutex_Semaphore := EFault;
              Exit;
            End;
        My_Result := SemLock5( Mutex_Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SemLock5( Mutex_Lock ) error ', My_Result );
             {$EndIf}
              Start_Mutex_Semaphore := My_Result;
              Exit;
            End;
       { Now check the free mutex semaphore list }
        If Unused_Mutex_Semaphores <> Nil
          then
            Begin
             { Get a semaphore off the unused semaphore list }
              Semaphore := Unused_Mutex_Semaphores;
              Unused_Mutex_Semaphores := Semaphore^.Next_Link;
             { Clear the mutex lock semaphore }
              My_Result := SemClear5( Mutex_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemClear5( Mutex_Lock ) error ', My_Result );
                   {$EndIf}
                    Start_Mutex_Semaphore := My_Result;
                    Exit;
                  End;
            End
          else
            Begin
             { Allocate a semaphore set from the operating system }
              Semaphore_ID := SemGet( IPC_Private, Sem_Set_Size, Perms );
              If Semaphore_Id = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemGet error ', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                   { Fill the semaphore list }
                    For Index := 1 to Sem_Set_Size do
                      Begin
                        Semaphore_Node := Nil;
                        If Memory_Semaphore = Nil
                          then
                            New( Semaphore_Node )
                          else
                            Begin
                              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
                              If My_Result = 0
                                then
                                  Begin
                                    New( Semaphore_Node );
                                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                                  End;
                            End;
                        If ( Semaphore_Node <> Nil ) and ( My_Result = 0 )
                          then
                            Begin
                              Semaphore_Node^.Next_Link := Unused_Mutex_Semaphores;
                              Semaphore_Node^.Semaphore_Id := Semaphore_Id;
                              Semaphore_Node^.Semaphore_Number := Pred( Index );
                              Unused_Mutex_Semaphores := Semaphore_Node;
                            End
                          else
                            Begin
                              My_Result := ENoMem;
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': New() error ', My_Result );
                             {$EndIf}
                             { Clear the mutex lock semaphore }
                              My_Result := SemClear5( Mutex_Lock );
                              If My_Result <> 0
                                then
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLnInt( Trace_File, Title + ': SemClear5( Mutex_Lock ) error ', My_Result );
                                   {$EndIf}
                                  End;
                              Start_Mutex_Semaphore := My_Result;
                              Exit;
                            End;
                      End;
                   { Double check the semaphore list }
                    If Unused_Mutex_Semaphores = Nil
                      then
                        Begin
                          My_Result := ERange;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Semaphore list fill error ', My_Result );
                         {$EndIf}
                        End
                      else
                        Begin
                         { Get a semaphore off the unused semaphore list }
                          Semaphore := Unused_Mutex_Semaphores;
                          Unused_Mutex_Semaphores := Semaphore^.Next_Link;
                        End;
                  End;
             { Clear the mutex lock semaphore }
              My_Result := SemClear5( Mutex_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemClear5( Mutex_Lock ) error ', My_Result );
                   {$EndIf}
                    Start_Mutex_Semaphore := My_Result;
                    Exit;
                  End;
            End;
        If Semaphore <> Nil
          then
            Begin
             { Initialize the semaphore }
              Semaphore^.Next_Link := Nil;
              If Start_Set
                then
                  Start_Value := 0 {0=set}
                else
                  Start_Value := 1; {1=clear}
              If SemCtl( Semaphore^.Semaphore_ID, Semaphore^.Semaphore_Number, SetVal, Pointer( Start_Value ) ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemCtl error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        Semaphore := CreateMutex( Nil, Start_Set, Nil );
        My_Result := GetLastError;
       {$EndIf} {Windows}

       { Set the return code }
        Start_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  End mutex semaphore.

    As previously defined.

***************************************)

    Function End_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
      Const
        Title = 'End_Mutex_Semaphore';
      Var
       {$IfDef BeOS}
        Count: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: SemBuf;
       {$EndIf}
       {$IfDef Posix}
        Count: LongInt;
       {$EndIf}
        My_Result: Result_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Semaphore );
          Dec( Count );
        Until ( My_Result <> B_Interrupted ) or ( Count <= 0 );
        If My_Result = B_No_Error
          then
            My_Result := Delete_Sem( Semaphore );
       {$EndIf} {BeOS}

       {$IfDef MSDOS}
        If Request_Semaphore( Semaphore )
          then
            My_Result := 0
          else
            My_Result := 106;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
        Repeat
         {$IfDef FreePascal}
          My_Result := DosRequestMutexSem( Semaphore, LongWord( Sem_Indefinite_Wait ) );
         {$Else}
          My_Result := DosRequestMutexSem( Semaphore, Sem_Indefinite_Wait );
         {$EndIf} {FP}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DOSRequestMutexSem returned', My_Result );
               {$EndIf}
              End;
        Until My_Result <> Error_Interrupt;
        If My_Result = 0
          then
            Begin
              My_Result := DosEnterCritSec;
              If My_Result = 0
                then
                  Begin
                    My_Result := DOSReleaseMutexSem( Semaphore );
                    If My_Result = 0
                      then
                        My_Result := DOSCloseMutexSem( Semaphore );
                    DosExitCritSec;
                  End
                else
                  Begin
                    DOSBeep( 2000, 100 );
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DosEnterCritSec error ', My_Result );
                   {$EndIf}
                    RunError( My_Result );
                  End;
            End;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If ( Semaphore <> Nil ) and ( Semaphore <> Memory_Semaphore ) and ( Memory_Semaphore <> Nil )
          then
            Begin
              Count := Maximum_Wait;
              Repeat
                If Sem_Wait( Semaphore^ ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                 Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
              If ( Count > 0 ) and ( My_Result = 0 )
                then
                  Begin
                    If Sem_Destroy( Semaphore^ ) = -1
                      then
                        My_Result := Get_ErrNo
                      else
                        My_Result := 0;
                    If Memory_Semaphore <> Nil
                      then
                        Begin
                          My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
                          If My_Result = 0
                            then
                              Begin
                                Dispose( Semaphore );
                                My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                              End;
                        End;
                    Semaphore := Nil;
                  End
                else
                  My_Result := ETime;
            End
          else
            My_Result := Efault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If ( Semaphore <> Nil ) and ( Semaphore <> Memory_Semaphore ) and ( Memory_Semaphore <> Nil )
          then
            Begin
             { Acquire the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemAcquire;
              Semaphore_Operation.Sem_Flg := 0;
              Count := Maximum_Wait;
              Repeat
                If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp( Semaphore, Acquire ) error ', My_Result );
                   {$EndIf}
                  End
                else
                  Begin { Return the semaphore to the list }
                   { Attempt to lock the mutex semaphore }
                    If Lock = Non_Lock
                      then
                        Begin
                          End_Mutex_Semaphore := EFault;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': exiting, Lock error ', EFault );
                         {$EndIf}
                          Exit;
                        End;
                    My_Result := SemLock5( Mutex_Lock );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemLock5( Mutex_Lock ) error ', My_Result );
                         {$EndIf}
                          End_Mutex_Semaphore := My_Result;
                          Exit;
                        End;
                   { Return the semaphore to the mutex list }
                    Semaphore^.Next_Link := Unused_Mutex_Semaphores;
                    Unused_Mutex_Semaphores := Semaphore;
                   { Clear the mutex lock semaphore }
                    My_Result := SemClear5( Mutex_Lock );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemClear5( Mutex_Lock ) error ', My_Result );
                         {$EndIf}
                          End_Mutex_Semaphore := My_Result;
                          Exit;
                        End;
                    Semaphore := Nil;
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        My_Result := WaitForSingleObject( Semaphore, Infinite );
        If My_Result = Wait_Failed
          then
            My_Result := GetLastError
          else
            If CloseHandle( Semaphore )
              then
                Begin
                  My_Result := 0;
                  Semaphore := 0;
                End
              else
                My_Result := GetLastError;
       {$EndIf} {Win}

       { Set the return code }
        End_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Request mutex semaphore.

    As previously defined.

***************************************)

    Function Request_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
      Const
        Title = 'Request_Mutex_Semaphore';
      Var
        My_Result: Result_Type;
       {$IfDef BeOS}
        Count: LongInt;
       {$EndIf}
       {$IfDef MSDOS}
        Count: Integer;
        Change: Boolean;
       {$EndIf}
       {$IfDef Posix}
        Count: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Semaphore );
          Dec( Count );
        Until ( My_Result <> B_Interrupted ) or ( Count <= 0 );
       {$EndIf} {BeOS}

       {$IfDef MSDOS}
       { This loop takes control if the semaphore is locked by another thread. }
        Count := Maximum_Wait;
        Repeat
         {$IfDef UseAssembler}
          Asm
            LEs Di, Semaphore
            Mov Al, 1
            Lock
              XChg Al, [ Es:Di ]
            Test Al, Al
            Mov Change, False
            JNE @Done
            Mov Change, True
            @Done:
          End;
         {$Else}
          Change := Semaphore = 0;
          If Change
            then
              Semaphore := 1;
         {$EndIf} {Assembler}
          If not Change
            then
              Begin
                Semaphore_Wait := True;
                Delay( Get_Wait_Time );
              End;
           Dec( Count );
        Until Change or ( Count <= 0 );
        Semaphore_Wait := False;
        If Change
          then
            My_Result := 0
          else
            My_Result := 106;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
        Repeat
         {$IfDef FreePascal}
          My_Result := DosRequestMutexSem( Semaphore, LongWord( Sem_Indefinite_Wait ) );
         {$Else}
          My_Result := DosRequestMutexSem( Semaphore, Sem_Indefinite_Wait );
         {$EndIf} {FP}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DosRequestMutxSem returned', My_Result );
               {$EndIf}
              End;
        Until My_Result <> Error_Interrupt;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              Count := Maximum_Wait;
              Repeat
                If Sem_Wait( Semaphore^ ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                 Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to acquire the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemAcquire;
              Semaphore_Operation.Sem_Flg := 0;
              Count := Maximum_Wait;
              Repeat
                If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                 Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        My_Result := WaitForSingleObject( Semaphore, Infinite );
        Case My_Result of
          Wait_Abandoned:
            My_Result := 0;
          Wait_Failed:
            My_Result := GetLastError;
        End; {case}
       {$EndIf} {Win}

       { Set the return code }
        Request_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Request mutex semaphores.

    As previously defined.

***************************************)

    Function Request_Mutex_Semaphores( Var Semaphore1, Semaphore2: Semaphore_Type ): Integer_Type;
      Const
        Title = 'Request_Mutex_Semaphores';
        Test_Other = False; { Set to false to test }
      Var
        My_Result: Result_Type;
       {$IfDef BeOS}
        Done: Boolean;
       {$EndIf}
       {$IfDef MSDOS}
        Count: Integer;
        Change1,
        Change2: Boolean;
       {$EndIf}
       {$IfDef OS2}
        Which_One,
        Other_Error_Code: LongInt;
       {$IfDef FreePascal}
        Multiple_Semaphore: LongInt;
        Semaphore_Array: packed Array[ 1 .. 2 ] of TSemRecord;
        Semaphore_Pass: TSemArray absolute Semaphore_Array;
       {$Else}
        Multiple_Semaphore: HMux;
        Semaphore_Array: packed Array[ 1 .. 2 ] of SemRecord;
       {$EndIf} {FP}
       {$EndIf} {OS/2}
       {$IfDef Posix}
        Count: LongInt;
        Done: Boolean;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: packed Array[ 1 .. 4 ] of SemBuf;
        Done: Boolean;
       {$EndIf}
       {$IfDef WindowsAll}
        Semaphore_Array: packed Array[ 1 .. 2 ] of Handle;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Done := False;
        Repeat
          My_Result := Acquire_Sem( Semaphore1 );
          If My_Result = B_No_Error
            then
              Begin
                My_Result := Acquire_Sem_Etc( Semaphore2, 1, B_Relative_TimeOut, 0 );
                If My_Result = B_No_Error
                  then
                    Done := True
                  else
                    If ( My_Result = B_Would_Block ) or ( My_Result = B_Interrupted )
                      then
                        My_Result := Release_Sem( Semaphore1 )
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': *** Acquire_Sem_Etc error', My_Result );
                         {$EndIf}
                        End;
              End
            else
              If My_Result = B_Interrupted
                then
                  My_Result := Snooze( 0 )
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': *** Acquire_Sem error', My_Result );
                   {$EndIf}
                  End;
        Until Done or ( My_Result <> B_No_Error );
       {$EndIf} {BeOS}

       {$IfDef MSDOS}
       { This loop takes control if the semaphore is locked by another thread. }
        Count := Maximum_Wait;
        Repeat
         {$IfDef UseAssembler}
          Asm
            LEs Di, Semaphore1
            Mov Al, 1
            Lock
              XChg Al, [ Es:Di ]
            Test Al, Al
            Mov Change1, False
            JNE @Done1
            Mov Change1, True
            @Done1:
            LEs Di, Semaphore2
            Mov Al, 1
            Lock
              XChg Al, [ Es:Di ]
            Test Al, Al
            Mov Change2, False
            JNE @Done2
            Mov Change2, True
            @Done2:
          End;
         {$Else}
          Change1 := Semaphore1 = 0;
          If Change1
            then
              Semaphore1 := 1;
          Change2 := Semaphore2 = 0;
          If Change2
            then
              Semaphore2 := 1;
         {$EndIf} {Assembler}
          If not ( Change1 and Change2 )
            then
              Begin
                Semaphore_Wait := True;
                Delay( Get_Wait_Time );
              End;
          Dec( Count );
        Until ( Change1 and Change2 ) or ( Count <= 0 );
        Semaphore_Wait := False;
        If Change1 and Change2
          then
            My_Result := 0
          else
            My_Result := 106;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       {$IfDef SpeedPascal}
        Semaphore_Array[ 1 ].hSemCur := Semaphore1;
        Semaphore_Array[ 1 ].ulUser := 1;
        Semaphore_Array[ 2 ].hSemCur := Semaphore2;
        Semaphore_Array[ 2 ].ulUser := 2;
        My_Result := DosCreateMuxWaitSem( Nil, Multiple_Semaphore, 2, Semaphore_Array, DCMW_Wait_All );
       {$Else}
       {$IfDef VirtualPascal}
        Semaphore_Array[ 1 ].hSemCur := HSem( Semaphore1 );
        Semaphore_Array[ 1 ].ulUser := 1;
        Semaphore_Array[ 2 ].hSemCur := HSem( Semaphore2 );
        Semaphore_Array[ 2 ].ulUser := 2;
        My_Result := DosCreateMuxWaitSem( Nil, Multiple_Semaphore, 2, Semaphore_Array[ 1 ], DCMW_Wait_All );
       {$Else}
       {$IfDef FreePascal}
        Semaphore_Array[ 1 ].Semaphore := Semaphore1;
        Semaphore_Array[ 1 ].User := 1;
        Semaphore_Array[ 2 ].Semaphore := Semaphore2;
        Semaphore_Array[ 2 ].User := 2;
        My_Result := DosCreateMuxWaitSem( Nil, Multiple_Semaphore, 2, Semaphore_Pass, DCMW_Wait_All );
       {$Else}
        Not yet finished.
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
        If My_Result = 0
          then
            Begin
              Repeat
               {$IfDef FreePascal}
                My_Result := DosWaitMuxWaitSem( Multiple_Semaphore, LongInt( Sem_Indefinite_Wait ), Which_One );
               {$Else}
               {$IfDef Sibyl}
                My_Result := DosWaitMuxWaitSem( Multiple_Semaphore, Sem_Indefinite_Wait, LongWord( Which_One ) );
               {$Else}
                My_Result := DosWaitMuxWaitSem( Multiple_Semaphore, Sem_Indefinite_Wait, Which_One );
               {$EndIf} {S}
               {$EndIf} {FP}
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': DosWaitMuxWaitSem returned', My_Result );
                     {$EndIf}
                    End;
              Until My_Result <> Error_Interrupt;
              Other_Error_Code := DosCloseMuxWaitSem( Multiple_Semaphore );
              If Other_Error_Code <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': DosCloseMuxWaitSem error ', Other_Error_Code );
                   {$EndIf}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DosCreateMuxWaitSem error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If ( Semaphore1 <> Nil ) and ( Semaphore2 <> Nil )
          then
            Begin
              Done := False;
              Repeat
                Count := Maximum_Wait;
                Repeat
                  My_Result := 0;
                  If Sem_Wait( Semaphore1^ ) = 0
                    then
                      If Sem_TryWait( Semaphore2^ ) = 0
                        then
                          Done := True
                        else
                          Begin
                            My_Result := Get_ErrNo;
                            If My_Result in [ EAgain, EIntr ]
                              then
                                Begin
                                  If Sem_Post( Semaphore1^ ) = -1
                                    then
                                      My_Result := Get_ErrNo
                                    else
                                      My_Result := 0;
                                  USleep( 50 );  { DON'T CHANGE! }
                                End;
                          End
                    else
                      My_Result := Get_ErrNo;
                  Dec( Count );
                Until ( My_Result <> EIntr ) or ( Count <= 0 );
              Until Done or ( My_Result <> 0 );
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        My_Result := 0;
        If ( Semaphore1 <> Nil ) and ( Semaphore2 <> Nil )
          then
            If ( Semaphore1^.Semaphore_Id = Semaphore2^.Semaphore_Id ) and Test_Other
              then
                Begin
                 { This is the easiest to handle with one atomic operation, Linux appears to handle this situation properly }
                  Semaphore_Operation[ 1 ].Sem_Num := Semaphore1^.Semaphore_Number;
                  Semaphore_Operation[ 1 ].Sem_Op := SemAcquire;
                  Semaphore_Operation[ 1 ].Sem_Flg := 0;
                  Semaphore_Operation[ 2 ].Sem_Num := Semaphore2^.Semaphore_Number;
                  Semaphore_Operation[ 2 ].Sem_Op := SemAcquire;
                  Semaphore_Operation[ 2 ].Sem_Flg := 0;
                  Count := Maximum_Wait;
                  Repeat
                    If SemOp( Semaphore1^.Semaphore_Id, Semaphore_Operation[ 1 ], 2 ) = -1
                      then
                        Begin
                          My_Result := Get_ErrNo;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemOp( 1 ) error ', My_Result );
                         {$EndIf}
                        End
                      else
                        My_Result := 0;
                    Dec( Count );
                  Until ( My_Result <> EIntr ) or ( Count <= 0 );
                End
              else
                Begin
{t}              { this part may never be fixable due to the way linux
                   internally checks for deadlocks, it will stop the program }
                 { Set up the semaphore operation structures }
                  Semaphore_Operation[ 1 ].Sem_Num := Semaphore1^.Semaphore_Number;
                  Semaphore_Operation[ 1 ].Sem_Op := SemAcquire;
                  Semaphore_Operation[ 1 ].Sem_Flg := 0;

                  Semaphore_Operation[ 2 ].Sem_Num := Semaphore2^.Semaphore_Number;
                  Semaphore_Operation[ 2 ].Sem_Op := SemAcquire;
                  Semaphore_Operation[ 2 ].Sem_Flg := IPC_NoWait;

                  Semaphore_Operation[ 3 ].Sem_Num := Semaphore2^.Semaphore_Number;
                  Semaphore_Operation[ 3 ].Sem_Op := SemAcquire;
                  Semaphore_Operation[ 3 ].Sem_Flg := IPC_NoWait;

                  Semaphore_Operation[ 4 ].Sem_Num := Semaphore1^.Semaphore_Number;
                  Semaphore_Operation[ 4 ].Sem_Op := SemClear;
                  Semaphore_Operation[ 4 ].Sem_Flg := IPC_NoWait;
                 { Start up the loop }
                  Done := False;
                  Count := Maximum_Wait;
                  Repeat
                    If SemOp( Semaphore1^.Semaphore_Id, Semaphore_Operation[ 1 ], 1 ) = -1
                      then
                        Begin
                          My_Result := Get_ErrNo;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemOp( 1 ) error ', My_Result );
                         {$EndIf}
                         {$IfDef ExitOnError}
                          Request_Mutex_Semaphores := My_Result;
                          Exit;
                         {$Else}
                          RunError( My_Result );
                         {$EndIf}
                        End;
                    If SemOp( Semaphore2^.Semaphore_Id, Semaphore_Operation[ 2 ], 1 ) = -1
                      then
                        Begin
                          If SemOp( Semaphore1^.Semaphore_Id, Semaphore_Operation[ 4 ], 1 ) = -1
                            then
                              Begin
                                My_Result := Get_ErrNo;
                               {$IfDef Trace}
                                TWriteLnInt( Trace_File, Title + ': SemOp( 4 ) error ', My_Result );
                               {$EndIf}
                               {$IfDef ExitOnError}
                                Request_Mutex_Semaphores := My_Result;
                                Exit;
                               {$Else}
                                RunError( My_Result );
                               {$EndIf}
                              End;
                          USleep( 50 );  { DON'T CHANGE! }
                        End
                      else
                        Done := True;
                    Dec( Count );
                  Until Done or ( Count <= 0 );
                  If Count <= 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ': Out of range' );
                       {$EndIf}
                       {$IfDef ExitOnError}
                        Request_Mutex_Semaphores := Out_Of_Range;
                        Exit;
                       {$Else}
                        RunError( Out_Of_Range );
                       {$EndIf}
                      End;
                End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphores error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        Semaphore_Array[ 1 ] := Semaphore1;
        Semaphore_Array[ 2 ] := Semaphore2;
       {$IfDef SpeedPascal}
        My_Result := WaitForMultipleObjects( 2, LongInt( @Semaphore_Array ), True, Infinite );
       {$Else}
        My_Result := WaitForMultipleObjects( 2, @Semaphore_Array, True, Infinite );
       {$EndIf} {SP}
        If My_Result = Wait_Failed
          then
            My_Result := GetLastError
          else
            If My_Result <> Wait_TimeOut
              then
                If LongInt( My_Result ) >= Wait_Object_0
                  then
                    My_Result := 0;
       {$EndIf} {Win}

       { Set the return code }
        Request_Mutex_Semaphores := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Release mutex semaphore.

    As previously defined.

***************************************)

    Function Release_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
      Const
        Title = 'Release_Mutex_Semaphore';
      Var
        My_Result: Integer_Type;
       {$IfDef System5}
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        My_Result := Release_Sem( Semaphore );
       {$EndIf}

       {$IfDef MSDOS}
        If Semaphore = 0
          then
            My_Result := 1
          else
            My_Result := 0;
        Semaphore := 0;
       {$EndIf}

       {$IfDef OS2}
        My_Result := DosReleaseMutexSem( Semaphore );
       {$EndIf}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              If Sem_Post( Semaphore^ ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
            End
          else
            My_Result := EFault;
       {$EndIf}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to clear the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemClear;
              Semaphore_Operation.Sem_Flg := IPC_NoWait;
              If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If ReleaseMutex( Semaphore )
          then
            My_Result := 0
          else
            My_Result := GetLastError;
       {$EndIf} {Win}

       { Set the return code }
        Release_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set mutex semaphore.

    As previously defined.

***************************************)

    Function Set_Mutex_Semaphore( Var Semaphore: Semaphore_Type ): Integer_Type;
      Const
        Title = 'Set_Mutex_Semaphore';
      Var
        My_Result: Result_Type;
       {$IfDef BeOS}
        Count: LongInt;
       {$EndIf}
       {$IfDef Posix}
        Count: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Semaphore );
          Dec( Count );
        Until ( My_Result <> B_Interrupted ) or ( Count <= 0 );
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore := 1;
        My_Result := 0;
       {$EndIf}

       {$IfDef OS2}
        Repeat
         {$IfDef FreePascal}
          My_Result := DosRequestMutexSem( Semaphore, LongWord( Sem_Indefinite_Wait ) );
         {$Else}
          My_Result := DosRequestMutexSem( Semaphore, Sem_Indefinite_Wait );
         {$EndIf} {FP}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': DosRequestMutexSem returned', My_Result );
               {$EndIf}
              End;
        Until My_Result <> Error_Interrupt;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              Count := Maximum_Wait;
              Repeat
                If Sem_Wait( Semaphore^ ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to lock the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemAcquire;
              Semaphore_Operation.Sem_Flg := 0;
              Count := Maximum_Wait;
              Repeat
                If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
                Dec( Count );
              Until ( My_Result <> EIntr ) or ( Count <= 0 );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        My_Result := WaitForSingleObject( Semaphore, Infinite );
        Case My_Result of
          Wait_Abandoned:
            My_Result := 0;
          Wait_Failed:
            My_Result := GetLastError;
          Wait_Object_0:
            My_Result := 0;
        End; {case}
       {$EndIf} {Win}

       { Set the return code }
        Set_Mutex_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start signal semaphore.

    As previously defined.

***************************************)

    Function Start_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type; Start_Posted: Boolean ): Integer_Type;
      Const
        Title = 'Start_Signal_Semaphore';
      Var
        My_Result: Integer_Type;
       {$IfDef Posix}
        Start_Value: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count,
        Start_Value,
        Semaphore_Id: LongInt;
        Index: 0 ..Sem_Set_Size;
        Semaphore_Node: Semaphore_Type;
       {$EndIf} {System5}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;

       {$IfDef BeOS}
        Semaphore := Start_Posted;
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore := Start_Posted;
       {$EndIf}

       {$IfDef OS2}
        Semaphore := 0;
        My_Result := DOSCreateEventSem( Nil, Semaphore, DC_Sem_Shared, Start_Posted );
       {$EndIf}

       {$IfDef Posix}
        Semaphore := Nil;
        If Memory_Semaphore = Nil
          then
            New( Semaphore )
          else
            Begin
              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
              If My_Result = 0
                then
                  Begin
                    New( Semaphore );
                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                  End;
            End;
        If ( Semaphore <> Nil ) and ( My_Result = 0 )
          then
            Begin
              If Start_Posted
                then
                  Start_Value := 1
                else
                  Start_Value := 0;
              If Sem_Init( Semaphore^, 0, Start_Value ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
            End
          else
            My_Result := ENoMem;
       {$EndIf} {Posix}

       {$IfDef System5}
        Semaphore := Nil;
       { Attempt to lock the event semaphore }
        If Lock = Non_Lock
          then
            Begin
              Start_Signal_Semaphore := EFault;
              Exit;
            End;
        My_Result := SemLock5( Signal_Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': SemLock5( Signal_Lock ) error ', My_Result );
             {$EndIf}
              Start_Signal_Semaphore := My_Result;
              Exit;
            End;
       { Now check the event semaphore list }
        If Unused_Event_Semaphores <> Nil
          then
            Begin
             { Get a semaphore off the unused semaphore list }
              Semaphore := Unused_Event_Semaphores;
              Unused_Event_Semaphores := Semaphore^.Next_Link;
             { Clear the event lock semaphore }
              My_Result := SemClear5( Signal_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemClear5( Signal_Lock ) error ', My_Result );
                   {$EndIf}
                    Start_Signal_Semaphore := My_Result;
                    Exit;
                  End;
            End
          else
            Begin
             { Allocate a semaphore set from the operating system }
              Semaphore_ID := SemGet( IPC_Private, Sem_Set_Size, Perms );
              If Semaphore_Id = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemGet error ', My_Result );
                   {$EndIf}
                  End
                else
                  Begin
                   { Fill the semaphore list }
                    For Index := 1 to Sem_Set_Size do
                      Begin
                        Semaphore_Node := Nil;
                        New( Semaphore_Node );
                        If Semaphore_Node <> Nil
                          then
                            Begin
                              Semaphore_Node^.Next_Link := Unused_Event_Semaphores;
                              Semaphore_Node^.Semaphore_Id := Semaphore_Id;
                              Semaphore_Node^.Semaphore_Number := Pred( Index );
                              Unused_Event_Semaphores := Semaphore_Node;
                            End
                          else
                            Begin
                              My_Result := ENoMem;
                             {$IfDef Trace}
                              TWriteLnInt( Trace_File, Title + ': New() error ', My_Result );
                             {$EndIf}
                             { Clear the event lock semaphore }
                              My_Result := SemClear5( Signal_Lock );
                              If My_Result <> 0
                                then
                                  Begin
                                   {$IfDef Trace}
                                    TWriteLnInt( Trace_File, Title + ': SemClear5( Signal_Lock ) error ', My_Result );
                                   {$EndIf}
                                  End;
                              Start_Signal_Semaphore := My_Result;
                              Exit;
                            End;
                      End;
                   { Double check the semaphore list }
                    If Unused_Event_Semaphores = Nil
                      then
                        Begin
                          My_Result := ERange;
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': Semaphore list fill error ', My_Result );
                         {$EndIf}
                        End
                      else
                        Begin
                         { Get a semaphore off the unused semaphore list }
                          Semaphore := Unused_Event_Semaphores;
                          Unused_Event_Semaphores := Semaphore^.Next_Link;
                        End;
                  End;
             { Clear the event lock semaphore }
              My_Result := SemClear5( Signal_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemClear5( Signal_Lock ) error ', My_Result );
                   {$EndIf}
                    Start_Signal_Semaphore := My_Result;
                    Exit;
                  End;
            End;
        If Semaphore <> Nil
          then
            Begin
             { Initilize the semaphore }
              Semaphore^.Next_Link := Nil;
              If Start_Posted
                then
                  Start_Value := 0 {set}
                else
                  Start_Value := 1; {clear}
              If SemCtl( Semaphore^.Semaphore_ID, Semaphore^.Semaphore_Number, SetVal, Pointer( Start_Value ) ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemCtl error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        Semaphore := CreateEvent( Nil, True, Start_Posted, Nil );
        If Semaphore <> 0
          then
            My_Result := 0
          else
            My_Result := GetLastError;
       {$EndIf} {Win}

       { Set the return code }
        Start_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  End signal semaphore.

    As previously defined.

***************************************)

    Function End_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;
      Const
        Title = 'End_Signal_Semaphore';
      Var
        My_Result: Integer_Type;
       {$IfDef System5}
        Count: LongInt;
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Semaphore := True;
        My_Result := 0;
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore := True;
        My_Result := 0;
       {$EndIf}

       {$IfDef OS2}
        If Semaphore <> 0
          then
            Begin
              My_Result := DOSCloseEventSem( Semaphore );
              Semaphore := 0;
            End
          else
            My_Result := Invalid_Handle;
       {$EndIf}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              If Sem_Destroy( Semaphore^ ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
              If Memory_Semaphore = Nil
                then
                  Begin
                    Dispose( Semaphore );
                    Semaphore := Nil;
                  End
                else
                  Begin
                    My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
                    If My_Result = 0
                      then
                        Begin
                          Dispose( Semaphore );
                          My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                          Semaphore := Nil;
                        End;
                  End;
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Clear the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemClear;
              Semaphore_Operation.Sem_Flg := IPC_NoWait;
              If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp( Semaphore, Clear ) error ', My_Result );
                   {$EndIf}
                  End
                else
                  Begin { Return the semaphore to the list }
                   { Attempt to lock the event semaphore }
                    If Lock = Non_Lock
                      then
                        Begin
                          End_Signal_Semaphore := EFault;
                          Exit;
                        End;
                    My_Result := SemLock5( Signal_Lock );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemLock5( Signal_Lock ) error ', My_Result );
                         {$EndIf}
                          End_Signal_Semaphore := My_Result;
                          Exit;
                        End;
                   { Put the semaphore back in the list }
                    Semaphore^.Next_Link := Unused_Event_Semaphores;
                    Unused_Event_Semaphores := Semaphore;
                   { Clear the event lock semaphore }
                    My_Result := SemClear5( Signal_Lock );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLnInt( Trace_File, Title + ': SemClear5( Signal_Lock ) error ', My_Result );
                         {$EndIf}
                          End_Signal_Semaphore := My_Result;
                          Exit;
                        End;
                    Semaphore := Nil;
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If Semaphore <> 0
          then
            If CloseHandle( Semaphore )
              then
                My_Result := 0
              else
                My_Result := GetLastError
          else
            My_Result := Invalid_Handle;
        Semaphore := 0;
       {$EndIf}

       { Set the return code }
        End_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Wait signal semaphore.

    As previously defined.

***************************************)

    Function Wait_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;
      Const
        Title = 'Wait_Signal_Semaphore';
      Var
        My_Result: Result_Type;
       {$IfDef Posix}
        Value: LongInt;
       {$EndIf}
       {$IfDef System5}
        Semaphore_Operation: SemBuf;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Repeat
          My_Result := Snooze( 50 );
        Until Semaphore;
        My_Result := 0;
       {$EndIf}

       {$IfDef MSDOS}
        Repeat
          Delay( 10 );
        Until Semaphore;
        My_Result := 0;
       {$EndIf}

       {$IfDef OS2}
        If Semaphore <> 0
          then
            Repeat
             {$IfDef FreePascal}
              My_Result := DOSWaitEventSem( Semaphore, LongWord( Sem_Indefinite_Wait ) );
             {$Else}
              My_Result := DOSWaitEventSem( Semaphore, Sem_Indefinite_Wait );
             {$EndIf} {FP}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': DOSWaitEventSem returned', My_Result );
             {$EndIf}
            Until My_Result <> Error_Interrupt
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        My_Result := 0;
        If Semaphore <> Nil
          then
            Begin
              Value := 0;
              Repeat
                If Sem_GetValue( Semaphore^, Value ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    If Value = 0
                      then
                        USleep( 50 );  { DON'T CHANGE! }
              Until ( Value <> 0 ) or ( My_Result <> 0 );
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to wait for the semaphore }
              Semaphore_Operation.Sem_Num := Semaphore^.Semaphore_Number;
              Semaphore_Operation.Sem_Op := SemWait;
              Semaphore_Operation.Sem_Flg := 0;
              Repeat
                If SemOp( Semaphore^.Semaphore_Id, Semaphore_Operation, 1 ) = -1
                  then
                    My_Result := Get_ErrNo
                  else
                    My_Result := 0;
              Until My_Result <> EIntr;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemOp error ', My_Result );
                   {$EndIf}
                  End;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If Semaphore <> 0
          then
            Begin
              My_Result := WaitForSingleObject( Semaphore, Infinite );
              Case My_Result of
                Wait_Abandoned:
                  My_Result := 0;
                Wait_Failed:
                  My_Result := GetLastError;
                Wait_Object_0:
                  My_Result := 0;
              End; {case}
            End
          else
            My_Result := Invalid_Handle;
       {$EndIf} {Win}

       { Set the return code }
        Wait_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Post signal semaphore.

    As previously defined.

***************************************)

    Function Post_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;
      Const
        Title = 'Post_Signal_Semaphore';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Semaphore := True;
        My_Result := 0;
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore := True;
        My_Result := 0;
       {$EndIf}

       {$IfDef OS2}
        If Semaphore <> 0
          then
            Begin
              My_Result := DOSPostEventSem( Semaphore );
              If My_Result = Error_Already_Posted
                then
                  My_Result := No_Error;
            End
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              If Sem_Post( Semaphore^ ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  My_Result := 0;
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to post the semaphore }
              If SemCtl( Semaphore^.Semaphore_ID, Semaphore^.Semaphore_Number, SetVal, Pointer( 0 ) ) = -1 {1=clear} {0=set}
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemCtl error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If Semaphore <> 0
          then
            If SetEvent( Semaphore )
              then
                My_Result := 0
              else
                My_Result := GetLastError
          else
            My_Result := Invalid_Handle;
       {$EndIf} {Win}

       { Set the return code }
        Post_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Reset signal semaphore.

    As previously defined.

***************************************)

    Function Reset_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;
      Const
        Title = 'Reset_Signal_Semaphore';
      Var
       {$IfDef OS2}
       {$IfDef Ver30}
        Post_Count: LongWord;
       {$Else}
        Post_Count: LongInt;
       {$EndIf} {V3.0}
       {$EndIf} {OS/2}
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        Semaphore := False;
        My_Result := 0;
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore := False;
        My_Result := 0;
       {$EndIf}

       {$IfDef OS2}
        If Semaphore <> 0
          then
            Begin
              My_Result := DOSResetEventSem( Semaphore, Post_Count );
              If My_Result = Error_Already_Reset
                then
                  My_Result := No_Error;
            End
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              If Sem_TryWait( Semaphore^ ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                    If My_Result = EAgain
                      then
                        My_Result := 0;
                  End
                else
                  My_Result := 0;
            End
          else
            My_Result := EFault;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
             { Attempt to clear the semaphore }
              If SemCtl( Semaphore^.Semaphore_ID, Semaphore^.Semaphore_Number, SetVal, Pointer( 1 ) ) = -1 {1=clear} {0=set}
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemCtl error ', My_Result );
                   {$EndIf}
                  End
                else
                  My_Result := 0;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If Semaphore <> 0
          then
            If ResetEvent( Semaphore )
              then
                My_Result := 0
              else
                My_Result := GetLastError
          else
            My_Result := Invalid_Handle;
       {$EndIf} {Win}

       { Set the return code }
        Reset_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Check signal semaphore.

    As previously defined.

***************************************)

    Function Check_Signal_Semaphore( Var Semaphore: Signal_Semaphore_Type ): Integer_Type;
      Const
        Title = 'Check_Signal_Semaphore';
      Var
       {$IfDef OS2}
       {$IfNDef Sibyl}
        Post_Count: LongInt;
       {$Else}
        Post_Count: LongWord;
       {$EndIf} {S}
       {$EndIf} {OS2}
       {$IfDef Posix}
        Value: LongInt;
       {$EndIf}
        My_Result: Result_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfDef BeOS}
        If Semaphore
          then
            My_Result := 0
          else
            My_Result := 640;
       {$EndIf}

       {$IfDef MSDOS}
        If Semaphore
          then
            My_Result := 0
          else
            My_Result := 640;
       {$EndIf}

       {$IfDef OS2}
        If Semaphore <> 0
          then
            Begin
              My_Result := DOSQueryEventSem( Semaphore, Post_Count );
              If My_Result = No_Error
                then
                  If Post_Count > 0
                    then
                      My_Result := 0
                    else
                      My_Result := 640;
            End
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf}

       {$IfDef Posix}
        If Semaphore <> Nil
          then
            Begin
              Value := 0;
              If Sem_GetValue( Semaphore^, Value ) = -1
                then
                  My_Result := Get_ErrNo
                else
                  If Value = 0
                    then
                      My_Result := 640
                    else
                      My_Result := 0;
            End
          else
            My_Result := EFault;
       {$EndIf}

       {$IfDef System5}
        If Semaphore <> Nil
          then
            Begin
              If SemCtl( Semaphore^.Semaphore_ID, Semaphore^.Semaphore_Number, GetVal, Pointer( 0 ) ) = 0 {1=clear} {0=set}
                then
                  My_Result := 0
                else
                  My_Result := 640;
            End
          else
            Begin
              My_Result := EFault;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Invalid semaphore error ', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        If Semaphore <> 0
          then
            Begin
              My_Result := WaitForSingleObject( Semaphore, 0 );
              Case My_Result of
                Wait_Abandoned:
                  My_Result := 0;
                Wait_Failed:
                  My_Result := GetLastError;
              End; {case}
            End
          else
            My_Result := Invalid_Handle;
       {$EndIf}

       { Set the return code }
        Check_Signal_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Enter critical section.

    As previously defined.

***************************************)

    Procedure Enter_Critical_Section;
      Const
        Title = 'Enter_Critical_Section';
     {$IfDef BeOS}
      Var
        Count: LongInt;
        My_Result: Status_T;
     {$EndIf}
     {$IfDef OS2}
      Var
        My_Result: LongInt;
     {$EndIf}
     {$IfDef Posix}
      Var
        Count,
        My_Result: LongInt;
     {$EndIf}
     {$IfDef System5}
      Var
        Count,
        My_Result: LongInt;
     {$EndIf}
      Begin

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Lock );
          Dec( Count );
        Until ( My_Result <> LongInt( B_Interrupted ) ) or ( Count <= 0 );
        If My_Result <> B_Okay
          then
            Begin
             {$IfDef Debug}
              WriteLn( Title + ': Acquire_Sem error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {BeOS}

       {$IfDef OS2}
       {$IfDef Old}
        My_Result := DOSEnterCritSec;
       {$Else}
        If Lock <> 0
          then
            Begin
              Repeat
               {$IfDef FreePascal}
                My_Result := DosRequestMutexSem( Lock, LongWord( Sem_Indefinite_Wait ) );
               {$Else}
                My_Result := DosRequestMutexSem( Lock, Sem_Indefinite_Wait );
               {$EndIf}
              Until My_Result <> Error_Interrupt;
            End
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf} {Old}
        If My_Result <> 0
          then
            Begin
              DosBeep( 3000, 100 );
              RunError( My_Result );
            End;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        Count := Maximum_Wait;
        Repeat
          If Sem_Wait( Lock ) = 0
            then
              My_Result := 0
            else
              My_Result := Get_ErrNo;
          Dec( Count );
        Until ( My_Result <> EIntr ) or ( Count <= 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Debug}
              WriteLn( Title + ': Sem_Wait error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Lock = Non_Lock
          then
            RunError( EFault );
        My_Result := SemLock5( Critical_Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Debug}
              WriteLn( Title + ': SemLock5( Critical_Lock ) error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        EnterCriticalSection( Lock );
       {$EndIf}

      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit critical section.

    As previously defined.

***************************************)

    Procedure Exit_Critical_Section;
      Const
        Title = 'Exit_Critical_Section';
     {$IfDef BeOS}
      Var
        My_Result: Status_T;
     {$EndIf}
     {$IfDef OS2}
      Var
        My_Result: LongInt;
     {$EndIf}
     {$IfDef Posix}
      Var
        My_Result: LongInt;
     {$EndIf}
     {$IfDef System5}
      Var
        My_Result: LongInt;
     {$EndIf}
      Begin

       {$IfDef BeOS}
        My_Result := Release_Sem( Lock );
        If My_Result < B_Okay
          then
            Begin
             {$IfDef Debug}
              WriteLn( Title + ': Release_Sem error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {BeOS}

       {$IfDef OS2}
       {$IfDef Old}
        My_Result := DOSExitCritSec;
       {$Else}
        If Lock <> 0
          then
            My_Result := DOSReleaseMutexSem( Lock )
          else
            My_Result := Error_Invalid_Handle;
       {$EndIf} {old}
        If My_Result <> 0
          then
            Begin
              DosBeep( 3000, 100 );
              RunError( My_Result );
            End;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        If Sem_Post( Lock ) = -1
          then
            Begin
              My_Result := Get_ErrNo;
             {$IfDef Debug}
              WriteLn( Title + ': Sem_Post error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Posix}

       {$IfDef System5}
        If Lock = Non_Lock
          then
            RunError( EFault );
        My_Result := SemClear5( Critical_Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Debug}
              WriteLn( Title + ': SemClear5( Critical_Lock ) error ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        LeaveCriticalSection( Lock );
       {$EndIf}

      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Set semaphore error.

    This procedure sets the error code
    internally for the semaphore system.

***************************************)

    Procedure Set_Semaphore_Error( Error_Code: Integer_Type );
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Semaphore_Error starting, Error_Code is ', Error_Code );
       {$EndIf}

       {$IfDef MSDOS}
        Internal_Error_Code := Error_Code;
        My_Result := 0;
       {$Else}
       {$IfDef UseThreadVariable}
        Internal_Error_Code := Error_Code;
        My_Result := 0;
       {$Else}
        My_Result := Error_List.Add( Get_Thread_Identifier, Error_Code );
       {$EndIf} {TV}
       {$EndIf} {MSDOS}

       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Semaphore_Error finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start semaphore.

    As previously defined.

***************************************)

    Function Start_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Semaphore starting' );
       {$EndIf}
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
       { Set the return value }
        Start_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Start_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  End semaphore.

    As previously defined.

***************************************)

    Function End_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'End_Semaphore starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
       { Set the return value }
        End_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'End_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set semaphore.

    As previously defined.

***************************************)

    Function Set_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Set_Semaphore starting' );
       {$EndIf}
       { Set the semaphore }
        My_Result := Set_Mutex_Semaphore( Semaphore );
       { Set the return value }
        Set_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Set_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;


{----------------------------------------------------------------------------}

(***************************************

  Function:  Clear semaphore.

    As previously defined.

***************************************)

    Function Clear_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Clear_Semaphore starting' );
       {$EndIf}
       { Release the semaphore }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the return value }
        Clear_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Clear_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Request semaphore.

    As previously defined.

***************************************)

    Function Request_Semaphore( Var Semaphore: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Request_Semaphore starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Request_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Request_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Request semaphores.

    As previously defined.

***************************************)

    Function Request_Semaphores( Var Semaphore1, Semaphore2: Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Request_Semaphores starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Request_Mutex_Semaphores( Semaphore1, Semaphore2 );
       { Set the return code }
        Request_Semaphores := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Request_Semaphores finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Delay.

    As previously defined.

***************************************)

    Procedure Delay( Amount: LongInt );
      Var
        My_Result: Integer_Type;
       {$IfDef BeOS}
        Finish_Time,
        Current_Time: BigTime_T;
       {$EndIf}
       {$IfDef MSDOS}
        Finish_Time,
        Current_Time: LongInt;
        The_Registers: Registers;
        AmountWord: WordArray2 absolute Amount;
        FinishWord: WordArray2 absolute Finish_Time;
        CurrentWord: WordArray2 absolute Current_Time;
       {$EndIf} {MSDOS}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Delay starting' );
       {$EndIf}

       {$IfDef BeOS}
        Finish_Time := Real_Time_Clock_USecs + ( Amount * 1000 );
        Repeat
          My_Result := Snooze( 1000 );
          Current_Time := Real_Time_Clock_USecs;
        Until Current_Time > Finish_Time;
       {$EndIf}

       {$IfDef Linux}
        If Amount > 1000
          then
            My_Result := Sleep( Amount div 1000 );  { Do seconds }
        My_Result := USleep( ( Amount mod 1000 ) * 1000 );  { Do fractions of a seconds }
       {$EndIf}

       {$IfDef MSDOS}
       { Get starting clock count }
        The_Registers.Ax := 0;
        Intr( $1A, The_Registers );
        FinishWord[ 0 ] := The_Registers.Dx;
        FinishWord[ 1 ] := The_Registers.Cx;
       { Calculate the finish time }
        Finish_Time := Finish_Time + Trunc( Amount * 0.0182 );
        Repeat
         { Wait the specified time }
          The_Registers.Ah := $86;
          The_Registers.Dx := AmountWord[ 0 ];
          The_Registers.Cx := AmountWord[ 1 ];
          Intr( $15, The_Registers );
         { Read the current clock count }
          The_Registers.Ax := 0;
          Intr( $1A, The_Registers );
          CurrentWord[ 0 ] := The_Registers.Dx;
          CurrentWord[ 1 ] := The_Registers.Cx;
        Until Current_Time > Finish_Time;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
       {$IfDef FreePascal}
        Try
          DosSleep( Amount );
          My_Result := 0;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, 'Delay: Exception Occured!' );
         {$EndIf}
          My_Result := Exception_Occured;
        End;
       {$Else}
        My_Result := DosSleep( Amount );
       {$EndIf} {FP}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        Sleep( Amount );
       {$EndIf}

       {$IfDef Trace}
        TWriteLn( Trace_File, 'Delay finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Semaphore Error Code.

    As previously defined.

***************************************)

    Function Semaphore_Error_Code: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Semaphore_Error_Code starting' );
       {$EndIf}
       { Get the error code }
       {$IfDef MSDOS}
        Semaphore_Error_Code := Internal_Error_Code;
       {$Else}
       {$IfDef UseThreadVariable}
        Semaphore_Error_Code := Internal_Error_Code;
       {$Else}
        Semaphore_Error_Code := Error_List.Search( Get_Thread_Identifier );
       {$EndIf} {TV}
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Semaphore_Error_Code finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start event semaphore.

    As previously defined.

***************************************)

    Function Start_Event_Semaphore( Var Semaphore: Event_Semaphore_Type; Start_Posted: Boolean ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Start_Event_Semaphore starting' );
       {$EndIf}
       { Start the semaphore }
        My_Result := Start_Signal_Semaphore( Semaphore, Start_Posted );
       { Set the return code }
        Start_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Start_Event_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  End event semaphore.

    As previously defined.

***************************************)

    Function End_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'End_Event_Semaphore starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Signal_Semaphore( Semaphore );
       { Set the return code }
        End_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'End_Event_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Wait event semaphore.

    As previously defined.

***************************************)

    Function Wait_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Wait_Event_Semaphore starting' );
       {$EndIf}
       { Wait for the semaphore }
        My_Result := Wait_Signal_Semaphore( Semaphore );
       { Set the return code }
        Wait_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Wait_Event_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Post event semaphore.

    As previously defined.

***************************************)

    Function Post_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Post_Event_Semaphore starting' );
       {$EndIf}
       { Post the semaphore }
        My_Result := Post_Signal_Semaphore( Semaphore );
       { Set the return code }
        Post_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Post_Event_Semaphore finished result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Reset event semaphore.

    As previously defined.

***************************************)

    Function Reset_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Reset_Event_Semaphore starting' );
       {$EndIf}
       { Reset the semaphore }
        My_Result := Reset_Signal_Semaphore( Semaphore );
       { Set the return code }
        Reset_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Reset_Event_Semaphore finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Check event semaphore.

    As previously defined.

***************************************)

    Function Check_Event_Semaphore( Var Semaphore: Event_Semaphore_Type ): Boolean;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Check_Event_Semaphore starting' );
       {$EndIf}
       { Check the semaphore }
        My_Result := Check_Signal_Semaphore( Semaphore );
       { Set the return code }
        Check_Event_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Check_Event_Semaphore finished result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef ObjectSupport}
{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Semaphore object type - Start.

    This method starts the object's semaphore.  It
    returns true if successful, otherwise an error
    code is produced and accessable through the
    Get_Error_Code method, or the
    Semaphore_Error_Code function.

*************************************************)

    Constructor Semaphore_Object_Type.Start( Var Okay: Boolean );
      Const
        Title = 'Semaphore_Object_Type.Start';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
       { Set the return value }
        Okay := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Constructor:  Semaphore object type - Initialize.

    This method starts the object's semaphore and
    returns the status.  Zero indicates no error
    while anything else is an error code.

*************************************************)

    Constructor Semaphore_Object_Type.Initialize( Var My_Result: Integer_Type );
      Const
        Title = 'Semaphore_Object_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Semaphore object type - Finish.

    This method finishes use of the object
    semaphore and returns a boolean value if
    supported.  It returns the error code in the
    Get_Error_Code method, or in the
    Semaphore_Error_Code function.

*************************************************)

    Destructor Semaphore_Object_Type.Finish;
      Const
        Title = 'Semaphore_Object_Type.Finish';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
       {$IfNDef FreePascal} { Free pascal doesn't support parameters for destructors }
        Okay := My_Result = 0;
       {$EndIf}
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Semaphore object type - Uninitialize.

    This method finishes use of the object
    semaphore and returns the status; zero if
    successful, an error code otherwise.

*************************************************)

   {$IfNDef FreePascal}
    Destructor Semaphore_Object_Type.Uninitialize;
      Const
        Title = 'Semaphore_Object_Type.Uninitialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;
    {$EndIf} {FP}

(*************************************************

  Function:  Semaphore object type - Reserve.

    This function requests the use of the
    object through it's semaphore and returns the
    status which is in almost all occasions will
    be true.  If it's false the error code is
    accessable through the Get_Error_Code method
    or the Semaphore_Error_Code function.

*************************************************)

    Function Semaphore_Object_Type.Reserve: Boolean;
      Const
        Title = 'Semaphore_Object_Type.Reserve';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Request the semaphore }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Reserve := My_Result = 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Release.

    This function releases the use of the
    object through it's semaphore and returns the
    status.  The return code can be accessed
    through the Get_Error_Code method or the
    Semaphore_Error_Code function.

*************************************************)

    Function Semaphore_Object_Type.Release: Boolean;
      Const
        Title = 'Semaphore_Object_Type.Release';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Release the semaphore }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Release := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Semaphore object type - Internal set semaphore.

    This function does an unconditional set of the object's
    semaphore and returns the status.  The error code is
    accessable through the Get_Error_Code method or the
    Semaphore_Error_Code function.

***********************************************************)

    Function Semaphore_Object_Type.Internal_Set_Semaphore: Boolean;
      Const
        Title = 'Semaphore_Object_Type.Internal_Set_Semaphore';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the semaphore }
        My_Result := Set_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Internal_Set_Semaphore := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Get error code.

    This function returns the last error code
    revealing the reason why the last function
    would fail.

*************************************************)

    Function Semaphore_Object_Type.Get_Error_Code: Integer_Type;
      Const
        Title = 'Semaphore_Object_Type.Get_Error_Code';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       { Retreive the error code }
       {$IfDef MSDOS}
        My_Result := Internal_Error_Code;
       {$Else}
       {$IfDef UseThreadVariable}
        My_Result := Internal_Error_Code;
       {$Else}
        My_Result := Error_List.Search( Get_Thread_Identifier );
       {$EndIf} {TV}
       {$EndIf} {MSDOS}

       { Set the return value }
        Get_Error_Code := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Reserve with.

    This function requests the use of the object
    through it's semaphore and also requests the
    use of the co-object and returns the status
    which is in almost all occasions will be true.
    If not, the error code is accessable through
    the Get_Error_Code method, or the
    Semaphore_Error_Code function.

*************************************************)

    Function Semaphore_Object_Type.Reserve_With( Var Another: Semaphore_Object_Type ): Boolean;
      Const
        Title = 'Semaphore_Object_Type.Reserve_With';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve both semaphores }
        My_Result := Reserve_With_Fast( Another );
       { Set the return value }
        Reserve_With := My_Result = 0;
       { Store the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Reserve fast.

    This function requests the use of the
    object through it's semaphore and returns the
    status which is in almost all occasions will
    be zero, otherwise it's an error code.

*************************************************)

    Function Semaphore_Object_Type.Reserve_Fast: Integer_Type;
      Const
        Title = 'Semaphore_Object_Type.Reserve_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the semaphore }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Reserve_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Release fast.

    This function releases the use of the
    object through it's semaphore and returns the
    status.

*************************************************)

    Function Semaphore_Object_Type.Release_Fast: Integer_Type;
      Const
        Title = 'Semaphore_Object_Type.Release_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Release the semaphore }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Release_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Internal set fast.

    This function does an unconditional set of
    the object's semaphore and returns the status.
    Zero indicates success, otherwise it returns
    an error code.

*************************************************)

    Function Semaphore_Object_Type.Internal_Set_Fast: Integer_Type;
      Const
        Title = 'Semaphore_Object_Type.Internal_Set_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the semaphore }
        My_Result := Set_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Internal_Set_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore object type - Reserve with fast.

    This function requests the use of the object
    through it's semaphore and also requests the
    use of the co-object.  The function returns
    true if successful, otherwise an error code.

*************************************************)

    Function Semaphore_Object_Type.Reserve_With_Fast( Var Another: Semaphore_Object_Type ): Integer_Type;
      Const
        Title = 'Semaphore_Object_Type.Reserve_With_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve both semaphores }
        My_Result := Request_Mutex_Semaphores( Semaphore, Another.Semaphore );
       { Set the return code }
        Reserve_With_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {ObjectSupport}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Map semaphore error.

    As previously defined.

***************************************)

    Function Map_Semaphore_Error( Error_Code: Result_Type ): String;
      Var
        Hold: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Semaphore_Error starting' );
       {$EndIf}
        Case Error_Code of
         {$IfDef BeOS}
          B_No_Error:
            Hold := 'No error occurred';
          B_Bad_Sem_Id:
            Hold := 'Bad semaphore handle supplied';
          B_Interrupted:
            Hold := 'Acquisition interrupted by a signal';
          B_Bad_Value:
            Hold := 'Illegal count value';
          B_Would_Block:
            Hold := 'Semaphore is not available';
          B_Timed_Out:
            Hold := 'Timeout has expired';
          B_No_Memory:
            Hold := 'No more memory to allocate semaphore name';
          B_No_More_Sems:
            Hold := 'No more system semaphores are available';
          B_Bad_Team_Id:
            Hold := 'Bad team handle supplied';
         {$EndIf} {BeOS}
         {$IfDef Linux}
          EAcces:
            Hold := 'Permission denied';
          EAgain:
            Hold := 'Operation not completed, try again';
          EExist:
            Hold := 'Already exists, cannot create';
          EFault:
            Hold := 'Invalid address';
          EIDRm:
            Hold := 'Identifier removed';
          EIntr:
            Hold := 'Interrupted by signal';
          EInval:
            Hold := 'Invalid argument';
          ENoEnt:
            Hold := 'No entry, does not exist';
          ENoMem:
            Hold := 'Not enough memory for operation';
          ENoSpc:
            Hold := 'Not enough space/out of bounds';
          ERange:
            Hold := 'Value out of range';
          E2Big:
            Hold := 'Array too large';
         {$EndIf} {Lnx}
         {$IfDef MSDOS}
          Out_Of_Memory:
            Hold := 'Out of Memory';
         {$EndIf}
         {$IfDef OS2}
          No_Error:
            Hold := 'No error occurred';
          Error_Already_Posted:
            Hold := 'The semaphore was already posted';
          Error_Already_Reset:
            Hold := 'The semaphore was already reset';
          Error_Duplicate_Name:
            Hold := 'One of the names is a duplicate of another';
          Error_Empty_MuxWait:
            Hold := 'Empty MuxWait';
          Error_Not_Enough_Memory:
            Hold := 'Not enough memory to complete the request';
          Error_Invalid_Parameter:
            Hold := 'One of the parameters was invalid';
          Error_Invalid_Name:
            Hold := 'The names was invalid';
          Error_Too_Many_Handles:
            Hold := 'Too many handles';
          Error_Invalid_Handle:
            Hold := 'The supplied handle was invalid';
          Error_Interrupt:
            Hold := 'Interrupted';
          Error_Too_Many_Sem_Requests:
            Hold := 'Too many semaphore requests';
          Error_TimeOut:
            Hold := 'TimeOut error';
          Error_Not_Owner:
            Hold := 'Thread not owner';
          Error_Sem_Busy:
            Hold := 'Semaphore is busy';
          Error_Sem_Owner_Died:
            Hold := 'Semaphore''s owner died';
          Error_Ts_WakeUp:
            Hold := 'TS Wakeup error';
          Error_Too_Many_Posts:
            Hold := 'Too many posts in system';
          Error_Mutex_Owned:
            Hold := 'Mutex is owned';
          Error_Wrong_Type:
            Hold := 'Wrong type error';
          Error_Too_Many_Semaphores:
            Hold := 'Too many semaphores for this request';
          Error_Duplicate_Handle:
            Hold := 'Duplicate handle in the request';
         {$EndIf} {OS/2}
         {$IfDef WindowsAll}
         {$IfNDef SpeedPascal}
          Error_Already_Exists:
            Hold := 'The Object already exists';
         {$EndIf} {SP}
          Invalid_Handle:
            Hold := 'The Handle was invalid';
          Wait_Failed:
            Hold := 'The Semaphore wait failed';
          Wait_Abandoned:
            Hold := 'The semaphore owner died';
          Wait_Object_0:
            Hold := 'The semaphore is signaled';
          Wait_TimeOut:
            Hold := 'The semaphore request timed-out';
         {$EndIf} {Win}
          Invalid_Address:
            Hold := 'Invalid Address';
          else
            Hold := 'Unknown error';
        End; {case}
        Map_Semaphore_Error := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Map_Semaphore_Error finished, result is ' + Hold );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfNDef MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Error structure - Start.

    This method sets up the error
    structure to hold an error code for
    each thread.

***************************************)

    Constructor Error_Structure.Start( Start_Size: LongInt; Var My_Result: LongInt );
      Var
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Error_Structure.Start starting, size is ', Start_Size );
       {$EndIf}
       { Start the object semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
        If My_Result = 0
          then
            Begin
             { Set up the list }
              List := Nil;
              Current_Maximum := Start_Size;
              Current_Memory_Used := Current_Maximum * SizeOf( Error_List_Node );
             { Lock unit semaphore }
              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
              If My_Result = 0
                then
                  Begin
                    GetMem( List, Current_Memory_Used );
                   { Release unit semaphore }
                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                  End;
             { Initialize the list }
              If List <> Nil
                 then
                   Begin
                     For Indexer := 1 to Current_Maximum do
                       With List^[ Indexer ] do
                         Begin
                           Identifier := -1;
                           Error_Code := 0;
                         End;
                   End
                 else
                   My_Result := Out_Of_Memory;
            End;
        Current_Amount := 0;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Error_Structure.Start finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  Error structure - Finish.

    This method disposes of the error
    structure, freeing all the memory it
    used.

***************************************)

    Destructor Error_Structure.Finish;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure.Finish starting' );
       {$EndIf}
       { End the object semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
        If My_Result = 0
          then
            Begin
             { Lock the unit semaphore }
              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
              If My_Result = 0
                then
                  Begin
                   { now dispose of the error code list }
                    FreeMem( List, Current_Memory_Used );
                   { Release unit semaphore }
                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                  End;
              List := Nil;
              Current_Maximum := 0;
              Current_Amount := 0;
              Current_Memory_Used := 0;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Error_Structure.Finish finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Error structure - Search.

    This function searches the error
    structure in binary fashion which is
    the fastest way.  And returns the
    error code for the particular
    identifier which is holding the
    thread id.  If the thread id is not
    defined, it possibly hasn't yet been
    set, so it will return zero in that
    case.

***************************************)

    Function Error_Structure.Search( Look_Identifier: LongInt ): LongInt;
      Const
        Title = 'Error_Structure.Search';
      Var
        Top,
        Look,
        Count,
        Bottom,
        My_Result: LongInt;
        Searching: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' starting, looking for ', Look_Identifier );
       {$EndIf}
       { Set default return code }
        Search := 0;
       { Lock the structure }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Lock_Mutex_Semaphore error ', My_Result );
             {$EndIf}
              Exit;
            End;
       { First attempt to find the identifier in the list using a binary search }
        Top := 1;
        Bottom := Current_Amount;
        Count := Succ( Current_Amount ); { Count is defined to prevent an deadlock }
        Searching := True;
        While ( Top <= Bottom ) and Searching and ( Count > 0 ) do
          Begin
            Look := ( Bottom + Top ) div 2;
           { See if this part is the identifier }
            If List^[ Look ].Identifier = Look_Identifier
              then
                Begin
                 { If so, we've found it! return the value }
                  Search := List^[ Look ].Error_Code;
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Found it!  We are out of here.' );
                 {$EndIf}
                  Searching := False;
                End
              else
                If List^[ Look ].Identifier < Look_Identifier
                  then { We're looking too low }
                    Top := Succ( Look )
                  else { We're looking too high }
                    Bottom := Pred( Look );
            Dec( Count );
          End;
       { We check to see if the search got stuck in a deadlock }
        If ( Count <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Deadlock error' );
             {$EndIf}
              RunError( Out_Of_Range );
            End;
       {$IfDef Test}
        If Searching
          then { Use the sequencial search to verify the previous search }
            For Look := 1 to Current_Amount do
              If List^[ Look ].Identifier = Look_Identifier
                then
                  Begin
                    WriteLn( 'Error, binary search must have failed' );
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Binary search failure' );
                   {$EndIf}
                    RunError( 0 );
                  End;
       {$EndIf} {Test}
       { Release the structure }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' Unlock_Mutex_Semaphore error ', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, internal result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Error structure - Add.

    This function adds the given error
    code to the error structure or will
    return an error code if it fails.
    If the thread has a previous error
    code, it's overwritten, otherwise a
    new location if made for it.

***************************************)

    Function Error_Structure.Add( New_Identifier, New_Error_Code: LongInt ): LongInt;
      Const
        Title = 'Error_Structure.Add';
      Var
        Old_List: Error_List_Array_Pointer;
        Top,
        Look,
       {$IfDef Test}
        Look2,
       {$EndIf}
        Count,
        Bottom,
        My_Result,
        Old_Memory_Used: LongInt;
        Searching: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check first for an error condition }
        If List = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': List uninitialized' );
             {$EndIf}
              Add := Invalid_Address;
              Exit;
            End;
        { Next lock the structure }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Lock_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Add := My_Result;
              Exit;
            End;
       { First attempt to find the identifier in the list using a binary search }
        Top := 1;
        Bottom := Current_Amount;
        Count := Succ( Current_Amount ); { Count is defined to prevent an deadlock }
        Searching := True;
        While ( Top <= Bottom ) and Searching and ( Count > 0 ) do
          Begin
            Look := ( Bottom + Top ) div 2;
           { See if this part is the identifier }
            With List^[ Look ] do
              If Identifier = New_Identifier
                then
                  Begin
                   { If so, we've found it! Change to the new value }
                    Error_Code := New_Error_Code;
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Found it!  We are out of here' );
                   {$EndIf}
                    Searching := False;
                  End
                else
                  If Identifier < New_Identifier
                    then { We're looking too low }
                      Top := Succ( Look )
                    else { We're looking too high }
                      Bottom := Pred( Look );
            Dec( Count );
          End;
       { We check to see if the search got stuck in a deadlock }
        If ( Count <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Deadlock error, Count <= 0' );
             {$EndIf}
              RunError( Out_Of_Range );
            End;
       {$IfDef Test}
        If Searching
          then { Use the sequencial search to verify the previous search }
            For Look := 1 to Current_Amount do
              If List^[ Look ].Identifier = New_Identifier
                then
                  Begin
                    WriteLn( 'Error, binary search must have failed' );
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Binary search failed' );
                   {$EndIf}
                    RunError( 0 );
                  End;
       {$EndIf} {Test}
       { Check to see if we found it, if not, we add an entry to the list }
        If Searching
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Did not find it, attempting to add to the list' );
             {$EndIf}
             { Check to see if the list is full }
              If Current_Amount = Current_Maximum
                then
                  Begin { We need to expand the list }
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Okay, attempting to expand the list' );
                   {$EndIf}
                   { Save the hold list information }
                    Old_Memory_Used := Current_Memory_Used;
                    Old_List := List;
                   { Calculate the size of the new list }
                    Current_Maximum := Current_Maximum + Add_Amount;
                    Current_Memory_Used := Current_Maximum * SizeOf( Error_List_Node );
                   { Allocate memory for the new list }
                    My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
                    If My_Result = 0
                      then
                        Begin
                          GetMem( List, Current_Memory_Used );
                          My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                        End;
                    If ( List <> Nil ) and ( My_Result = 0 )
                      then
                        Begin
                         { Copy the old list into the new memory location }
                          Move( Old_List^, List^, Old_Memory_Used );
                         { And dispose of the old memory }
                          My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
                          If My_Result = 0
                            then
                              Begin
                                FreeMem( Old_List, Old_Memory_Used );
                                My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                              End;
                        End
                      else
                        My_Result := Out_Of_Memory;
                  End;
             { Now attempt to insert into the list }
              If ( My_Result = 0 ) and ( Current_Amount < Current_Maximum )
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Now attempting to insert in list' );
                   {$EndIf}
                    If Current_Amount = 0
                      then
                        Begin
                          Inc( Current_Amount );
                          With List^[ Current_Amount ] do
                            Begin
                              Identifier := New_Identifier;
                              Error_Code := New_Error_Code;
                            End;
                        End
                      else
                        Begin
                         { First look through the list for the necessary spot, and push back while doing so }
                          Look := ( Current_Amount );
                          While ( Look > 0 ) and  ( List^[ Look ].Identifier > New_Identifier ) do
                            Begin
                              List^[ Succ( Look ) ] := List^[ Look ];
                              Dec( Look );
                            End;
                         { Update the list with the new entry }
                          With List^[ Succ( Look ) ] do
                            Begin
                              Identifier := New_Identifier;
                              Error_Code := New_Error_Code;
                            End;
                          Inc( Current_Amount );
                        End;
                   {$IfDef Test}
                   { Test for error condition }
                    For Look := 1 to Pred( Current_Amount ) do
                      If List^[ Look ].Identifier >= List^[ Succ( Look ) ].Identifier
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Current thread list is ');
                            For Look2 := 1 to Current_Amount do
                              TWriteLnInt( Trace_File, Title + ': ', List^[ Look2 ].Identifier );
                            TWriteLn( Trace_File, ' ' );
                           {$EndIf}
                            RunError( 0 );
                          End;
                   {$EndIf} {Test}
                  End;
            End;
       { Finally unlock the structure }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the return code }
        Add := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Error structure - Test.

    This procedure tests out the error
    structure mechanism and prints out
    a display on the screen.  This is
    only included for debugging
    purposes, and the program will end
    before the procedure finishes.

***************************************)

    Procedure Error_Structure.Test;
      Const
        Title = 'Error_Structure.Test';
      Var
        Count,
        My_Result,
        Error_Code,
        Test_Amount,
        Thread_Number: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        WriteLn( 'Starting error structure test' );
       { First fill up the structure big time }
        Write( 'Please wait for the adding of error codes' );
        Test_Amount := Start_Amount * 1000;
        For Count := 1 to Test_Amount do
          Begin
            Thread_Number := Random( Test_Amount );
            Error_Code := Thread_Number;
            My_Result := Add( Thread_Number, Error_Code );
            If My_Result <> 0
              then
                Begin
                  WriteLn( Title + ': Add error ', My_Result );
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ': Add error ', My_Result );
                 {$EndIf}
                  RunError( My_Result );
                End;
            Write( '.' );
          End;
        WriteLn;
       { Next search the structure for random thread values }
        WriteLn( 'Starting the main search test' );
        For Count := 1 to Test_Amount do
          Begin
            Thread_Number := Random( 2000 );
            Error_Code := Search( Thread_Number );
            WriteLn( 'Search on ', Thread_Number, ' resulted in ', Error_Code );
            If ( Error_Code <> Thread_Number ) and ( Error_Code <> 0 )
              then
                Begin
                  WriteLn( 'Error, value not right!' );
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ': Invalid value error ' );
                 {$EndIf}
                  RunError( 0 );
                End;
          End;
        WriteLn( 'Test finished successfully' );
        WriteLn( 'Please press [Enter] to exit' );
        ReadLn;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
        RunError( 0 );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Error structure Create.

    As previously defined.

***************************************)

    Function Error_Structure_Create( Var Structure: Pointer ): LongInt;
      Var
        My_Error_Structure: Error_Structure_Pointer absolute Structure;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Create starting' );
       {$EndIf}
       { Make the structure on the heap }
        My_Error_Structure := Nil;
        My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
        If My_Result = 0
          then
            Begin
              New( My_Error_Structure );
              My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
            End;
        If My_Result = 0
          then
            If My_Error_Structure = Nil
              then
                My_Result := Out_Of_Memory
              else
                My_Error_Structure^.Start( Start_Amount, My_Result );
       { Set the return code }
        Error_Structure_Create := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Error_Structure_Create finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Error structure Destroy.

    As previously defined.

***************************************)

    Procedure Error_Structure_Destroy( Var Structure: Pointer );
      Var
        My_Error_Structure: Error_Structure_Pointer absolute Structure;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Destroy starting' );
       {$EndIf}
        If My_Error_Structure <> Nil
          then
            Begin
             { Empty the error structure }
              My_Error_Structure^.Finish;
             { Dispose to the structure }
              My_Result := Lock_Mutex_Semaphore( Memory_Semaphore );
              If My_Result = 0
                then
                  Begin
                    Dispose( My_Error_Structure );
                    My_Result := Unlock_Mutex_Semaphore( Memory_Semaphore );
                  End;
             { Reset the pointer }
              My_Error_Structure := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Destroy finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Error structure Add.

    As previously defined.

***************************************)

    Function Error_Structure_Add( Structure: Pointer; Handle, Code: LongInt ): LongInt;
      Var
        My_Error_Structure: Error_Structure_Pointer absolute Structure;
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Add finished' );
       {$EndIf}
        If My_Error_Structure = Nil
          then
            My_Error_Code := Invalid_Pointer
          else
            My_Error_Code := My_Error_Structure^.Add( Handle, Code );
       { Set the return code }
        Error_Structure_Add := My_Error_Code;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, 'Error_Structure_Add finished, result is ', My_Error_Code );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Error structure Find.

    As previously defined.

***************************************)

    Function Error_Structure_Find( Structure: Pointer; Handle: LongInt ): LongInt;
      Var
        My_Error_Structure: Error_Structure_Pointer absolute Structure;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Find starting' );
       {$EndIf}
        If My_Error_Structure = Nil
          then
            Error_Structure_Find := 0
          else
            Error_Structure_Find := My_Error_Structure^.Search( Handle );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Error_Structure_Find finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {MSDOS}
{----------------------------------------------------------------------------}

{----------------------------------------------------------------------------}
{$IfDef ClassSupport}
{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Semaphore class type - Create.

    This method starts the class's semaphore.  It
    returns true if successful, otherwise an error
    code is produced and accessable through the
    Get_Error_Code method, or the
    Semaphore_Error_Code function.

*************************************************)

    Constructor Semaphore_Class_Type.Create;
      Const
        Title = 'Semaphore_Class_Type.Create';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
(*
       { Create the base object }
        TObject.Create;
*)
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Constructor:  Semaphore class type - Initialize.

    This method starts the class's semaphore and
    returns the status.  Zero indicates no error
    while anything else is an error code.

*************************************************)

    Constructor Semaphore_Class_Type.Initialize( Var My_Result: Integer_Type );
      Const
        Title = 'Semaphore_Class_Type.Initialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
(*
       { Create the base object }
        TObject.Create;
*)
       { Start the semaphore }
        My_Result := Start_Mutex_Semaphore( Semaphore, False );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Semaphore class type - Destroy.

    This method finishes use of the class
    semaphore.  It returns the error code in the
    Get_Error_Code method, or in the
    Semaphore_Error_Code function.

*************************************************)

    Destructor Semaphore_Class_Type.Destroy;
      Const
        Title = 'Semaphore_Class_Type.Destroy';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
(*
       { Destroy the base object }
        TObject.Destroy;
*)
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Semaphore class type - Uninitialize.

    This method finishes use of the class
    semaphore.  It returns the error code in the
    Get_Error_Code method, or in the
    Semaphore_Error_Code function.

*************************************************)

    Destructor Semaphore_Class_Type.Uninitialize( Var My_Result: Integer_Type );
      Const
        Title = 'Semaphore_Class_Type.Uninitialize';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { End the semaphore }
        My_Result := End_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
(*
       { Destroy the base object }
        TObject.Destroy;
*)
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore class type - Reserve.

    This function requests the use of the class
    through it's semaphore and returns the status.
    In almost all occasions it will return zero.

*************************************************)

    Function Semaphore_Class_Type.Reserve: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Reserve';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Reserve := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore class type - Reserve fast.

    This function requests the use of the class
    through it's semaphore and returns the status.
    In almost all occasions, it will return zero,
    otherwise it's an error code.

*************************************************)

    Function Semaphore_Class_Type.Reserve_Fast: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Reserve_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Lock_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Reserve_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore Class type - Release.

    This function releases the use of the class
    through it's semaphore and returns the
    status.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Semaphore_Class_Type.Release: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Release';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Releast the structure }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Release := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore Class type - Release fast.

    This function releases the use of the class
    through it's semaphore and returns the
    status.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Semaphore_Class_Type.Release_Fast: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Release_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Releast the structure }
        My_Result := Unlock_Mutex_Semaphore( Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Release_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Semaphore Class type - Internal set semaphore.

    This function does an unconditional set of the Class's
    semaphore and returns the status.  The error code is
    accessable through the Get_Error_Code method or the
    Semaphore_Error_Code function.

***********************************************************)

    Function Semaphore_Class_Type.Internal_Set_Semaphore: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Internal_Set_Semaphore';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the semaphore }
        My_Result := Set_Mutex_Semaphore( Semaphore );
       { Set the error }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Internal_Set_Semaphore := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore Class type - Get error code.

    This function returns the last error code
    revealing the reason why the last function
    would fail.

*************************************************)

    Function Semaphore_Class_Type.Get_Error_Code: Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Get_Error_Code';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the error }
       {$IfDef UseThreadVariable}
        My_Result := Internal_Error_Code;
       {$Else}
        My_Result := Error_List.Search( Get_Thread_Identifier );
       {$EndIf} {TV}
       { Set the return code }
        Get_Error_Code := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore Class type - Reserve with.

    This function requests the use of the class
    through it's semaphore and also requests the
    use of the co-class and returns the status
    which is in almost all occasions will be zero.
    If not, the error code is accessable through
    the Get_Error_Code method, or the
    Semaphore_Error_Code function.

*************************************************)

    Function Semaphore_Class_Type.Reserve_With( Var Another: Semaphore_Class_Type ): Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Reserve_With';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Request_Mutex_Semaphores( Semaphore, Another.Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Reserve_With := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Semaphore class type - Reserve with fast.

    This function requests the use of the class
    through it's semaphore and also requests the
    use of the co-class.  The function returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Semaphore_Class_Type.Reserve_With_Fast( Var Another: Semaphore_Class_Type ): Integer_Type;
      Const
        Title = 'Semaphore_Class_Type.Reserve_With_Fast';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structures }
        My_Result := Request_Mutex_Semaphores( Semaphore, Another.Semaphore );
       { Set the error code }
        Set_Semaphore_Error( My_Result );
       { Set the return code }
        Reserve_With_Fast := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {ClassSupport}
{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure attemtps to get rid
    of any resources still in use by the
    program because some operating
    systems will not do so automatically
    when they end.

***************************************)

   {$F+} { Generate far call model }  { DON'T CHANGE! }
    Procedure Uninitialize;

     {$IfDef System5}
      Procedure Return_Semaphores( Var Semaphore_List: Semaphore_Type );
        Const
          Title = 'Uninitialize.Return_Semaphores';
        Var
          My_Result,
          Semaphore_Id: LongInt;
          Skip_List,
          Semaphore_Node: Semaphore_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          While Semaphore_List <> Nil do
            Begin
             { Get the semaphore Id }
              Semaphore_Id := Semaphore_List^.Semaphore_Id;
             { Remove the semaphores of Semaphore_Id from the free list }
              Skip_List := Nil;
              Repeat
                Semaphore_Node := Semaphore_List;
                Semaphore_List := Semaphore_Node^.Next_Link;
                If Semaphore_Node^.Semaphore_Id = Semaphore_Id
                  then
                    Begin
                      Dispose( Semaphore_Node );
                    End
                  else
                    Begin
                      Semaphore_Node^.Next_Link := Skip_List;
                      Skip_List := Semaphore_Node;
                    End
              Until Semaphore_List = Nil;
              Semaphore_List := Skip_List;
             { Dispose of the system semaphore set }
              If SemCtl( Semaphore_Id, 0, IPC_RmID, Nil ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': SemCtl( Remove ) error ', My_Result );
                   {$EndIf}
                  End;
            End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;
     {$EndIf} {Sys5}

      Const
        Title = 'Uninitialize';
      Var
       {$IfDef BeOS}
        Count: LongInt;
       {$EndIf}
       {$IfDef Posix}
        Count: LongInt;
       {$EndIf}
       {$IfDef System5}
        Count: LongInt;
       {$EndIf}
        My_Result: Integer_Type;
      Begin
       {$IfDef PTrace}
        WriteOut( 'Semaphore.' + Title + ' starting' );
       {$EndIf}
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;  { DON'T CHANGE! }
       {$IfNDef SpeedPascal}
        If ErrorAddr <> Nil
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Semaphore.' + Title + ' dropping through', ExitCode );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {SP}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}

       {$IfNDef MSDOS}
       {$IfNDef UseThreadVariable}
        Error_List.Finish;
       {$EndIf} {TV}
       {$EndIf} {MSDOS}

       { End the memory semaphore }
        My_Result := End_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;

       { Initialize variables }
        My_Result := 0;

       {$IfDef BeOS}
        Count := Maximum_Wait;
        Repeat
          My_Result := Acquire_Sem( Lock );
          Dec( Count );
        Until ( My_Result <> LongInt( B_Interrupted ) ) or ( Count <= 0 );
        If My_Result = B_No_Error
          then
            My_Result := Delete_Sem( Lock );
       {$EndIf} {BeOS}

       {$IfDef OS2}
        My_Result := DOSCloseMutexSem( Lock );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': DOSCloseMutexSem error', My_Result );
              Close( Trace_File );
             {$EndIf}
            End;
       {$EndIf} {OS/2}

       {$IfDef Posix}
        Count := Maximum_Wait;
        Repeat
          If Sem_Wait( Lock ) = 0
            then
              Begin
                If Sem_Destroy( Lock ) = -1
                  then
                    Begin
                      My_Result := Get_ErrNo;
                     {$IfDef Trace}
                      Append( Trace_File );
                      WriteLn( Trace_File, Title + ': Sem_Destroy error ', My_Result );
                      Close( Trace_File );
                     {$EndIf}
                    End
                  else
                    My_Result := 0;
              End
            else
              My_Result := Get_ErrNo; { Can't do anything to show this error }
          Dec( Count );
        Until ( My_Result <> EIntr ) or ( Count <= 0 );
       {$EndIf} {Posix}

       {$IfDef System5}
        If Lock <> Non_Lock
          then
            Begin
             { Lock the mutex semaphore }
              My_Result := SemLock5( Mutex_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Debug}
                    WriteLn( Title + ': SemLock5( Mutex_Lock ) error ', My_Result );
                   {$EndIf}
                    Exit; { can't do anthing else }
                  End;
             { Dispose of the unused mutex semaphores }
              Return_Semaphores( Unused_Mutex_Semaphores );
             { Lock the event semaphore }
              My_Result := SemLock5( Signal_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Debug}
                    WriteLn( Title + ': SemLock5( Signal_Lock ) error ', My_Result );
                   {$EndIf}
                    Exit; { can't do anthing else }
                  End;
             { Dispose of the unused event semaphores }
              Return_Semaphores( Unused_Event_Semaphores );
             { Lock the critical section semaphore }
              My_Result := SemLock5( Critical_Lock );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Debug}
                    WriteLn( Title + ': SemLock5( Critical_Lock ) error ', My_Result );
                   {$EndIf}
                    Exit; { can't do anything else }
                  End;
             { Finally dispose of the internal unit semaphores }
              If SemCtl( Lock, 0, IPC_RmID, Nil ) = -1
                then
                  Begin
                    My_Result := Get_ErrNo;
                   {$IfDef Debug}
                    WriteLn( Title + ': SemCtl( Lock, Remove ) error ', My_Result );
                   {$EndIf}
                  End;
              Lock := Non_Lock;
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        EnterCriticalSection( Lock );
        DeleteCriticalSection( Lock );
       {$EndIf}

       {$IfDef Trace}
        Append( Trace_File );
        WriteLn( Trace_File, Title + ' finished' );
        Close( Trace_File );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Semaphore.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the
    semaphore structures that might be
    needed for the program.

***************************************)

    Procedure Initialize;
      Const
        Title = 'Initialize';
      Var
        My_Result,
        Start_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        Append( Trace_File );
        WriteLn( Trace_File, Title + ' starting' );
        Close( Trace_File );
       {$EndIf}

       {$IfDef BeOS}
        Lock := Create_Sem( 1, Nil );
        If Lock < B_Okay
          then
            RunError( Lock );
       {$EndIf}

       {$IfDef MSDOS}
        Semaphore_Wait := False;
       {$EndIf}

       {$IfDef Posix}
        If Sem_Init( Lock, 0, SemInitValue ) = -1
          then
            Begin
              My_Result := Get_ErrNo;
              RunError( My_Result );
            End;
       {$EndIf}

       {$IfDef OS2}
       {$IfDef FreePascal}
        My_Result := DOSCreateMutexSem( Nil, LongInt( Lock ), DC_Sem_Shared, 0 );
       {$Else}
        My_Result := DOSCreateMutexSem( Nil, Lock, DC_Sem_Shared, False );
       {$EndIf} {FP}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': DOSCreateMutexSem error', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {OS2}

       {$IfDef System5}
        Lock := Non_Lock;
       { Set up the semaphore lists }
        Unused_Mutex_Semaphores := Nil;
        Unused_Event_Semaphores := Nil;
       { Allocate a semaphore set from the semaphore unit's internal use }
        Lock := SemGet( IPC_Private, Sem_Set_Size, Perms );
        If Lock = -1
          then
            Begin
              Lock := Non_Lock;
              My_Result := Get_ErrNo;
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': SemGet error ', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the critical section semaphore }
        If SemCtl( Lock, Critical_Lock, SetVal, Pointer( 1 ) ) = -1 {1=clear} {0=set}
          then
            Begin
              My_Result := Get_ErrNo;
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': SemCtl( Critical_Lock ) error ', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the internal mutex list semaphore }
        If SemCtl( Lock, Mutex_Lock, SetVal, Pointer( 1 ) ) = -1
          then
            Begin
              My_Result := Get_ErrNo;
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': SemCtl( Mutex_Lock ) error ', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;
       { Set up the internal event list semaphore }
        If SemCtl( Lock, Signal_Lock, SetVal, Pointer( 1 ) ) = -1
          then
            Begin
              My_Result := Get_ErrNo;
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': SemCtl( Signal_Lock ) error ', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Sys5}

       {$IfDef WindowsAll}
        InitializeCriticalSection( Lock );
       {$EndIf}

       { Set up the memory semaphore }
        My_Result := Start_Mutex_Semaphore( Memory_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': Start_Mutex_Semaphore error', My_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( My_Result );
            End;

       {$IfDef MSDOS}
        Internal_Error_Code := 0;
       {$Else}
       {$IfDef UseThreadVariable}
        Internal_Error_Code := 0;
       {$Else}
       { Set up the error code list }
        Start_Result := 0;
        Error_List.Start( Start_Amount, Start_Result );
        If Start_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'Semaphor.' + Title + ': Error_List.Start error', Start_Result );
             {$EndIf}
             {$IfDef Trace}
              Append( Trace_File );
              WriteLn( Trace_File, Title + ': Error_List.Start error ', Start_Result );
              Close( Trace_File );
             {$EndIf}
              RunError( Start_Result );
            End;
       {$EndIf} {TV}
       {$EndIf} {MSDOS}

       { Put new exit procedure in exit chain }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        Append( Trace_File );
        WriteLn( Trace_File, Title + ' finished' );
        Close( Trace_File );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up trace file if necessary.
    Initialize the unit.
    Run test if necessary.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Semaphor starting' );
   {$EndIf}
   {$IfDef Trace}
    Assign( Trace_File, 'Semaphor.Txt' );
    Rewrite( Trace_File );
    WriteLn( Trace_File, 'Unit starting' );
    Close( Trace_File );
   {$EndIf}
    Initialize;
   {$IfDef Test}
    Error_List.Test;
   {$EndIf}
   {$IfDef Trace}
    Append( Trace_File );
    WriteLn( Trace_File, 'Unit started' );
    Close( Trace_File );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Semaphor started' );
   {$EndIf}
  End.


