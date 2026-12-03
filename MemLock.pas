(*****************************************************************************

  Memory Lock
    Unit version 1.40

  This unit holds a set of routines that will be used to control access to
  the memory allocation/deallocation routines.

  Purpose:
    After a exhausting debugging session I discovered that some of the
    compiler publishers have made an oversight in implementing the
    memory allocation routines in that they are not designed for a mulit-
    threaded environment.  This unit exists to helps correct that oversight,
    but is not a complete solution.

  Features:
    Allows the use of semaphores for locking and unlocking.  In the case of
    using the NEW and DISPOSE routines, put the MEMORY_LOCK procedure before
    and MEMORY_UNLOCK after like this...

      Memory_Lock;
      New( ... );
      Memory_Unlock;

    and

      Memory_Lock;
      Dispose( ... );
      Memory_Unlock;

    However, avoid using "New" with constructors and "Dispose" with
    destructors if there's a remote chance that the constructor
    or destructor uses the memory allocation routines at all, as this will
    crash programs built with certain compilers.

    In the case of GetMem and FreeMem, use GetMem_Lock and FreeMem_Lock
      instead.

  Limitations:
    I can't replace the original routines as there isn't a mechanism that
      works for all the compiler versions.

  Warnings:

  Versions:
    1.00 - Original version 7-2017.
    1.10 - Updated code for larger memory allocation in 64bit mode.
    1.20 - Updated code for BeOS / Haiku.
    1.21 - Added error code definition.
    1.22 - Updated code for tracing.
    1.30 - Moved memory semaphore to the semaphore unit.
    1.40 - Updated code to bypass OS/2 SMP memory committment error.
    1.41 - Updated code to deal with Virtual Pascal exception issues.

  Authors:
    Paul Renaud - 2023, 2017-2020.

  Compilers:
    Virtual Pascal versions 2.1 { Unnecessary }
    Turbo Pascal 6+             { Unnecessary }
    Speed Pascal versions 1.5+  { Unnecessary }
    Free Pascal versions 2.6.4+ { Absolutely necessary }
    Sibyl versions 2+           { Unnecessary }
    Delphi versions 4+          { Absolutely necessary }

  Systems
    BeOS, Haiku Intel(32/64)
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MSDOS, PCDOS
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

Unit MemLock;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up unit for Overlays }
   {$EndIf}

    Type
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$Else}
     {$IfDef FreePascal}
      LongWord = Cardinal;
     {$EndIf} {FP}
     {$EndIf} {VP}

     {$IfDef CPU64}
      Maximum_Size = Int64 {QWord};
     {$Else}
     {$IfDef CPU32}
      Maximum_Size = LongWord;
     {$Else}
     {$IfDef CPU16}
      Maximum_Size = Word;
     {$Else}
      Maximum_Size = LongInt;
     {$EndIf} {CPU16}
     {$EndIf} {CPU32}
     {$EndIf} {CPU64}

(***************************************

  Procedure:  Memory Lock.

    This procedure locks the unit
    semaphore if it's not locked, other-
    wise it stops the current thread
    until the semaphore is available,
    then it resumes.

***************************************)

    Procedure Memory_Lock;

(***************************************

  Procedure:  Memory Unlock.

    This procedure unlocks the unit
    semaphore.  It must be called by the
    same thread that used Memory_Lock,
    otherwise problems will occur.  It's
    best to unlock the semaphore as
    quickly as possible.

***************************************)

    Procedure Memory_Unlock;

(***************************************

  Procedure:  GetMem Lock.

    This procedure locks the unit
    semaphore, gets the requested amount
    of memory and unlocks the semaphore
    as quickly as possible.

***************************************)

    Procedure GetMem_Lock( Var P; Size: Maximum_Size );

(***************************************

  Procedure:  FreeMem Lock.

    This procedure locks the unit
    semaphore, returns the memory to the
    memory heap and unlocks the unit
    semaphore as quickly as possible.

***************************************)

    Procedure FreeMem_Lock( Var P; Size: Maximum_Size );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code }
    {$Undef Trace}
    {$Define noTrace}

   { This switch generates additional debugging code }
    {$Define noErrorDialog}

   { Determine which compilers need the routines }
    {$Define Necessary}
    {$IfDef MSDOS}  { DOS being a single threaded operaing system doens't need this }
     {$UnDef Necessary}
    {$EndIf}
    {$IfDef VirtualPascal}
     {$UnDef Necessary}
    {$EndIf}
    {$IfDef SpeedPascal}
     {$UnDef Necessary}
    {$EndIf}

    {$IfDef BeOS}
     {$UnDef ErrorDialog} {Not yet supported.}
    {$EndIf}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Semaphor;

   {$IfDef Trace}
    Var
     { This holds the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Memory Lock.

    As previously defined.

***************************************)

    Procedure Memory_Lock;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Memory_Lock starting' );
       {$EndIf}
       {$IfDef Necessary}
       { Lock the unit semaphore }
        My_Result := Request_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'MemLock.Memory_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Memory_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MemLock.Memory_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Necessary}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Memory_Lock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Memory Unlock.

    As previously defined.

***************************************)

    Procedure Memory_Unlock;
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Memory_Unlock starting' );
       {$EndIf}
       {$IfDef Necessary}
       { Unlock the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'MemLock.Memory_Unlock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Memory_Unlock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MemLock.Memory_Unlock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Necessary}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Memory_Unlock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get memory lock.

    As previously defined.

***************************************)

    Procedure GetMem_Lock( Var P; Size: Maximum_Size );
      Var
        My_Point: Pointer absolute P;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetMem_Lock starting' );
       {$EndIf}
       {$IfDef Necessary}
       { Lock the unit semaphore }
        My_Result := Request_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetMem_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MemLock.GetMem_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              My_Point := Nil;
              Exit;
            End;
       {$EndIf} {Necessary}
       { Attempt to allocate memory block }
        My_Point := Nil;
       {$IfDef VirtualPascal}
        Try
          GetMem( My_Point, Size );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, 'GetMem_Lock: Warning!  Exception occured!' );
          TWriteLnInt( Trace_File, 'GetMem_Lock: Size attempted is...', Size );
         {$EndIf}
          My_Point := Nil;
        End;
       {$Else}
        GetMem( My_Point, Size );
       {$EndIf} {VP}
       {$IfDef OS2}
       { This code pre-commits the memory for SMP versions of OS/2 }
        If My_Point <> Nil
          then
            FillChar( My_Point^, Size, #0 );
       {$EndIf} {OS/2}
       {$IfDef Necessary}
       { Unlock the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'GetMem_Lock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MemLock.GetMem_Lock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Necessary}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'GetMem_Lock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Free memory lock.

    As previously defined.

***************************************)

    Procedure FreeMem_Lock( Var P; Size: Maximum_Size );
      Var
        My_Point: Pointer absolute P;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FreeMem_Lock starting' );
       {$EndIf}
       {$IfDef Necessary}
       { Lock the unit semaphore }
        My_Result := Request_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'MemLock.FreeMem_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FreeMem_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'MemLock.FreeMem_Lock: Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Necessary}
       { Release the memory }
        FreeMem( My_Point, Size );
        My_Point := Nil;
       {$IfDef Necessary}
       { Unlock the unit semaphore }
        My_Result := Release_Mutex_Semaphore( Memory_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'FreeMem_Lock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'MemLock.FreeMem_Lock: Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Necessary}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'FreeMem_Lock finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'MemLock.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'MemLock initialized' );
   {$EndIf}
  End.


