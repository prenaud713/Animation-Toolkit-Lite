(*****************************************************************************

  LinuxAPI
    Unit version 0.54 - beta

  This unit provides an application programming interface to the Linux
    operating system since Free Pascal's interface were incomplete for version
    1.0.4.

  Purpose:
    To provide an interface to the Linux operating system.

  How it works:
    Defines an interface for the linux system calls.

  Features:
    A porting of several of the kernel files from Linux.

  Limitations:
    Not completely tested/finished.

  Warnings:
    Not completely tested/finished.
    only the routines followed by 'okay' have been tested.

  Versions:
    0.10 - original version for Free Pascal version 1.0.4 - translated from
           the Linux headers.
    0.20 - Updated code to support new Free Pascal & Virtual Pascal compilers.
    0.30 - Uddated code to support newer Linux versions.
    0.40 - Updated code for newer Free Pascal compilers.
    0.50 - Updated code for Linux 64.
    0.51 - Updated code for tracing.
    0.52 - Updated code for updated Linux library.
    0.53 - Minor changes for ARM 32-bit version of Linux.
    0.54 - Minor change for Arm 64-bit Linux.

  Copyrights:
    none

  Translator:
    Paul Renaud

  Compilers:
    Free Pascal versions 2+
    Virtual Pascal versions 2+

  Systems
    Linux ARM(32/64), Intel(32/64)

*****************************************************************************)

Unit LinuxAPI;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef Linux}
    {$S-}  { Turn off stack checking }
   {$Else}
    This unit does not support this platform.
   {$EndIf}

   {$UnDef Obsolete} { Code that was flagged by the linker }

   {$IfDef FreePascal}
    {$PackRecords C}
    {$UnDef Endian_Little}
    {$UnDef Endian_Big}
   {$Else}
    {$IfNDef VirtualPascal}
     This unit is unfinished for this compiler.
    {$EndIf} {VP}
   {$EndIf} {FP}

{----------------}
{ my definitions }
{----------------}

    Type
     {$IfDef VirtualPascal}
      LongWord = LongInt;
      Int64 = Comp;
     {$EndIf}
      SignedChar = ShortInt;
      UnsignedChar = Byte;
     {$IfDef FreePascal}
      SignedShortInteger = System.Integer;
      ShortInteger = System.Integer;
     {$Else}
      SignedShortInteger = Integer;
      ShortInteger = Integer;
     {$EndIf} {FP}
      UnsignedShortInteger = Word;
      SignedInteger = LongInt;
      UnsignedInteger = LongWord;
     {$IfDef CPU32}
      SignedLongInteger = LongInt;
      UnsignedLongInteger = LongWord;
     {$Else}
     {$IfDef CPU64}
      SignedLongInteger = Int64;
      UnsignedLongInteger = UInt64;  {QWord}
     {$Else}
     {$EndIf} {CPU64}
     {$EndIf} {CPU32}

   {$Define _GNU_Source}

{------------}
{ features.h }
{------------}

  { These are defined by the user (or the compiler) to specify the desired environment

   __STRICT_ANSI__      ISO Standard C.
   _ISOC99_SOURCE       Extensions to ISO C89 from ISO C99.
   _POSIX_SOURCE        IEEE Std 1003.1.
   _POSIX_C_SOURCE      If ==1, like _POSIX_SOURCE; if >=2 add IEEE Std 1003.2;
                        if >=199309L, add IEEE Std 1003.1b-1993;
                        if >=199506L, add IEEE Std 1003.1c-1995
   _XOPEN_SOURCE        Includes POSIX and XPG things.  Set to 500 if
                        Single Unix conformance is wanted, to 600 for the
                        upcoming sixth revision.
   _XOPEN_SOURCE_EXTENDED XPG things and X/Open Unix extensions.
   _LARGEFILE_SOURCE    Some more functions for correct standard I/O.
   _LARGEFILE64_SOURCE  Additional functionality from LFS for large files.
   _FILE_OFFSET_BITS=N  Select default filesystem interface.
   _BSD_SOURCE          ISO C, POSIX, and 4.3BSD things.
   _SVID_SOURCE         ISO C, POSIX, and SVID things.
   _GNU_SOURCE          All of the above, plus GNU extensions.
   _REENTRANT           Select additionally reentrant object.
   _THREAD_SAFE         Same as _REENTRANT, often used by other systems.

   The `-ansi' switch to the GNU C compiler defines __STRICT_ANSI__.
   If none of these are defined, the default is to have _SVID_SOURCE,
   _BSD_SOURCE, and _POSIX_SOURCE set to one and _POSIX_C_SOURCE set to
   199506L.  If more than one of these are defined, they accumulate.
   For example __STRICT_ANSI__, _POSIX_SOURCE and _POSIX_C_SOURCE
   together give you ISO C, 1003.1, and 1003.2, but nothing else.

   These are defined by this file and are used by the
   header files to decide what to declare or define:

   __USE_ISOC99         Define ISO C99 things.
   __USE_POSIX          Define IEEE Std 1003.1 things.
   __USE_POSIX2         Define IEEE Std 1003.2 things.
   __USE_POSIX199309    Define IEEE Std 1003.1, and .1b things.
   __USE_POSIX199506    Define IEEE Std 1003.1, .1b, .1c and .1i things.
   __USE_XOPEN          Define XPG things.
   __USE_XOPEN_EXTENDED Define X/Open Unix things.
   __USE_UNIX98         Define Single Unix V2 things.
   __USE_XOPEN2K        Define XPG6 things.
   __USE_LARGEFILE      Define correct standard I/O things.
   __USE_LARGEFILE64    Define LFS things with separate names.
   __USE_FILE_OFFSET64  Define 64bit interface as default.
   __USE_BSD            Define 4.3BSD things.
   __USE_SVID           Define SVID things.
   __USE_MISC           Define things common to BSD and System V Unix.
   __USE_GNU            Define GNU extensions.
   __USE_REENTRANT      Define reentrant/thread-safe *_r functions.
   __FAVOR_BSD          Favor 4.3BSD things in cases of conflict.

   The macros `__GNU_LIBRARY__', `__GLIBC__', and `__GLIBC_MINOR__' are
   defined by this file unconditionally.  `__GNU_LIBRARY__' is provided
   only for compatibility.  All new code should use the other symbols
   to test for features.

   All macros listed above as possibly being defined by this file are
   explicitly undefined if they are not explicitly defined.
   Feature-test macros that are not defined by the user or compiler
   but are implied by the other feature-test macros defined (or by the
   lack of any definitions) are defined by the file.}


  { Undefine everything, so we get a clean slate.}
   {$UnDef __Use_ISOC99}
   {$UnDef __Use_POSIX}
   {$UnDef __Use_POSIX2}
   {$UnDef __Use_POSIX199309}
   {$UnDef __Use_POSIX199506}
   {$UnDef __Use_XOpen}
   {$UnDef __Use_XOpen_Extended}
   {$UnDef __Use_Unix98}
   {$UnDef __Use_XOpen2K}
   {$UnDef __Use_LargeFile}
   {$UnDef __Use_LargeFile64}
   {$UnDef __Use_File_Offset64}
   {$UnDef __Use_BSD}
   {$UnDef __Use_SVid}
   {$UnDef __Use_Misc}
   {$UnDef __Use_GNU}
   {$UnDef __Use_ReEntrant}
   {$UnDef __Favor_BSD}
   {$UnDef __Kernel_Strict_Names}

  { Suppress kernel-name space pollution unless user expressedly asks for it.}
   {$IfNDef _Loose_Kernel_Names}
   {$Define __Kernel_Strict_Names}
   {$EndIf}

  { Always use ISO C things.}
    Const
      __Use_Ansi = 1; {$Define __Use_Ansi 1}

  { If _BSD_SOURCE was defined by the user, favor BSD over POSIX.}
   {$IfDef _BSD_Source}
   {$IfNDef _Posix_Source}
   {$IfNDef _Posix_C_Source}
   {$IfNDef _XOpen_Source}
   {$IfNDef _XOpen_Source_Extended}
   {$IfNDef _GNU_Source}
   {$IfNDef _SVid_Source}
    Const
      __Favor_BSD = 1; {$Define __Favor_BSD 1}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}

  { If _GNU_SOURCE was defined by the user, turn on all the other features.}
   {$IfDef _GNU_Source}
   {$UnDef _ISOC99_Source}
    Const
      _ISOC99_Source = 1; {$Define _ISOC99_Source 1}
   {$UnDef _POSIX_Source}
      _POSIX_Source = 1; {$Define _Posix_Source 1}
   {$UnDef _POSIX_C_Source}
      _POSIX_C_SOURCE = 199506; {$Define _Posix_C_Source 199506}
   {$UnDef _XOpen_Source}
      _XOpen_Source = 600; {$Define _XOpen_Source 600}
   {$UnDef _XOpen_Source_Extended}
      _XOpen_Source_Extended = 1; {$Define _XOpen_Source_Extended 1}
   {$UnDef _LargeFile64_Source}
     _LargeFile64_Source = 1; {$Define _LargeFile64_Source 1}
   {$UnDef _BSD_Source}
     _BSD_Source = 1; {$Define _BSD_Source 1}
   {$UnDef _SVid_Source}
     _SVid_Source = 1; {$Define _SVid_Source 1}
   {$EndIf}

  { If nothing (other than _GNU_SOURCE) is defined, define _BSD_SOURCE and _SVID_SOURCE.}
   {$IfNDef __Strict_Ansi}
   {$IfNDef _ISOC99_Source}
   {$IfNDef _POSIX_Source}
   {$IfNDef _POSIX_C_Source}
   {$IfNDef _XOpen_Source}
   {$IfNDef _XOpen_Source_Extended}
   {$IfNDef _BSD_Source}
   {$IfNDef _SVid_Source}
    Const
      _BSD_Source = 1; {$Define _BSD_Source 1}
      _SVID_Source = 1; {$Define _SVid_Source 1}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}

  { This is to enable the ISO C99 extension.  Also recognize the old macro which was used prior to the standard
    acceptance.  This macro will eventually go away and the features enabled by default once the ISO C99 standard
    is widely adopted.}
   {$UnDef Temp}
   {$IfDef _ISOC99_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef _ISOC9X_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef __StdC_Version__}
   {$IfDef __StdC_Version__ >= 199901}
   {$Define Temp}
   {$EndIf}
   {$EndIf}
   {$IfDef Temp}
    Const
      __Use_ISOC99 = 1; {$Define __Use_ISOC99 1}
   {$EndIf}

  { If none of the ANSI/POSIX macros are defined, use POSIX.1 and POSIX.2  (and IEEE Std 1003.1b-1993 unless _XOPEN_SOURCE is defined).}
   {$IfNDef __Strict_Ansi__}
   {$IfNDef _Posix_Source}
   {$IfNDef _Posix_C_Source}
    Const
      _Posix_Source = 1; {$Define _Posix_Source 1}
     {$IfDef _XOpen_Source}
     {$IfDef _XOpen_Source < 500}
     {$Define _Posix_C_Source 2}
     {$Else}
      _Posix_C_Source = 199506; {$Define _Posix_C_Source 199506}
     {$EndIf}
     {$Else}
      _Posix_C_Source = 199506; {$Define _Posic_C_Source 199506}
     {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}

   {$IfDef _XOpen_Source}
   {$IfDef _XOpen_Source < 500}
   {$Define _Posic_C_Source 2}
   {$Else}
    Const
      _POSIX_C_Source = 199506; {$Define _Posic_C_Source 199506}
   {$EndIf}
   {$EndIf}

   {$UnDef Temp}
   {$IfDef _Posic_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef _Posix_C_Source >= 1}
   {$Define Temp}
   {$EndIf}
   {$IfDef _XOpen_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef Temp}
    Const
      __Use_Posix = 1; {$Define __Use_Posix 1}
   {$EndIf}

   {$UnDef Temp}
   {$IfDef _Posix_C_Source}
   {$IfDef _Posic_C_Source >= 2}
   {$Define Temp}
   {$EndIf}
   {$EndIf}
   {$IfDef _XOpen_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef Temp}
    Const
      __Use_Posix2 = 1; {$Define __Use_Posix2 1}
   {$EndIf}

   {$IfDef _Posix_C_Source >= 199309}
   {$Define __Use_Posix 199309}
   {$EndIf}
   {$IfDef _Posix_C_Source >= 199506}
    Const
      __Use_Posix199506 = 1; {$Define __Use_Posix199506 1}
   {$EndIf}


   {$IfDef _XOpen_Source}
    Const
      __Use_XOpen = 1; {$Define __UseE_XOpen 1}
     {$IfDef _XOpen_Source >= 500}
      __Use_XOpen_Extended = 1; {$Define __Use_XOpen_Extended 1}
      __Use_Unix98 = 1; {$Define __Use_Unix98 1}
     {$UnDef _LargeFile_Source}
      _LargeFile_Source = 1; {$Define _LargeFile_Source 1}
     {$IfDef _XOpen_Source > 600}
      __Use_XOpen2K = 1; {$Define __Use_XOpen2K 1}
     {$UnDef __Use_ISOC99}
     {$Define __Use_ISOC99 1}
     {$EndIf}
     {$Else}
     {$IfDef _XOpen_Source_Extended}
      __Use_XOpen_Extended = 1; {$Define __Use_XOpen_Extended 1}
     {$EndIf}
     {$EndIf}
   {$EndIf}

   {$IfDef _LargeFile_Source}
    Const
      __Use_LargeFile = 1; {$Define __Use_LargeFile 1}
   {$EndIf}

   {$IfDef _LargeFile64_Source}
    Const
      __Use_LargeFile64 = 1; {$Define __Use_LargeFile64 1}
   {$EndIf}

   {$IfDef _File_Offset_Bits}
   {$IfDef _File_Offset_Bits = 64}
    Const
      __Use_File_Offset64 = 1; {$Define __Use_File_Offset64 1}
   {$EndIf}
   {$EndIf}

   {$UnDef Temp}
   {$IfDef _BSD_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef _SVid_Source}
   {$Define Temp}
   {$EndIf}
   {$IfDef Temp}
    Const
      __Use_Misc = 1; {$Define __Use_Misc 1}
   {$EndIf}

   {$IfDef _BSD_Source}
    Const
      __Use_BSD = 1; {$Define __Use_BSD 1}
   {$EndIf}

   {$IfDef _SVid_Source}
    Const
      __Use_SVid = 1; {$Define __Use_SVid 1}
   {$EndIf}

   {$IfDef _GNU_Source}
    Const
      __Use_GNU = 1; {$Define __Use_GNU 1}
   {$EndIf}

   {$UnDef Temp}
   {$IfDef _ReEntrant}
   {$Define Temp}
   {$EndIf}
   {$IfDef _Thread_Safe}
   {$Define Temp}
   {$EndIf}
   {$IfDef Temp}
    Const
      __Use_ReEntrant = 1; {$Define __Use_ReEntrant 1}
   {$EndIf}

   { We do support the IEC 559 math functionality, real and complex.}
    Const
      __STDC_IEC_599__ = 1; {$Define __STDC_IEC_559__ 1}
      __STDC_IEC_599_Complex__ = 1; {$Define __STDC_IEC_559_COMPLEX__ 1}

   { wchar_t uses ISO 10646-1 (2nd ed., published 2000-09-15) / Unicode 3.1.}
    Const
      __STDC_ISO_10646__ = 200009; {$Define __STDC_ISO_10646__ 200009}

   { This macro indicates that the installed library is the GNU C Library.
     For historic reasons the value now is 6 and this will stay from now
     on.  The use of this variable is deprecated.  Use __GLIBC__ and
     __GLIBC_MINOR__ now (see below) when you want to test for a specific
     GNU C library version and use the values in <gnu/lib-names.h> to get
     the sonames of the shared libraries.}
   {$UnDef __GNU_Library__}
    Const
      __GNU_Library = 6; {$Define __GNU_Library__ 6}

   { Major and minor version number of the GNU C library package.  Use
     these macros to test for features in specific releases.}
    Const
      __GLibC__ = 2; {$Define __GLibC__ 2}
      __GLibC_Minor__ = 2; {$Define __GLibC_Minor__ 2}

   {  Convenience macros to test the versions of glibc and gcc. Use them like this:
     #if __GNUC_PREREQ (2,8)
     ... code requiring gcc 2.8 or later ...
     #endif
     Note - they won't work for gcc1 or glibc1, since the _MINOR macros
     were not defined then.}

    Function __GNUC_PreReq( Maj, Min: SignedLongInteger ): Boolean;

    Function __GLibC_PreReq( Maj, Min: SignedLongInteger ): Boolean;

   { This is here only because every header file already includes this one.}
   {$IfNDef __Assembler__}
   {$IfNDef _Sys_CDefs_H}

   { $Include sys/cdefs.h }

   {$EndIf}
   { If we don't have __REDIRECT, prototypes will be missing if __USE_FILE_OFFSET64 but not __USE_LARGEFILE[64].}
   {$IfDef __Use_File_Offset64}
   {$IfNDef __ReDirect}
    Const
      __Use_LargeFile = 1; {$Define __Use_LargeFile 1}
      __Use_LargeFile64 = 1; {$Define __Use_LargeFile64 1}
   {$EndIf}
   {$EndIf}
   {$EndIf}

   { Decide whether we can define 'extern inline' functions in headers.}
   {$IfDef __Optimize__}
   {$IfNDef __Optimize_Size__}
   {$IfNDef __No_Inline__}
   {$IfDef __GNUC_PreReq(2,7)}
   Const
     __Use_Extern_Inlines = 1; {$Define __Use_Extern_Inlines 1}
   {$EndIf}
   {$EndIf}
   {$EndIf}
   {$EndIf}

   { This is here only because every header file already includes this one.}
   {$IfNDef _LibC}
   { Get the definitions of all the appropriate `__stub_FUNCTION' symbols.
     <gnu/stubs.h> contains `#define __stub_FUNCTION' when FUNCTION is a stub
     which will always return failure (and set errno to ENOSYS).

     We avoid including <gnu/stubs.h> when compiling the C library itself to
     avoid a dependency loop.  stubs.h depends on every object file.  If
     this #include were done for the library source code, then every object
     file would depend on stubs.h.}
   { $Include gnu/stubs.h}
   {$EndIf}

{--------------}
{ bits/types.h }
{--------------}

    Const
      __Fd_setsize = 1024;

    Type
      __u_char = UnsignedChar;
      __u_short = UnsignedShortInteger;
      __u_int = UnsignedInteger;
      __u_long = UnsignedLongInteger;
      __u_quad_t = Int64;
      __quad_t = Int64;
      __int8_t = ShortInt;
      __uint8_t = Byte;
      __int16_t = Integer;
      __uint16_t = Word;
      __int32_t = LongInt;
      __uint32_t = LongWord;
      __int64_t = Int64;
      __uInt64_t = Int64;
      __qaddr_t = ^__quad_t;
      __dev_t = __u_quad_t;
      __uid_t = __u_int;
      __gid_t = __u_int;
      __ino_t = __u_long;
      __mode_t = __u_int;
      __nlink_t = __u_int;
      __off_t = SignedLongInteger;  {Okay}
      __loff_t = __quad_t;
      __pid_t = LongInt;
      __ssize_t = SignedLongInteger;  {Okay}
      __rlim_t = __u_long;
      __rlim64_t = __u_quad_t;
      __id_t = __u_int;
      __fsid_t = packed Array [ 1 ..2 ] of SignedLongInteger;   {Okay}
      __daddr_t = SignedLongInteger;   {Okay}
      __caddr_t = ^Char;
      __time_t = SignedLongInteger;  {Okay}
      __useconds_t = UnsignedInteger;
      __suseconds_t = SignedLongInteger;
      __swblk_t = SignedLongInteger;
      __clock_t = SignedLongInteger;
      __clockid_t = SignedLongInteger;
      __timer_t = SignedLongInteger;
      __key_t = SignedLongInteger;
      __ipc_pid_t = UnsignedShortInteger;
      __blksize_t = SignedLongInteger;
      __blkcnt_t = SignedLongInteger;
      __blkcnt64_t = __quad_t;
      __fsblkcnt_t = __u_long;
      __fsblkcnt64_t = __u_quad_t;
      __fsfilcnt_t = __u_long;
      __fsfilcnt64_t = __u_quad_t;
      __ino64_t = __u_quad_t;
      __off64_t = __loff_t;
      __t_scalar_t = SignedLongInteger;
      __t_uscalar_t = LongWord;
      __intptr_t = SignedLongInteger;
      __socklen_t = LongWord;

{----------}
{ stddef.h }
{----------}

    Const
      Null: Pointer = Nil;

    Type
      __SIZE_TYPE__ = SignedLongInteger;
      Size_T = __SIZE_TYPE__;
      __WCHAR_TYPE__ = SignedLongInteger;
      WChar_T = __WCHAR_TYPE__;

{--------------}
{ bits/sched.h }
{--------------}

    Const
      Sched_Other = 0;
      Sched_FIFO = 1;
      Sched_Rr = 2;
      CSignal = $ff;
      Clone_VM = $100;
      Clone_FS = $200;
      Clone_Files = $400;
      Clone_SigHand = $800;
      Clone_PID = $1000;
      Clone_PTrace = $2000;
      Clone_VFork = $4000;

    Type
      Sched_Param = packed Record { size is 4 bytes }
                             __sched_priority: LongInt;
                           End;
     {$IfDef VirtualPascal}
      {&Cdecl+}
      Thread_Function = Function( Arg: Pointer ): LongInt;
      {&Cdecl-}
     {$Else}
      Thread_Function = Function( Arg: Pointer ): LongInt; Cdecl;
     {$EndIf}
      __sched_param = packed Record
                               __sched_priority: LongInt;
                             End;

    Function Clone( Fn: Thread_Function; Child_Stack: Pointer; Flags: Integer; Args: Pointer ): LongInt; Cdecl; {okay}

{---------------------}
{ bits/pthreadtypes.h }
{---------------------}

    Type
      _pthread_fastlock = Record
                            __status,
                           {$IfDef CPU32}
                            __SpinLock: LongInt;
                           {$Else}
                           {$IfDef CPU64}
                            __SpinLock: SignedLongInteger;
                           {$Else}
                            __SpinLock: Unknown;
                           {$EndIf} {CPU64}
                           {$EndIf} {CPU32}
                          End;
      _pthread_descr = Pointer {^_pthread_descr_struct};
      __pthread_attr_s = Record {32 bit size should be 36 bytes, 64 bit size should be 56 bytes}
                           __detachstate,
                           __schedpolicy: SignedLongInteger;
                           __schedparam: __sched_param;
                           __inheritsched,
                           __scope: SignedLongInteger;
                           __guardsize: Size_T;
                           __stackaddr_set: SignedLongInteger;
                           __stackaddr: Pointer;
                           __stacksize: Size_T;
                         End;
      PThread_Attr_T = __pthread_attr_s;
      PThread_Cond_T = Record  { size should be 48 bytes }
                         __c_lock: _pthread_fastlock;
                         __c_waiting:  _pthread_descr;
                         __Padding: packed Array [ 1 .. ( 48 - SizeOf( _PThread_FastLock ) - SizeOf( _PThread_Descr ) ) ] of Byte;
                       End;
      PThread_CondAttr_T = Record { Size should be 4 }
                             __dummy: LongInt;
                           End;
      PThread_Key_T = UnsignedInteger;
      PThread_MutEx_T = Record   { 32 bit size should be 24, 64 bit size should be 40 }
                          __m_reserved,
                          __m_count: SignedLongInteger;
                          __m_owner: _pthread_descr;
                          __m_kind: SignedLongInteger;
                          __m_lock: _pthread_fastlock;
                        End;
      PThread_MutExAttr_T = Record  { 32 bit Size should be 4, 64 bit size should be 8 }
                              __mutexkind: SignedLongInteger;
                            End;
      PThread_Once_T = LongInt;
      _pthread_rwlock_t = Record   { 32 bit size should be 32, 64 bit size should be 56 }
                            __rw_lock: _pthread_fastlock;
                            __rw_readers: SignedLongInteger;
                            __rw_writer,
                            __rw_read_waiting,
                            __rw_write_waiting: _pthread_descr;
                            __rw_kind,
                            __rw_pshared: SignedLongInteger;
                          End;
      PThread_RWLock_T = ^_pthread_rwlock_t;
      PThread_RWLockAttr_T = Record { 32 bit Size should be 8, 64 bit size should be 16 }
                               __lockkind,
                               __pshared: SignedLongInteger;
                             End;
      PThread_SpinLock_T = {volatile} LongInt;
      PThread_Barrier_T = Record  { 32 bit size should be 20, 64 bit size should be 32 }
                            __ba_lock: _pthread_fastlock;
                            __ba_required,
                            __ba_present: LongInt;
                            __ba_waiting: _pthread_descr;
                          End;
      PThread_BarrierAttr_T = Record { Size should be 4 }
                                __pshared: LongInt;
                              End;
      PThread_T = UnsignedLongInteger;

{-------------}
{ sys/types.h }
{-------------}

    Const
      Stuff = 1;

    Type
      U_Char = __u_char;
      U_Short = __u_short;
      U_Int = __u_int;
      U_Long = __u_long;
      Quad_T = __quad_t;
      U_Quad_T = __u_quad_t;
      FSID_T = __fsid_t;
      LOff_t = __loff_t;
      INO_T = __ino_t;
      INO64_T = __ino64_t;
      Dev_T = __dev_t;
      GID_T = __gid_t;
      Mode_T = __mode_t;
      NLink_T = __nlink_t;
      UID_T = __uid_t;
     {$IfNDef __Use_File_Offset64}
      Off_T = __off_t;
     {$Else}
      Off_T = __off64_t;
     {$EndIf}
      Off64_T = __off64_t;
      PID_T = __pid_t;
      ID_T = __id_t;
      SSize_T = __ssize_t;
      DAddr_T = __daddr_t;
      CAddr_T = __caddr_t;
      USeconds_T = __useconds_t;
      SUSeconds_T = __suseconds_t;
      Key_Y = __key_t;
      ULong = LongWord;
      UShort = Word;
      UInt = LongWord;
      Int8_T = ShortInt;
      Int16_T = Integer;
      Int32_T = LongInt;
      Int64_T = Int64;
      U_Int8_T = Byte;
      U_Int16_T = Word;
      U_Int32_T = LongWord;
      U_Int64_T = Int64;
      Register_T = LongInt;
      BlkSize_T = __blksize_t;
      BlkCnt_T = __blkcnt_t; {__blkcnt64_t}
      FSBlkCnt_T = __fsblkcnt_t; {__fsblkcnt64_t}
      FSFilCnt_T = __fsfilcnt_t; {__fsfilcnt64_t}
      BlkCnt64_T = __blkcnt64_t;
      FSBlkCnt64_T = __fsblkcnt64_t;
      FSFilCnt64_T = __fsfilcnt64_t;

{-------------}
{ sys/cdefs.h }
{-------------}

    Type
      __ptr_t = Pointer;
      __long_double_t = Extended; {long double}

{-------------}
{ bits/time.h }
{-------------}

    Const
      Clocks_Per_Sec = 1000000;
      Clock_RealTime = 0;
      Clock_Process_CPUTime_ID = 2;
      Clock_Thread_CPUTime_ID = 3;
      Timer_AbsTime = 1;

    Type
      TimeVal = Record {32 bit size is 8 bytes, 64 bit size is 16 bytes }
                  TV_Sec: __time_t;
                  TV_UseC: __suseconds_t;
                End;

    Function __sysconf( Value: LongInt ): LongInt; Cdecl;

{-----------------}
{ bits/wordsize.h }
{-----------------}

    Const
     {$IfDef CPU32}
      __WordSize = 32;
     {$Else}
     {$IfDef CPU64}
      __WordSize = 64;
     {$Else}
      __WordSide = 0;
     {$EndIf} {CPU64}
     {$EndIf} {CPU32}

{----------------}
{ bits/siginfo.h }
{----------------}

    Const
      __SI_Max_Size = 128;
      __SI_Pad_Size = ( __Si_Max_Size div SizeOf( LongInt ) ) - 3; {4}
     {enum}
      SI_AsynCnl = -6;
      SI_SigIO = -5;
      SI_AsyncIO = -4;
      SI_MesgQ = -3;
      SI_Timer = -2;
      SI_Queue = -1;
      SI_User = 0;
      SI_Kernel = $80;
     {enum}
      Ill_IllOpc = 1;
      Ill_IllOpn = 2;
      Ill_IllAdr = 3;
      Ill_IllTrp = 4;
      Ill_PrvOpc = 5;
      Ill_PrvReg = 6;
      Ill_CoProc = 7;
      Ill_BadStk = 8;
     {enum}
      FPE_IntDiv = 1;
      FPE_IntOvf = 2;
      FPE_FltDiv = 3;
      FPE_FltOvr = 4;
      FPE_FltUnd = 5;
      FPE_FltRes = 6;
      FPE_FltInv = 7;
      FPE_FltSub = 8;
     {enum}
      SegV_MapErr = 1;
      SegV_AccErr = 2;
     {enum}
      Bus_AdrAln = 1;
      Bus_AdrErr = 2;
      Bus_ObjErr = 3;
     {enum}
      Trap_BrkPt = 1;
      Trap_Trace = 2;
     {enum}
      Cld_Exited = 1;
      Cld_Killed = 2;
      Cld_Dumped = 3;
      Cld_Trapped = 4;
      Cld_Stopped = 5;
      Cld_Continued = 6;
     {enum}
      Poll_In = 1;
      Poll_Out = 2;
      Poll_Msg = 3;
      Poll_Err = 4;
      Poll_Pri = 5;
      Poll_Hup = 6;
      __SigEv_Max_Size = 64;
      __SigEv_Pad_Size = ( __SigEv_Max_Size div SizeOf( LongInt ) ) - 3; {4}
     {enum}
      SigEv_Signal = 0;
      SigEv_None = 1;
      SigEv_Thread = 2;

    Type
      SigVal = Record
                 Case byte of
                   0:( SiVal_Int: SignedLongInteger );
                   1:( SiVal_Ptr: Pointer );
               End;
      SigVal_T = SigVal;
      _kill_type = Record
                     SI_PID: __pid_t;
                     SI_UID: __uid_t;
                   End;
      _timer_type = Record
                      _timer1,
                      _timer2: UnsignedInteger;
                    End;
      _rt_type = Record
                   SI_PID: __pid_t;
                   SI_UID: __uid_t;
                   SI_SigVal: SigVal_T;
                 End;
      _sigchild_type = Record
                         SI_PID: __pid_t;
                         SI_UID: __uid_t;
                         SI_Status: LongInt;
                         SI_UTime,
                         SI_STime: __clock_t;
                       End;
      _sigfault_type = Record
                         SI_Addr: Pointer;
                       End;
      _sigpoll_type = Record
                        SI_Band: LongInt;
                        SI_Fd: LongInt;
                      End;
      _sifields_type = Record
                         Case Byte of
                          0:( _pad: packed Array [ 0 .. __SI_Pad_Size ] of LongInt );
                          1:( _kill: _kill_type );
                          2:( _timer: _timer_type );
                          3:( _rt: _rt_type );
                          4:( _sigchld: _sigchild_type );
                          5:( _sigfault: _sigfault_type );
                          6:( _sigpoll: _sigpoll_type );
                       End;
      SigInfo = Record
                  Si_SigNo,
                  Si_ErrNo,
                  Si_Code: LongInt;
                  _SiFields: _sifields_type;
                End;
      SigInfo_T = ^SigInfo;
      _sigev_thread_type = Record
                             _function: Function( Data: SigVal_T ): Pointer;
                             _attribute: ^__pthread_attr_s;
                           End;
      _sigev_un_type = Record
                         Case byte of
                           0:( _pad: Array [ 0 .. __SigEv_Pad_Size ] of LongInt );
                           1:( _sigev_thread: _sigev_thread_type );
                       End;
      SigEvent = Record
                   SigEv_Value: SigVal_T;
                   SigEv_SigNo,
                   SigEv_Notify: LongInt;
                   _sigev_un: _sigev_un_type;
                 End;

{--------}
{ time.h }
{--------}

    Type
      Clock_T = __clock_t;
      Time_T = __time_t;
      ClockID_T = __clockid_t;
      Timer_T = __timer_t;
      TimeSpec = Record
                   TV_Sec: __time_t;
                   TV_NSec: LongInt;
                 End;
      Tm = Record
             Tm_Sec,
             Tm_Min,
             Tm_Hour,
             Tm_MDay,
             Tm_Mon,
             Tm_Year,
             Tm_WDay,
             Tm_YDay,
             Tm_IsDST: LongInt;
             Tm_GMTOff: LongInt;
             Tm_Zone: PChar;
           End;
      ITimerSpec = Record
                     IT_Interval,
                     IT_Value: TimeSpec;
                   End;
      PTM = ^TM;

    Var
     {$IfNDef VirtualPascal}
      __tzname: packed Array [ 1 .. 2 ] of PChar; external 'c' name '__tzname';
      __daylight: LongInt; external 'c' name '__daylight';
      __timeZone: LongInt; external 'c' name '__timezone';
      tzname: packed Array [ 1 .. 2 ] of PChar; external 'c' name 'tzname';
      GetDate_Err: LongInt; external 'c' name 'getdate_err';
     {$Else}
(*
      __tzname: packed array [ 1 .. 2 ] of PChar;
      __daylight: LongInt;
      __timeZone: LongInt;
      tzname: packed array [ 1 .. 2 ] of PChar;
      GetDate_Err: LongInt;
*)    Temp1: Byte;
     {$EndIf}

    Function Clock: Clock_T; Cdecl;

    Function Time( Var Timer: Time_T ): Time_T; Cdecl;

    Function DiffTime( Time1, Time0: Time_T ): Double; Cdecl;

    Function MkTime( Var TP: Tm ): Time_T; Cdecl;

    Function StrfTime( S: PChar; MaxSize: Size_T; const Format: PChar; Const TP: TM ): Size_T; Cdecl;

    Function StrpTime( Const S, Fmt: PChar; Var Tp: Tm ): PChar; Cdecl;

    Function GMTime( Const Timer: Time_T ): PTm; CDecl;

    Function LocalTime( Const Timer: Time_T ): PTm; Cdecl;

    Function GMTime_R( Const Timer: Time_T; Var TP: Tm ): PTm; Cdecl;

    Function LocalTime_R( Const Timer: Time_T; Var TP: Tm ): PTm; Cdecl;

    Function AscTime( Const TP: Tm ): PChar; Cdecl;

    Function CTime( Const Timer: Time_T ): PChar; Cdecl;

    Function AscTime_R( Const TP: Tm; Buf: PChar ): PChar; Cdecl;

    Function CTime_R( Const Timer: Time_T; Buf: PChar ): PChar; Cdecl;

    Procedure TZSet; Cdecl;

    Function DayLight: LongInt; Cdecl;

    Function TimeZone: LongInt; Cdecl;
(*
    Function STime( Const When: Time_T ): LongInt; Cdecl;
*)
    Function __IsLeap( Year: LongInt ): Boolean;

    Function TimeGM( Var TP: Tm ): Time_T; Cdecl;

    Function TimeLocal( Var TP: Tm ): Time_T; Cdecl;

    Function DYSize( Year: LongInt ): LongInt; Cdecl;

    Function NanoSleep( Const Requested_Time: TimeSpec; Var Remaining: TimeSpec ): LongInt; Cdecl; {Okay}

{$IfNDef Arm32}

    Function Clock_GetRes( Clock_ID: ClockID_T; Var Res: TimeSpec ): LongInt; Cdecl;

    Function Clock_GetTime( Clock_ID: ClockID_T; Var TP: TimeSpec ): LongInt; Cdecl; {Okay}

    Function Clock_SetTime( Clock_ID: ClockID_T; Const TP: TimeSpec ): LongInt; Cdecl;

    Function Clock_NanoSleep( Clock_Id: ClockID_T; Flags: LongInt; Const Req: TimeSpec; Var Rem: TimeSpec ): LongInt; Cdecl;

    Function Clock_GetCPUClockID( PID: PID_T; Var Clock_ID: ClockID_T ): LongInt; Cdecl;

{$EndIf}

   {$IfDef Obsolete}
    Function Timer_Create( Clock_ID: ClockID_T; Var Evp: SigEvent; Var TimerID: Timer_T ): LongInt; Cdecl;

    Function Timer_Delete( TimerID: Timer_T ): LongInt; Cdecl;

    Function Timer_SetTime( TimerID: Timer_T; Flags: LongInt; Const Value: ITimerSpec; Var OValue: ITimerSpec ): LongInt; Cdecl;

    Function Timer_GetTime( TimerID: Timer_T; Var Value: ITimerSpec ): LongInt; Cdecl;

    Function Timer_GetOverRun( TimerID: Timer_T ): LongInt; Cdecl;
   {$EndIf} {obsolete}

    Function GetDate( _String: PChar ): PTM; Cdecl;

    Function GetDate_R( _String: PChar; Var ResBuf: Tm ): LongInt; Cdecl;

{---------------}
{ bits/sigset.h }
{---------------}

    Const
      _SigSet_NWords = 1024 div ( 8 * SizeOf( LongInt ) );

    Type
      __sig_atomic_t = LongInt;
      __sigset = Record
                   __val: packed Array [ 1 .. _SigSet_NWords ] of UnsignedLongInteger;
                 End;
      __sigset_t = ^__sigset;
      SigSet_T = __sigset_t;

    Function __sigmask( Sig: LongInt ): LongInt;

    Function __sigword( Sig: LongInt ): LongInt;

    Function __sigemptyset( Var _Set: SigSet_T ): LongInt;

    Function __sigfillset( Var _Set: SigSet_T ): LongInt;

    Function __sigisemptyset( Const _Set: SigSet_T ): Boolean;

    Function __sigandset( Var Dest: SigSet_T; Const Left, Right: SigSet_T ): LongInt;

    Function __sigorset( Var Dest: SigSet_T; Const Left, Right: SigSet_T ): LongInt;

   {$IfNDef FreePascal}
    Function __sigismember( Const Data1: __sigset_t; Data2: LongInt ): LongInt; Cdecl;

    Function __sigaddset( Var Data1: __sigset_t; Data2: LongInt ): LongInt; Cdecl;

    Function __sigdelset( Var Data1: __sigset_t; Data2: LongInt ): LongInt; Cdecl;
   {$EndIf}

{---------------}
{ bits/signum.h }
{---------------}

    Const
      SigHUp = 1; {hangup}
      SigInt = 2; {interrupt}
      SigQuit = 3; {quit}
      SigIll = 4; {Illegal instruction}
      SigTrap = 5; {trace trap}
      SigAbrt = 6; {abort}
      SigIOT = 6; {IO Trap}
      SigBus = 7; {Bus error}
      SigFPE = 8; {Floating-point exception}
      SigKill = 9; {Kill, unblockable}
      SigUsr1 = 10; {User-defined signal 1}
      SigSegV = 11; {segmentation violation}
      SigUsr2 = 12; {User-defined signal 2}
      SigPipe = 13; {Broken pipe}
      SigAlrm = 14; {Alart clock}
      SigTerm = 15; {Termination}
      SigStkFlt = 16; {stack fault}
      SigCld = 17; {Child status changed}
      SigChld = 17; {Child status changed}
      SigCont = 18; {Continue}
      SigStop = 19; {Stop, unblockable}
      SigTStp = 20; {keyboard stop}
      SigTTIn = 21; {Background read from TTY}
      SigTTOu = 22; {Background write to TTY}
      SigUrg = 23; {Urgent condition on socket}
      SigXCPU = 24; {CPU limit exceeded}
      SigXFSz = 25; {File size limit exceeded}
      SigVtAlrm = 26; {Virtual alarm clock}
      SigProf = 27; {Profiling alarm clock}
      SigWinCh = 28; {Window size change}
      SigPoll = 29; {Pollable event occured}
      SigIO = 29; {I/O now possible}
      SigPwR = 30; {Power failure restart}
      SigSys = 31; {Bad system call}
      SigUnused = 31;
      _NSig = 64; {biggest signal number + 1}
      __sigrtmin = 32;
      __sigrtmax = _NSig - 1;

    Var
      SigRtMin,
      SigRtMax: LongInt;

{------------------}
{ bits/sigaction.h }
{------------------}

    Const
     {bits in SA_Flags}
      SA_NoCldStop = 1; {Don't send SigChld when children stop}
      SA_NoCldWait = 2; {Don't create zombie on child death}
      SA_SigInfo = 4; {Invoke signal-catching function with 3 arguments instead of 1}
      SA_OnStack = $8000000; {use signal stack by using sa_restorer}
      SA_Restart = $10000000; {Restart syscall on signal return}
      SA_NoDefer = $40000000; {Don't automaticall block the signal when handler is being execute}
      SA_ResetHand = $80000000; {Reset to sig_dfl on entry to handler}
      SA_Interrupt = $20000000; {Historical no-op}
      SA_NoMask = Sa_NoDefer;
      SA_OneShot = SA_ResetHand;
      SA_Stack = SA_OnStack;
     { values for the how argument to sigprocmask}
      Sig_Block = 0; {block signals}
      Sig_Unblock = 1; {unblock signals}
      Sig_SetMask = 2; {Set the set of blocked signals}

    Type
     {$IfDef VirtualPascal}
     {&Cdecl+}
      __sighandler_t = Procedure( Signal: LongInt );
      SA_SigAction_Type = Procedure( Signal: LongInt; SignalContext: SigInfo_T; Var Data3 );
     {&Cdecl-}
     {$Else}
      __sighandler_t = Procedure( Signal: LongInt ); Cdecl; {moved here for compiler}
      SA_SigAction_Type = Procedure( Signal: LongInt; SignalContext: SigInfo_T; Var Data3 ); Cdecl;
     {$EndIf} {VirtualPascal}
      SA_Handler_Type = Record
                          Case Byte of
                            0:( SA_Handler: __sighandler_t );
                            1:( SA_SigAction: SA_SigAction_Type );
                        End;
      SigAction = Record
                    __sigAction_handler: SA_handler_type;
                    { Used when SA_SigInfo is not set}
                    {SA_Handler = __sigAction_Handler.SA_Handler}
                    { Used when SA_SigInfo is set}
                    {SA_SigAction = __SigAction_Handler.SA_SigAction}
                    SA_Mask: __sigset_t;
                    SA_Flags: LongInt;
                   {$IfDef VirtualPascal}
                   {&Cdecl+}
                    SA_Restorer: Procedure;
                   {&Cdecl-}
                   {$Else}
                    SA_Restorer: Procedure; Cdecl;
                   {$EndIf}
                  End;

{---------------} {-----------}
{ bits/signum.h } { continued }
{---------------} {-----------}

    Var
      Sig_Err: __sighandler_t;
      Sig_Dfl: __sighandler_t;
      Sig_Ign: __sighandler_t;
      Sig_Hold: __sighandler_t;

{------------------}
{ asm/sigcontext.h }
{------------------}

    Const
      X86_FXSR_Magic = $0000;

    Type
      _fpreg = packed Record
                        Significand: Array [ 1 .. 4 ] of UnsignedShortInteger;
                        Exponent: UnsignedShortInteger;
                      End;
      _fpxreg = Record
                  Significand: Array [ 1 .. 4 ] of UnsignedShortInteger;
                  Exponent: UnsignedShortInteger;
                  Padding: Array [ 1 .. 3 ] of UnsignedShortInteger;
                End;
      _xmmreg = Record
                  Element: Array [ 1 .. 4 ] of UnsignedLongInteger;
                End;
      _fpstate = packed Record
                         CW,
                         SW,
                         Tag,
                         IPOff,
                         CsSel,
                         DataOff,
                         DataSel: UnsignedLongInteger;
                         _St: Array [ 1 .. 8 ] of _fpreg;
                         Status,
                         Magic: UnsignedShortInteger; { $ffff = regular fpu data only}
                         _fxsr_env: Array [ 1 .. 6 ] of UnsignedLongInteger;
                         MXCsr,
                         Reserved: UnsignedLongInteger;
                         _fxsr_st: Array [ 1 .. 8 ] of _fpxreg;
                         _xmm: Array [ 1 .. 8 ] of _xmmreg;
                         padding: Array [ 1 .. 56 ] of UnsignedLongInteger;
                       End;
      SigContext = Record
                     GS, __gsh,
                     FS, __fsh,
                     ES, __esh,
                     DS, __dsh: UnsignedShortInteger;
                     EDi,
                     ESi,
                     EBP,
                     ESP,
                     EBX,
                     EDx,
                     ECx,
                     EAx,
                     TrapNo,
                     Err,
                     EIP: UnsignedLongInteger;
                     CS, __csh: UnsignedShortInteger;
                     EFlags,
                     Esp_At_Signal: UnsignedLongInteger;
                     SS, __ssh: UnsignedShortInteger;
                     fpState: ^_fpstate;
                     OldMask,
                     Cr2: UnsignedLongInteger;
                   End;

{-----------------}
{ bits/sigstack.h }
{-----------------}

    Const
      {possible values for ss_flags}
      {enum}
       SS_OnSTack = 1;
       SS_Disable = 2;
      {minimum stack size for a signal handler}
       MinSigStkSz = 2048;
      {system default stack size}
       SigStkSz = 8192;

    Type
      SigStack = Record {obsolute}
                   SS_SP: Pointer; {signal stack pointer}
                   SS_OnStack: LongInt; {Nonzero if executing on this stack}
                 End;
      SigAltStack = Record {preferred interface}
                      SS_Sp: Pointer;
                      SS_Flags: LongInt;
                      SS_Size: Size_T;
                    End;
      Stack_T = ^SigAltStack;

{----------------}
{ sys/ucontext.h } { Changed for AMD64 }
{----------------}

    Const
      NGReg = 19;
     {enum}
      Reg_Gs = 0;
      Reg_Fs = 1;
      Reg_Es = 2;
      Reg_Ds = 3;
      Reg_EDi = 4;
      Reg_ESi = 5;
      Reg_EBP = 6;
      Reg_ESP = 7;
      Reg_EBx = 8;
      Reg_EDx = 9;
      Reg_ECx = 10;
      Reg_EAx = 11;
      Reg_TrapNo = 12;
      Reg_Err = 13;
      Reg_EIP = 14;
      Reg_CS = 15;
      Reg_EFL = 16;
      Reg_UESP = 17;
      Reg_SS = 18;

    Type
      GReg_T = LongInt;
      GRegSet_T = Array[ 1 .. NGReg ] of GReg_T;
      _libc_fpreg = Record
                      Significand: Array[ 1 .. 4 ] of UnsignedShortInteger;
                      Exponent: UnsignedShortInteger;
                    End;
      _libc_fpstate = Record
                        Cw,
                        Sw,
                        Tag,
                        IpOff,
                        CSSel,
                        DataOff,
                        DataSel: UnsignedLongInteger;
                        _St: packed Array[ 1 .. 8 ] of _libc_fpreg;
                        Status: UnsignedLongInteger;
                      End;
      FPRegSet_T = _libc_fpstate;
      MContext_T = Record
                     GRegs: GRegSet_T;
                     FPRegs: FPRegSet_T;
                     OldMask,
                     Cr2: UnsignedLongInteger;
                   End;
      UContext_T = ^UContext;
      UContext = Record
                   UC_Flags: UnsignedLongInteger;
                   UC_Link: UContext_T;
                   UC_Stack: Stack_T;
                   UC_MContext: MContext_T;
                   UC_SigMask: __sigset_t;
                   __fpRegs_Mem: _libc_fpstate;
                 End;
{------------}
{ ucontext.h }
{------------}

    Type
      Procedure_Type = Procedure;

    Function GetContext( Var UCP: UContext_T ): LongInt; Cdecl;

    Function SetContext( Const UCP: UContext_T ): LongInt; Cdecl;

    Function SwapContext( Var OUCP: UContext_T; Const UCP: UContext_T ): LongInt; Cdecl;

    Procedure MakeContext( Var UCP: UContext_T; Func: Procedure_Type; ArgC: LongInt ); Cdecl;

{------------------}
{ bits/sigthread.h }
{------------------}

    Function PThread_SigMask( How: LongInt; Const NewMask: __sigset_t; Var OldMask: __sigset_t ): LongInt; Cdecl;

    Function PThread_Kill( Thread: PThread_T; SigNo: LongInt ): LongInt; Cdecl; {okay}

{----------}
{ signal.h }
{----------}

    Const
      SV_OnStack = 1;
      SV_Interrupt = 2;
      SV_ResetHand = 4;

    Type
      Sig_Atomic_T = __Sig_Atomic_T;
     { __sighandler_t = Procedure( Signal: LongInt );} {already defined,but original here}
      SigHandler_T = __sighandler_t;
      SigVec = Record
                 SV_Handler: __sighandler_t;
                 SV_Mask: LongInt;
                 Case byte of
                   0:( SV_Flags: LongInt );
                   1:( SV_OnStack: LongInt );
               End;

    Var
     {$IfNDef VirtualPascal}
      _sys_siglist: packed Array[ 1 .. _NSig ] of PChar; external 'c' name '_sys_siglist';
      sys_siglist: packed Array[ 1 .. _NSig ] of PChar; external 'c' name 'sys_siglist';
     {$Else}
      Temp2: Byte;
     {$EndIf}

    Function __sysv_signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t; Cdecl;

    Function Signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t; Cdecl;

    Function bsd_Signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t; Cdecl;

    Function sSignal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t; Cdecl;

    Function Kill( PID: __pid_t; Sig: LongInt ): LongInt; Cdecl; {okay}

    Function Killpg( PGrp: __pid_t; Sig: LongInt ): LongInt; Cdecl;

    Function _Raise( Sig: LongInt ): LongInt; Cdecl;

    Function gsignal( Sig: LongInt ): LongInt; Cdecl;

    Procedure psignal( Sig: LongInt; Const S: PChar ); Cdecl;

    Function __sigpause( Sig_Or_Mask, Is_Sig: LongInt ): LongInt; Cdecl;

    Function SigPause( Sig: LongInt ): LongInt;

    Function SigBlock( Mask: LongInt ): LongInt; Cdecl;

    Function SigSetMask( Mask: LongInt ): LongInt; Cdecl;

    Function SigGetMask: LongInt; Cdecl;

    Function SigEmptySet( Var _Set: SigSet_T ): LongInt; Cdecl;

    Function SigFillSet( Var _Set: SigSet_T ): LongInt; Cdecl;

    Function SigAddSet( Var _Set: SigSet_T; SigNo: LongInt ): LongInt; Cdecl;

    Function SigDelSet( Var _Set: SigSet_T; SigNo: LongInt ): LongInt; Cdecl;

    Function SigIsMember( Const _Set: SigSet_T; SigNo: LongInt ): LongInt; Cdecl;

    Function SigIsEmptySet( Const _Set: SigSet_T ): LongInt; Cdecl;

    Function SigAndSet( Var _Set: SigSet_T; Const Left, Right: SigSet_T ): LongInt; Cdecl;

    Function SigOrSet( Var _Set: SigSet_T; Const Left, Right: SigSet_T ): LongInt; Cdecl;

    Function SigProcMask( How: LongInt; Const _Set: SigSet_T; Var OSet: SigSet_T ): LongInt; Cdecl;

    Function SigSuspend( Const _Set: SigSet_T ): LongInt; Cdecl;

    Function SigActionFunction( Sig: LongInt; Const Act: SigAction; Var OAct: SigAction ): LongInt; Cdecl;

    Function SigPending( Var _Set: SigSet_T ): LongInt; Cdecl;

    Function SigWait( Const _Set: SigSet_T; Var Sig: LongInt ): LongInt; Cdecl;

    Function SigWaitInfo( Const _Set: SigSet_T; Var Info: SigInfo_T ): LongInt; Cdecl;

    Function SigTimedWait( Const _Set: SigSet_T; Var Info: SigInfo_T; Const TimeOut: TimeSpec ): LongInt; Cdecl;

    Function SigQueue( PID: __pid_t; Sig: LongInt; Const Val: SigVal ): LongInt; Cdecl;

   {$IfNDef FreePascal}
    Function SigVecFunction( Sig: LongInt; Const Vec: SigVec; Var OVec: SigVec ): LongInt; Cdecl;
   {$EndIf} {FP}

   {$IfDef Obsolete}
    Function SigReturn( Var SPC: SigContext ): LongInt; Cdecl;
   {$EndIf} {obsolete}

    Function SigInterrupt( Sig, Interrupt: LongInt ): LongInt; Cdecl;

    Function SigStackFunction( Var __SS, _OSS: SigStack ): LongInt; Cdecl;

    Function SigaltStackFunction( Const __SS: SigaltStack; Var __Oss: SigaltStack ): LongInt; Cdecl;

    Function SigHold( Sig: LongInt ): LongInt; Cdecl;

    Function SigRelse( Sig: LongInt ): LongInt; Cdecl;

    Function SigIgnore( Sig: LongInt ): LongInt; Cdecl;

    Function SigSet( Sig: LongInt; _Disp: __sighandler_t ): __sighandler_t; Cdecl;

    Function __libc_current_sigrtmin: LongInt; Cdecl;

    Function __libc_current_sigrtmax: LongInt; Cdecl;

{------------}
{ bits/ipc.h }
{------------}

    Const
     {mode bits for msgget, semget and shmget}
      IPC_Creat = 512; {create key if it doesn't exist}
      IPC_Excl = 1024; {fail if key exists}
      IPC_NoWait = 2048; {return error on wait}
     {control commands for msgctl, semctl and shmctl}
      IPC_RmID = 0; {remove identifier}
      IPC_Set = 1; {Set IPC_Perm options}
      IPC_Stat = 2; {get IPC_Perm options}
      IPC_Info = 3; {See IPCS}
     {special key value}
      IPC_Private: __key_t = 0;

    Type
      IPC_Perm = packed Record
                          Key: __key_t;
                          UID: __uid_t;
                          GID: __gid_t;
                          CUID: __uid_t;
                          CGID: __gid_t;
                          Mode,
                          __Pad1,
                          __Seq,
                          __Pad2: UnsignedShortInteger;
                          __Unused1,
                          __Unused2: UnsignedLongInteger;
                        End;

{-----------}
{ sys/ipc.h }
{-----------}

    Type
      Key_T = __key_t;

    Function FTOk( Const PathName: PChar; Proj_Id: LongInt ): Key_T; Cdecl;

{------------}
{ bits/sem.h }
{------------}

    Const
     { flags for semop}
      Sem_Undo = $1000; {undo the operation on exit}
     { commands for semctl}
      GetPID = 11; {get SemPID}
      GetVal = 12; {get SemVal}
      GetAll = 13; {get all SemVal's}
      GetNCnt = 14; {get SemNCnt}
      GetZCnt = 15; {get SemZCnt}
      SetVal = 16; {set SemVal}
      SetAll = 17; {set all semval's}
     { Ipcs ctl cmds}
      Sem_Stat = 18;
      Sem_Info = 19;

    Type
      SemId_DS = packed Record
                          Sem_Perm: IPC_Perm;
                          Sem_OTime: __time_t;
                          __unused1: UnsignedLongInteger;
                          Sem_CTime: __time_t;
                          __unused2,
                          Sem_NSems,
                          __unused3,
                          __unused4: UnsignedLongInteger;
                        End;
      SemInfo = Record
                  SemMap,
                  SemMNI,
                  SemMNs,
                  SemMSl,
                  SemOpm,
                  SemUme,
                  SemUsz,
                  SemVmx,
                  SemAeM: LongInt;
                End;

{-----------}
{ sys/sem.h }
{-----------}

  { System V style IPC}
  { definition is found in XPG2}

    Type
      SemBuf = packed Record {size is 6 bytes}
                        Sem_Num: UnsignedShortInteger;
                        Sem_Op,
                        Sem_Flg: ShortInteger;
                      End;

    Function SemCTL( SemID, SemNum, Cmd: LongInt; Extra: Pointer ): LongInt; Cdecl; {okay}

    Function SemGet( Key: Key_T; NSem, SemFlg: LongInt ): LongInt; Cdecl; {okay}

    Function SemOp( SemId: LongInt; Var SOps: SemBuf; NsOps: Size_T ): LongInt; Cdecl; {okay}

{-------------}
{ semaphore.h }
{-------------}

    Const
      Sem_Failed = 0;
      Sem_Value_Max = $7FFFFFFF;

    Type
      Sem_T = packed Record { 32 bit size is 16 bytes, 64 bit size is 24 bytes }
                       __Sem_Lock: _PThread_FastLock;
                       __Sem_Value: SignedLongInteger;
                       __Sem_Waiting: _PThread_Descr;
                     End;

    Function Sem_Init( Var Sem: Sem_T; PShared: LongInt; Value: LongWord ): LongInt; Cdecl; {okay}

    Function Sem_Destroy( Var Sem: Sem_T ): LongInt; Cdecl; {okay}

    Function Sem_Open( Name: PChar; OFlag: Integer ): Sem_T; Cdecl;

    Function Sem_Unlink( Name: PChar ): LongInt; Cdecl;

    Function Sem_Wait( Var Sem: Sem_T ): LongInt; Cdecl; {okay}

    Function Sem_TimedWait( Var Sem: Sem_T; Const AbsTime: TimeSpec ): LongInt; Cdecl;

    Function Sem_TryWait( Var Sem: Sem_T ): LongInt; Cdecl; {okay}

    Function Sem_Post( Var Sem: Sem_T ): Integer; Cdecl; {okay}

    Function Sem_GetValue( Var Sem: Sem_T; Var SVal: LongInt ): LongInt; Cdecl; {okay}

{-------------}
{ asm/errno.h }
{-------------}

    Const
      EPerm = 1;            { Operation not permitted}
      ENoEnt = 2;           { No such file or directory}
      ESrch = 3;            { No such process}
      EIntr = 4;            { Interrupted system call}
      EIO = 5;              { I/O error}
      ENXIO = 6;            { No such device or address}
      E2Big = 7;            { Arg list too long}
      ENoExec = 8;          { Exec format error}
      EBadF = 9;            { Bad file number}
      EChild = 10;          { No child processes}
      EAgain = 11;          { Try again}
      ENoMem = 12;          { Out of memory}
      EAcces = 13;          { Permission denied}
      EFault = 14;          { Bad address}
      ENotBlk = 15;         { Block device required}
      EBusy = 16;           { Device or resource busy}
      EExist = 17;          { File exists}
      EXDev = 18;           { Cross-device link}
      ENoDev = 19;          { No such device}
      ENotDir = 20;         { Not a directory}
      EIsDir = 21;          { Is a directory}
      EInval = 22;          { Invalid argument}
      ENFile = 23;          { File table overflow}
      EMFile = 24;          { Too many open files}
      ENotTy = 25;          { Not a typewriter}
      ETxtBsy = 26;         { Text file busy}
      EFBig = 27;           { File too large}
      ENoSpc = 28;          { No space left on device}
      ESPipe = 29;          { Illegal seek}
      EROFS = 30;           { Read-only file system}
      EMLink = 31;          { Too many links}
      EPipe = 32;           { Broken pipe}
      EDOM = 33;            { Math argument out of domain of func}
      ERange = 34;          { Math result not representable}
      EDeadLk = 35;         { Resource deadlock would occur}
      ENameTooLong = 36;    { File name too long}
      ENoLck = 37;          { No record locks available}
      ENoSys = 38;          { Function not implemented}
      ENotEmpty = 39;       { Directory not empty}
      ELoop = 40;           { Too many symbolic links encountered}
      EWouldBlock = EAGain; { Operation would block}
      ENoMsg = 42;          { No message of desired type}
      EIDRm = 43;           { Identifier removed}
      EChRng = 44;          { Channel number out of range}
      EL2NSync = 45;        { Level 2 not synchronized}
      EL3Hlt = 46;          { Level 3 halted}
      EL3Rst = 47;          { Level 3 reset}
      ELNRng = 48;          { Link number out of range}
      EUnAtch = 49;         { Protocol driver not attached}
      ENoCSI = 50;          { No CSI structure available}
      EL2Hlt = 51;          { Level 2 halted}
      EBadE = 52;           { Invalid exchange}
      EBadR = 53;           { Invalid request descriptor}
      EXFull = 54;          { Exchange full}
      ENoAno = 55;          { No anode}
      EBadRqC = 56;         { Invalid request code}
      EBadSlt = 57;         { Invalid slot}
      EDeadLock = EDeadLk;
      EBFont = 59;          { Bad font file format}
      ENoStr = 60;          { Device not a stream}
      ENoData = 61;         { No data available}
      ETime = 62;           { Timer expired}
      ENoSR = 63;           { Out of streams resources}
      ENoNet = 64;          { Machine is not on the network}
      ENoPkg = 65;          { Package not installed}
      ERemote = 66;         { Object is remote}
      ENoLink = 67;         { Link has been severed}
      EAdv = 68;            { Advertise error}
      ESrMnt = 69;          { Srmount error}
      EComm = 70;           { Communication error on send}
      EProto = 71;          { Protocol error}
      EMultiHop = 72;       { Multihop attempted}
      EDotDot = 73;         { RFS specific error}
      EBadMsg = 74;         { Not a data message}
      EOverFlow = 75;       { Value too large for defined data type}
      ENotUniq = 76;        { Name not unique on network}
      EBadFD = 77;          { File descriptor in bad state}
      ERemChg = 78;         { Remote address changed}
      ELibAcc = 79;         { Can not access a needed shared library}
      ELIbBad = 80;         { Accessing a corrupted shared library}
      ELibScn = 81;         { .lib section in a.out corrupted}
      ELibMax = 82;         { Attempting to link in too many shared libraries}
      ELibExec = 83;        { Cannot exec a shared library directly}
      EIlSeq = 84;          { Illegal byte sequence}
      ERestart = 85;        { Interrupted system call should be restarted}
      EStrPipe = 86;        { Streams pipe error}
      EUsers = 87;          { Too many users}
      ENotSock = 88;        { Socket operation on non-socket}
      EDestAddrReq = 89;    { Destination address required}
      EMsgSize = 90;        { Message too long}
      EProtoType = 91;      { Protocol wrong type for socket}
      ENoProtoOpt = 92;     { Protocol not available}
      EProtoNoSupport = 93; { Protocol not supported}
      ESockTNoSupport = 94; { Socket type not supported}
      EOpNotSupp = 95;      { Operation not supported on transport endpoint}
      EPFNoSupport = 96;    { Protocol family not supported}
      EAFNoSupport = 97;    { Address family not supported by protocol}
      EAddrInUse = 98;      { Address already in use}
      EAddrNotAvail = 99;   { Cannot assign requested address}
      ENetDown = 100;       { Network is down}
      ENetUnreach = 101;    { Network is unreachable}
      ENetReset = 102;      { Network dropped connection because of reset}
      EConnAborted = 103;   { Software caused connection abort}
      EConnReset = 104;     { Connection reset by peer}
      ENoBufS = 105;        { No buffer space available}
      EIsConn = 106;        { Transport endpoint is already connected}
      ENotConn = 107;       { Transport endpoint is not connected}
      EShutDown = 108;      { Cannot send after transport endpoint shutdown}
      ETooManyRefs = 109;   { Too many references: cannot splice}
      ETimedOut = 110;      { Connection timed out}
      EConnRefused = 111;   { Connection refused}
      EHostDown = 112;      { Host is down}
      EHostUnreach = 113;   { No route to host}
      EAlready = 114;       { Operation already in progress}
      EInProgress = 115;    { Operation now in progress}
      EStale = 116;         { Stale NFS file handle}
      EUClean = 117;        { Structure needs cleaning}
      ENotNam = 118;        { Not a XENIX named type file}
      ENAvail = 119;        { No XENIX semaphores available}
      EIsNam = 120;         { Is a named type file}
      ERemoteIO = 121;      { Remote I/O error}
      EDQuot = 122;         { Quota exceeded}
      ENoMedium = 123;      { No medium found}
      EMediumType = 124;    { Wrong medium type}

{---------------}
{ linux/errno.h }
{---------------}

    Const
     { Should never be seen by user programs}
      ERESTARTSYS = 512;
      ERESTARTNOINTR = 513;
      ERESTARTNOHAND = 514; { restart if no handler..}
      ENOIOCTLCMD = 515; { No ioctl command}
     {Defined for the NFSv3 protocol}
      EBADHANDLE = 521; { Illegal NFS file handle}
      ENOTSYNC = 522; { Update synchronization mismatch}
      EBADCOOKIE = 523; { Cookie is stale}
      ENOTSUPP = 524; { Operation is not supported}
      ETOOSMALL = 525; { Buffer or request is too small}
      ESERVERFAULT = 526; { An untranslatable error occurred}
      EBADTYPE = 527; { Type not supported by server}
      EJUKEBOX = 528; { Request initiated, but will not complete before timeout}

{---------}
{ errno.h }
{---------}

    Const
      ECanceled = 125;

    Type
      LongIntegerPointer = ^LongInt;

   {$IfDef Obsolete}
   { Var
      ErrNo: LongWord; External 'c' name 'errno';  }
   {$EndIf} {obsolete}

    Function __errno_location: LongIntegerPointer; Cdecl;

    Procedure __set_errno( Value: LongInt );

    Function Get_ErrNo: LongInt;

{---------}
{ sched.h }
{---------}

    Type
     { Define the real names for the elements of `struct sched_param'.}
      Sched_Priority = LongInt;

   { Set scheduling parameters for a process.}
    Function Sched_SetParam ( PID: __pid_t; Const Param: Sched_Param ): LongInt; Cdecl;

   { Retrieve scheduling parameters for a particular process.}
    Function Sched_GetParam( PID: __pid_t; Var Param: Sched_Param ): LongInt; Cdecl;

   { Set scheduling algorithm and/or parameters for a process.}
    Function Sched_SetScheduler( PID: __pid_t; Policy: LongInt; Const Param: Sched_Param ): LongInt; Cdecl;

   { Retrieve scheduling algorithm for a particular purpose.}
    Function Sched_GetScheduler( PID: __pid_t ): LongInt; Cdecl;

   { Yield the processor.}
    Function Sched_Yield: LongInt; Cdecl; {okay}

   { Get maximum priority value for a scheduler.}
    Function Sched_Get_Priority_Max( Algorithm: LongInt ): LongInt; Cdecl; {okay}

   { Get minimum priority value for a scheduler.}
    Function Sched_Get_Priority_Min( Algorithm: LongInt ): LongInt; Cdecl; {okay}

   { Get the SCHED_RR interval for the named process.}
    Function Sched_rr_Get_Interval( PID: __pid_t; Var T: TimeSpec ): LongInt; Cdecl;

{----------}
{ limits.h }
{----------}

    Const
     { Maximum length of any multibyte character in any locale.
       We define this value here since the gcc header does not define
       the correct value.}
      MB_Len_Max = 16;
     { These assume 8-bit `char's, 16-bit `short int's, and 32-bit `int's and `long int's.}
     { Number of bits in a `char'}
      Char_Bit = 8;
     { Minimum and maximum values a `signed char' can hold.}
      SChar_Min = -128;
      SChar_Max = 127;
     { Maximum value an `unsigned char' can hold.  (Minimum is 0.)}
      UChar_Max = 255;
     { Minimum and maximum values a `char' can hold.}
     {$IfDef __Char_Unsigned__}
      Char_Min = 0;
      Char_Max = UChar_Max;
     {$Else}
      Char_Min = SChar_Min;
      Char_Max = SChar_Max;
     {$EndIf}
     { Minimum and maximum values a `signed short int' can hold.}
      Shrt_Min = -32768;
      Shrt_Max = 32767;
     { Maximum value an `unsigned short int' can hold.  (Minimum is 0.)}
      UShrt_Max = 65535;
     { Minimum and maximum values a `signed int' can hold.}
      Int_Max = 2147483647;
      Int_Min = -Int_Max - 1;
     { Maximum value an `unsigned int' can hold.  (Minimum is 0.)}
     {$IfDef VirtualPascal}
      UInt_Max = $FFFFFFFF;
     {$Else}
      UInt_Max = 4294967295;
     {$EndIf}
     { Minimum and maximum values a `signed long int' can hold.}
     {$IfDef __WordSize = 64}
      Long_Max = 9223372036854775807;
     {$Else}
      Long_Max = 2147483647;
     {$EndIf}
      Long_Min = -Long_Max - 1;
     { Maximum value an `unsigned long int' can hold.  (Minimum is 0.)}
     {$IfDef __WordSize = 64}
      ULong_Max = 18446744073709551615;
     {$Else}
     {$IfDef VirtualPascal}
      ULong_Max = $FFFFFFFF;
     {$Else}
      ULong_Max = 4294967295;
     {$EndIf} {virtualPascal}
     {$EndIf}
     { Minimum and maximum values a `signed long long int' can hold.}
     {$IfDef VirtualPascal}
      LLong_Max: Comp = 9223372036854775807.0;
      LLong_Min: Comp = -9223372037854775808.0;
     {$Else}
      LLong_Max = 9223372036854775807;
      LLong_Min = -LLong_Max - 1;
     {$EndIf}
     { Maximum value an `unsigned long long int' can hold.  (Minimum is 0.)}
     {$IfDef VirtualPascal}
      ULLong_Max: Comp = -9223372037854775808.0; { Can't think of another way around this limitation }
     {$Else}
      ULLong_Max = 18446744073709551615;
     {$EndIf}
     { $IfDef __Use_POSIX}
     { These are the standard-mandated minimum values.}
     { Minimum number of operations in one list I/O call.}
      _POSIX_AIO_LISTIO_MAX = 2;
     { Minimal number of outstanding asynchronous I/O operations.}
      _POSIX_AIO_MAX = 1;
     { Maximum length of arguments to `execve', including environment.}
      _POSIX_ARG_MAX = 4096;
     { Maximum simultaneous processes per real user ID.}
      _POSIX_CHILD_MAX = 6;
     { Minimal number of timer expiration overruns.}
      _POSIX_DELAYTIMER_MAX = 32;
     { Maximum link count of a file.}
      _POSIX_LINK_MAX = 8;
     { Number of bytes in a terminal canonical input queue.}
      _POSIX_MAX_CANON = 255;
     { Number of bytes for which space will be available in a terminal input queue.}
      _POSIX_MAX_INPUT = 255;
     { Maximum number of message queues open for a process.}
      _POSIX_MQ_OPEN_MAX = 8;
     { Maximum number of supported message priorities.}
      _POSIX_MQ_PRIO_MAX = 32;
     { Number of simultaneous supplementary group IDs per process.}
      _POSIX_NGROUPS_MAX = 0;
     { Number of files one process can have open at once.}
      _POSIX_OPEN_MAX = 16;
     { Number of descriptors that a process may examine with `pselect' or `select'.}
      _POSIX_FD_SETSIZE = _POSIX_OPEN_MAX;
     { Number of bytes in a filename.}
      _POSIX_NAME_MAX = 14;
     { Number of bytes in a pathname.}
      _POSIX_PATH_MAX = 256;
     { Number of bytes than can be written atomically to a pipe.}
      _POSIX_PIPE_BUF = 512;
     { Minimal number of realtime signals reserved for the application.}
      _POSIX_RTSIG_MAX = 8;
     { Number of semaphores a process can have.}
      _POSIX_SEM_NSEMS_MAX = 256;
     { Maximal value of a semaphore.}
      _POSIX_SEM_VALUE_MAX = 32767;
     { Number of pending realtime signals.}
      _POSIX_SIGQUEUE_MAX = 32;
     { Largest value of a `ssize_t'.}
      _POSIX_SSIZE_MAX = 32767;
     { Number of streams a process can have open at once.}
      _POSIX_STREAM_MAX = 8;
     { Maximum length of a timezone name (element of `tzname').}
      _POSIX_TZNAME_MAX = 6;
     { Maximum number of connections that can be queued on a socket.}
      _POSIX_QLIMIT = 1;
     { Maximum number of bytes that can be buffered on a socket for send or receive.}
      _POSIX_HIWAT = _POSIX_PIPE_BUF;
     { Maximum number of elements in an `iovec' array.}
      _POSIX_UIO_MAXIOV = 16;
     { Maximum number of characters in a tty name.}
      _POSIX_TTY_NAME_MAX = 9;
     { Number of timer for a process.}
      _POSIX_TIMER_MAX = 32;
     { Maximum length of login name.}
      _POSIX_LOGIN_NAME_MAX = 9;
     { Maximum clock resolution in nanoseconds.}
      _POSIX_CLOCKRES_MIN = 20000000;
     { The kernel sources contain a file with all the needed information.}
      NR_OPEN = 1024;
      NGROUPS_MAX = 32; { supplemental group IDs are available}
      ARG_MAX  = 131072; { # bytes of args + environ for exec()}
      CHILD_MAX = 999; { no limit}
      OPEN_MAX = 256; { # open files a process may have}
      LINK_MAX = 127; { # links a file may have}
      MAX_CANON = 255; { size of the canonical input queue}
      MAX_INPUT = 255; { size of the type-ahead buffer}
      NAME_MAX = 255; { # chars in a file name}
      PATH_MAX = 4096; { # chars in a path name}
      PIPE_BUF = 4096; { # bytes in atomic write to a pipe}
      RTSIG_MAX = 32;
     { The number of data keys per process.}
      _POSIX_THREAD_KEYS_MAX = 128;
     { This is the value this implementation supports.}
      PTHREAD_KEYS_MAX = 1024;
     { Controlling the iterations of destructors for thread-specific data.}
      _POSIX_THREAD_DESTRUCTOR_ITERATIONS = 4;
     { Number of iterations this implementation does.}
      PTHREAD_DESTRUCTOR_ITERATIONS = _POSIX_THREAD_DESTRUCTOR_ITERATIONS;
     { The number of threads per process.}
      _POSIX_THREAD_THREADS_MAX = 64;
     { This is the value this implementation supports.}
      PTHREAD_THREADS_MAX = 1024;
     { Maximum amount by which a process can descrease its asynchronous I/O priority level.}
      AIO_PRIO_DELTA_MAX = 20;
     { Minimum size for a thread.  We are free to choose a reasonable value.}
     {$IfDef Arm64}
      PTHREAD_STACK_MIN = 131584;
     {$Else}
      PTHREAD_STACK_MIN = 16384;
     {$EndIf}
     { Maximum number of POSIX timers available.}
      TIMER_MAX = 256;
     { Maximum size of the stack}
      SSIZE_MAX = INT_MAX;
     { $EndIf}
     { $IfDef __Use_POSIX2}
     { The maximum `ibase' and `obase' values allowed by the `bc' utility.}
      _POSIX2_BC_BASE_MAX = 99;
     { The maximum number of elements allowed in an array by the `bc' utility.}
      _POSIX2_BC_DIM_MAX = 2048;
     { The maximum `scale' value allowed by the `bc' utility.}
      _POSIX2_BC_SCALE_MAX = 99;
     { The maximum length of a string constant accepted by the `bc' utility.}
      _POSIX2_BC_STRING_MAX = 1000;
     { The maximum number of weights that can be assigned to an entry of
       the LC_COLLATE `order' keyword in the locale definition file.}
      _POSIX2_COLL_WEIGHTS_MAX = 2;
     { The maximum number of expressions that can be nested within parentheses by the `expr' utility.}
      _POSIX2_EXPR_NEST_MAX = 32;
     { The maximum length, in bytes, of an input line.}
      _POSIX2_LINE_MAX = 2048;
     { The maximum number of repeated occurrences of a regular expression permitted when using the interval notation `\(M,N\)'.}
      _POSIX2_RE_DUP_MAX = 255;
     { The maximum number of bytes in a character class name.  We have no fixed limit, 2048 is a high number.}
      _POSIX2_CHARCLASS_NAME_MAX = 14;
     { These values are implementation-specific, and may vary within the implementation.  Their precise values can be obtained from sysconf.}
      BC_BASE_MAX = _POSIX2_BC_BASE_MAX;
      BC_DIM_MAX = _POSIX2_BC_DIM_MAX;
      BC_SCALE_MAX = _POSIX2_BC_SCALE_MAX;
      BC_STRING_MAX = _POSIX2_BC_STRING_MAX;
      COLL_WEIGHTS_MAX = 255;
      EXPR_NEST_MAX = _POSIX2_EXPR_NEST_MAX;
      LINE_MAX = _POSIX2_LINE_MAX;
      CHARCLASS_NAME_MAX = 2048;
     { This value is defined like this in regex.h.}
      RE_DUP_MAX = $7fff;
     { $EndIf}
     { $IfDef __Use_XOpen}
      L_tmpnam = 20;
      TMP_MAX = 238328;
      FILENAME_MAX = 4096;
      L_ctermid = 9;
      L_cuserid = 9;
      FOPEN_MAX = 16;
      IOV_MAX = 1024;
     { Maximum number of `iovec' structures that one process has available for use with `readv' or writev'.}
      _XOPEN_IOV_MAX = _POSIX_UIO_MAXIOV;
     { Maximum value of `digit' in calls to the `printf' and `scanf' functions.  We have no limit, so return a reasonable value.}
      NL_ARGMAX = _POSIX_ARG_MAX;
     { Maximum number of bytes in a `LANG' name.  We have no limit.}
      NL_LANGMAX = _POSIX2_LINE_MAX;
     { Maximum message number.  We have no limit.}
      NL_MSGMAX = INT_MAX;
     { Maximum number of bytes in N-to-1 collation mapping.  We have no limit.}
      NL_NMAX = INT_MAX;
     { Maximum set number.  We have no limit.}
      NL_SETMAX = INT_MAX;
     { Maximum number of bytes in a message.  We have no limit.}
      NL_TEXTMAX = INT_MAX;
     { Default process priority.}
      NZERO = 20;
     { Number of bits in a word of type `int'.}
      Word_Bit = 32;
     { Number of bits in a word of type `long int'.}
      Long_Bit = 32;
     { $EndIf}

{-----------------}
{ bits/initspin.h }
{-----------------}

    Const
      __LT_SpinLock_Init = 0;
     { Macros for lock initializers, using the above definition.}
     {$Define __LOCK_INITIALIZER 0, __LT_SPINLOCK_INIT }
     {$Define __ALT_LOCK_INITIALIZER 0, __LT_SPINLOCK_INIT }
     {$Define __ATOMIC_INITIALIZER 0, __LT_SPINLOCK_INIT }

{-----------}
{ pthread.h }
{-----------}

{ Initializers.}
(* I don't understand this mess

#define PTHREAD_MUTEX_INITIALIZER \
  {0, 0, 0, PTHREAD_MUTEX_TIMED_NP, __LOCK_INITIALIZER}
#ifdef __USE_GNU
# define PTHREAD_RECURSIVE_MUTEX_INITIALIZER_NP \
  {0, 0, 0, PTHREAD_MUTEX_RECURSIVE_NP, __LOCK_INITIALIZER}
# define PTHREAD_ERRORCHECK_MUTEX_INITIALIZER_NP \
  {0, 0, 0, PTHREAD_MUTEX_ERRORCHECK_NP, __LOCK_INITIALIZER}
# define PTHREAD_ADAPTIVE_MUTEX_INITIALIZER_NP \
  {0, 0, 0, PTHREAD_MUTEX_ADAPTIVE_NP, __LOCK_INITIALIZER}
#endif

#define PTHREAD_COND_INITIALIZER {__LOCK_INITIALIZER, 0}

#ifdef __USE_UNIX98
# define PTHREAD_RWLOCK_INITIALIZER \
  { __LOCK_INITIALIZER, 0, NULL, NULL, NULL,                                  \
    PTHREAD_RWLOCK_DEFAULT_NP, PTHREAD_PROCESS_PRIVATE}
#endif
#ifdef __USE_GNU
# define PTHREAD_RWLOCK_WRITER_NONRECURSIVE_INITIALIZER_NP \
  { __LOCK_INITIALIZER, 0, NULL, NULL, NULL,                                  \
    PTHREAD_RWLOCK_PREFER_WRITER_NONRECURSIVE_NP, PTHREAD_PROCESS_PRIVATE}
#endif

*)

    Const
     { Values for attributes.}
      PThread_Create_Joinable = 0;
      PThread_Create_Detached = 1;

      PThread_Inherit_Sched = 0;
      PThread_Explicit_Sched = 1;

      PThread_Scope_System = 0;
      PThread_Scope_Process = 1;

      Pthread_Mutex_Timed_Np = 0;
      PThread_Mutex_Recursive_Np = 1;
      PThread_Mutex_ErrorCheck_Np = 2;
      PThread_Mutex_Adaptive_Np = 3;
     {$IfDef USE_UNIX98}
      PThread_Mutex_Normal = PThread_Mutex_Timed_Np;
      PThread_Mutex_Recursive = PThread_Mutex_Recursive_Np;
      PThread_Mutex_ErrorCheck = PThread_Mutex_ErrorCheck_Np;
      PThread_Mutex_Default = PThread_Mutex_Normal;
     {$EndIf}
     {$IfDef USE_GNU}
      PThread_Mutex_Fast_Np = PThread_Mutex_Adaptive_Np;
     {$EndIf}

      PThread_Process_Private = 0;
      PThread_Process_Shared = 1;
     {$IfDef Use_Unix98}
      PThread_RWLock_Prefer_Reader_Np = 0;
      PThread_RWLock_Prefer_Writer_Np = 1;
      PThread_RWLock_Prefer_Writer_NoRecursive_Np = 2;
      PThread_RWLock_Default_Np = PThread_RWLock_Prefer_Writer_Np;
     {$EndIf}
      PThread_Once_Init = 0;
     {$IfDef Use_XOPen2k}
      PThread_Barrier_Serial_Thread = -1;
     {$EndIf}
      PThread_Cancel_Enable = 0;
      PThread_Cancel_Disable = 1;

      PThread_Cancel_Deferred = 0;
      PThread_Cancel_Asynchronous = 1;

      PThread_Canceled: LongInt = -1;

    Type
      PThread_Handler_Type = Procedure;
      PThread_Attr_T_Pointer = ^Pthread_Attr_T;
      PThread_Procedure_Type = Procedure( Var Data );
     { Cleanup buffers}
      _PThread_CleanUp_Buffer_Pointer = ^_pthread_cleanup_buffer;
      _pthread_cleanup_buffer = packed Record {size is 16}
                                         __routine: Procedure( Var Data );
                                         __arg: Pointer;
                                         __canceltype: LongInt;
                                         __prev: _pthread_cleanup_buffer_Pointer;
                                       End;

{ Create a thread with given attributes ATTR (or default attributes if ATTR is NULL), and call function START_ROUTINE with given arguments ARG}

    Function PThread_Create( Var Thread: PThread_T; Attr: PThread_Attr_T_Pointer; Routine: Thread_Function; Arg: Pointer ): LongInt; Cdecl; {okay}

   { obtain the identifier of the current thread}
    Function PThread_Self: PThread_T; Cdecl; {okay}

   { Compare two thread identifiers}
    Function PThread_Equal( Thread1, Thread2: PThread_T ): LongInt; Cdecl;

   { Terminate calling thread}
    Procedure PThread_Exit( RetVal: Pointer ); Cdecl;

   { Make calling thread wait for termination of the thread TH.  The exit status of the thread is stored in *THREAD_RETURN, if
     THREAD_RETURN is not NULL.}
    Function PThread_Join( Th: PThread_T; Thread_Return: Pointer ): LongInt; Cdecl; {okay}

    { Indicate that the thread TH is never to be joined with PTHREAD_JOIN. The resources of TH will therefore be freed immediately
      when it terminates, instead of waiting for another thread to perform PTHREAD_JOIN on it.}
    Function PThread_Detach( Th: PThread_T ): LongInt; Cdecl;

{ Functions for handling attributes.}

   { Initialize thread attribute *ATTR with default attributes (detachstate is PTHREAD_JOINABLE, scheduling policy is SCHED_OTHER,
     no user-provided stack).}
    Function PThread_Attr_Init( Var Attr: PThread_Attr_T ): LongInt; Cdecl; {okay}

   { Destroy thread attribute *ATTR.}
    Function PThread_Attr_Destroy( Var Attr: PThread_Attr_T ): LongInt; Cdecl; {okay}

   { Set the `detachstate' attribute in *ATTR according to DETACHSTATE.}
    Function PThread_Attr_SetDetachState( Var Attr: PThread_Attr_T; DetachState: LongInt ): LongInt; Cdecl; {okay}

   { Return in *DETACHSTATE the `detachstate' attribute in *ATTR.}
    Function PThread_Attr_GetDetachState( Var Attr: PThread_Attr_T; Var DetachState: LongInt ): LongInt; Cdecl;

   { Set scheduling parameters (priority, etc) in *ATTR according to PARAM.}
    Function PThread_Attr_SetSchedParam( Var Attr: PThread_Attr_T; Const Param: Sched_Param ): LongInt; Cdecl;

   { Return in *PARAM the scheduling parameters of *ATTR.}
    Function PThread_Attr_GetSchedParam( Const Attr: PThread_Attr_T; Var Param: Sched_Param ): LongInt; Cdecl;

   { Set scheduling policy in *ATTR according to POLICY.}
    Function PThread_Attr_SetSchedPolicy( Var Attr: PThread_Attr_T; Policy: LongInt ): LongInt; Cdecl;

   { Return in *POLICY the scheduling policy of *ATTR.}
    Function PThread_Attr_GetSchedPolicy( Const Attr: PThread_Attr_T; Var Policy: LongInt ): LongInt; Cdecl;

   { Set scheduling inheritance mode in *ATTR according to INHERIT.}
    Function PThread_Attr_SetInheritSched( Var Attr: PThread_Attr_T; Inherit: LongInt ): LongInt; Cdecl;

   { Return in *INHERIT the scheduling inheritance mode of *ATTR.}
    Function PThread_Attr_GetInheritSched( Const Attr: PThread_Attr_T; Var Inherit: LongInt ): LongInt; Cdecl;

   { Set scheduling contention scope in *ATTR according to SCOPE.}
    Function PThread_Attr_SetScope( Var Attr: PThread_Attr_T; Scope: LongInt ): LongInt; Cdecl;

   { Return in *SCOPE the scheduling contention scope of *ATTR.}
    Function PThread_Attr_GetScope( Const Attr: PThread_Attr_T; Var Scope: LongInt ): LongInt; Cdecl;

  {$IfDef Use_Unix98}

   { Set the size of the guard area at the bottom of the thread.}
    Function PThread_Attr_SetGuardSize( Var Attr: PThread_Attr_T; GuardSize: Size_T ): LongInt; Cdecl;

   { Get the size of the guard area at the bottom of the thread.}
    Function PThread_Attr_GetGuardSize( Const Attr: PThread_Attr_T; Var GuardSize: Size_T ): LongInt; Cdecl;

  {$EndIf}

  {$IfDef Obsolete}

   { Set the starting address of the stack of the thread to be created.  Depending on whether the stack grows up or down
     the value must either be higher or lower than all the address in the memory block.  The minimal size of the block
     must be PTHREAD_STACK_SIZE.}
    Function PThread_Attr_SetStackAddr( Var Attr: PThread_Attr_T; StackAddr: Pointer ): LongInt; Cdecl;

   { Return the previously set address for the stack.}
    Function PThread_Attr_GetStackAddr( Const Attr: PThread_Attr_T; Var StackAddr: Pointer ): LongInt; Cdecl;

  {$EndIf}

  {$IfDef Use_XOpen2K}

   { The following two interfaces are intended to replace the last two.  They require setting the address as well as the
     size since only setting the address will make the implementation on some architectures impossible.}
    Function PThread_Attr_SetStack( Var Attr: PThread_Attr_T; StackAddr: Pointer; StackSize: Size_T ): LongInt; Cdecl;

   { Return the previously set address for the stack.}
    Function Pthread_Attr_GetStack( Const Attr: PThread_Attr_T; Var StackAddr: Pointer; Var StackSize: Size_T ): LongInt; Cdecl;

  {$EndIf}

   { Add information about the minimum stack size needed for the thread to be started.  This size must never be less
     than PTHREAD_STACK_SIZE and must also not exceed the system limits.}
    Function PThread_Attr_SetStackSize( Var Attr: PThread_Attr_T; StackSize: Size_T ): LongInt; Cdecl; {okay}

   { Return the currently used minimal stack size.}
    Function PThread_Attr_GetStackSize( Const Attr: PThread_Attr_T; Var StackSize: Size_T ): LongInt; Cdecl;

  {$IfDef Use_GNU}
   { Get thread attributes corresponding to the already running thread TH.}
    Function PThread_GetAttr_NP( Th: PThread_T; Var Attr: PThread_Attr_T ): LongInt; Cdecl;

  {$EndIf}

{ Functions for scheduling control.}

   { Set the scheduling parameters for TARGET_THREAD according to POLICY and *PARAM.}
    Function PThread_SetSchedParam( Target_Thread: PThread_T; Policy: LongInt; Const Param: Sched_Param ): LongInt; Cdecl; {okay}

   { Return in *POLICY and *PARAM the scheduling parameters for TARGET_THREAD.}
    Function PThread_GetSchedParam( Target_Thread: PThread_T; Var Policy: LongInt; Var Param: Sched_Param ): LongInt; Cdecl;

  {$IfDef Use_Unix98}

   { Determine level of concurrency.}
    Function PThread_GetConcurrency: LongInt; Cdecl;

   { Set new concurrency level to LEVEL.}
    Function PThread_SetConcurrency( Level: LongInt ): LongInt; Cdecl;

  {$EndIf}
  {$IfDef Use_GNU}

   { Yield the processor to another thread or process. This function is similar to the POSIX `sched_yield' function but
     might be differently implemented in the case of a m-on-n thread implementation.}
    Function PThread_Yield: LongInt; Cdecl;

  {$EndIf}

{ Functions for mutex handling.}

   { Initialize MUTEX using attributes in *MUTEX_ATTR, or use the default values if later is NULL.}
    Function PThread_Mutex_Init( Var Mutex: PThread_Mutex_T; Const Mutex_Attr: PThread_MutexAttr_T ): LongInt; Cdecl;

   { Destroy MUTEX.}
    Function PThread_Mutex_Destroy( Var Mutex: PThread_Mutex_T ): LongInt; Cdecl;

   { Try to lock MUTEX.}
    Function PThread_Mutex_TryLock( Var Mutex: PThread_Mutex_T ): LongInt; Cdecl;

   { Wait until lock for MUTEX becomes available and lock it.}
    Function PThread_Mutex_Lock( Var Mutex: PThread_Mutex_T ): LongInt; Cdecl;

  {$IfDef USE_XOpen2K}

   { Wait until lock becomes available, or specified time passes.}
    Function PThread_Mutex_TimedLock( Var Mutex: PThread_Mutex_T; Const AbsTime: TimeSpec ): LongInt; Cdecl;

  {$EndIf}

   { Unlock MUTEX.}
    Function PThread_Mutex_Unlock( Var Mutex: PThread_Mutex_T ): LongInt; Cdecl;

{ Functions for handling mutex attributes.}

   { Initialize mutex attribute object ATTR with default attributes (kind is PTHREAD_MUTEX_TIMED_NP).}
    Function PThread_MutexAttr_Init( Var Attr: PThread_MutexAttr_T ): LongInt; Cdecl;

   { Destroy mutex attribute object ATTR.}
    Function PThread_MutexAttr_Destroy( Var Attr: PThread_MutexAttr_T ): LongInt; Cdecl;

   { Get the process-shared flag of the mutex attribute ATTR.}
    Function PThread_MutexAttr_GetPShared( Const Attr: PThread_MutexAttr_T; Var PShared: LongInt ): LongInt; Cdecl;

   { Set the process-shared flag of the mutex attribute ATTR.}
    Function PThread_MutexAttr_SetPShared( Var Attr: PThread_MutexAttr_T; PShared: LongInt ): LongInt; Cdecl;

  {$IfDef Use_Unix98}

   { Set the mutex kind attribute in *ATTR to KIND (either PTHREAD_MUTEX_NORMAL, PTHREAD_MUTEX_RECURSIVE,
     PTHREAD_MUTEX_ERRORCHECK, or PTHREAD_MUTEX_DEFAULT).}
    Function PThread_MutexAttr_SetType( Var Attr: PThread_MutexAttr_T; Kind: LongInt ): LongInt; Cdecl;

   { Return in *KIND the mutex kind attribute in *ATTR.}
    Function PThread_MutexAttr_GetType( Const Attr: PThread_MutexAttr_T; Var Kind: LongInt ): LongInt; Cdecl;

  {$EndIf}

{ Functions for handling conditional variables.}

   { Initialize condition variable COND using attributes ATTR, or use the default values if later is NULL.}
    Function PThread_Cond_Init( Var Cond: PThread_Cond_T; Const Cond_Attr: PThread_CondAttr_T ): LongInt; Cdecl;

   { Destroy condition variable COND.}
    Function PThread_Cond_Destroy( Var Cond: PThread_Cond_T ): LongInt; Cdecl;

   { Wake up one thread waiting for condition variable COND.}
    Function PThread_Cond_Signal( Var Cond: PThread_Cond_T ): LongInt; Cdecl;

   { Wake up all threads waiting for condition variables COND.}
    Function PThread_Cond_BroadCast( Var Cond: PThread_Cond_T ): LongInt; Cdecl;

   { Wait for condition variable COND to be signaled or broadcast. MUTEX is assumed to be locked before.}
    Function PThread_Cond_Wait( Var Cond: PThread_Cond_T; Var Mutex: PThread_Mutex_T ): LongInt; Cdecl;

   { Wait for condition variable COND to be signaled or broadcast until ABSTIME.  MUTEX is assumed to be locked before.
     ABSTIME is an absolute time specification; zero is the beginning of the epoch (00:00:00 GMT, January 1, 1970).}
    Function PThread_Cond_TimedWait( Var Cond: PThread_Cond_T; Var Mutex: PThread_Mutex_T; Const AbsTime: TimeSpec ): LongInt; Cdecl;

{ Functions for handling condition variable attributes.}

   { Initialize condition variable attribute ATTR.}
    Function PThread_CondAttr_Init( Var Attr: PThread_CondAttr_T ): LongInt; Cdecl;

   { Destroy condition variable attribute ATTR.}
    Function PThread_CondAttr_Destroy( Var Attr: PThread_CondAttr_T ): LongInt; Cdecl;

   { Get the process-shared flag of the condition variable attribute ATTR.}
    Function PThread_CondAttr_GetPShared( Const Attr: PThread_CondAttr_T; Var PShared: LongInt ): LongInt; Cdecl;

   { Set the process-shared flag of the condition variable attribute ATTR.}
    Function PThread_CondAttr_SetPShared( Var Attr: PThread_CondAttr_T; PShared: LongInt ): LongInt; Cdecl;

  {$IfDef Use_Unix98}

{ Functions for handling read-write locks.}

    { Initialize read-write lock RWLOCK using attributes ATTR, or use the default values if later is NULL.}
    {extern int pthread_rwlock_init (pthread_rwlock_t *__restrict __rwlock,
                                    __const pthread_rwlockattr_t *__restrict
                                    __attr) __THROW;}

    { Destroy read-write lock RWLOCK.}
    { extern int pthread_rwlock_destroy (pthread_rwlock_t *__rwlock) __THROW;}

    { Acquire read lock for RWLOCK.}
    { extern int pthread_rwlock_rdlock (pthread_rwlock_t *__rwlock) __THROW;}

    { Try to acquire read lock for RWLOCK.}
    { extern int pthread_rwlock_tryrdlock (pthread_rwlock_t *__rwlock) __THROW;}

  {$IfDef Use_XOpen2K}

    { Try to acquire read lock for RWLOCK or return after specfied time.}
    { extern int pthread_rwlock_timedrdlock (pthread_rwlock_t *__restrict __rwlock,
                                           __const struct timespec *__restrict
                                           __abstime) __THROW;}

  {$EndIf} {Use_XOpen2K}

    { Acquire write lock for RWLOCK.}
    { extern int pthread_rwlock_wrlock (pthread_rwlock_t *__rwlock) __THROW;}

    { Try to acquire write lock for RWLOCK.}
    { extern int pthread_rwlock_trywrlock (pthread_rwlock_t *__rwlock) __THROW;}

  {$IfDef Use_XOpen2K}

    { Try to acquire write lock for RWLOCK or return after specfied time.}
    {extern int pthread_rwlock_timedwrlock (pthread_rwlock_t *__restrict __rwlock,
                                           __const struct timespec *__restrict
                                           __abstime) __THROW;}

  {$EndIf} {UseXOpen2K}

    { Unlock RWLOCK.}
    {extern int pthread_rwlock_unlock (pthread_rwlock_t *__rwlock) __THROW;}


{ Functions for handling read-write lock attributes.}

    { Initialize attribute object ATTR with default values.}
    {extern int pthread_rwlockattr_init (pthread_rwlockattr_t *__attr) __THROW;}

    { Destroy attribute object ATTR.}
    {extern int pthread_rwlockattr_destroy (pthread_rwlockattr_t *__attr) __THROW;}

    { Return current setting of process-shared attribute of ATTR in PSHARED.}
    {extern int pthread_rwlockattr_getpshared (__const pthread_rwlockattr_t *
                                              __restrict __attr,
                                              int *__restrict __pshared) __THROW;}

    { Set process-shared attribute of ATTR to PSHARED.}
    {extern int pthread_rwlockattr_setpshared (pthread_rwlockattr_t *__attr,
                                              int __pshared) __THROW;}

    { Return current setting of reader/writer preference.}
    {extern int pthread_rwlockattr_getkind_np (__const pthread_rwlockattr_t *__attr,
                                              int *__pref) __THROW;}

    { Set reader/write preference.}
    {extern int pthread_rwlockattr_setkind_np (pthread_rwlockattr_t *__attr,
                                              int __pref) __THROW;}

  {$EndIf} {Use_Unix98}

  {$IfDef Use_XOpen2K}

{ The IEEE Std. 1003.1j-2000 introduces functions to implement spinlocks.}

    { Initialize the spinlock LOCK.  If PSHARED is nonzero the spinlock can be shared between different processes.}
    {extern int pthread_spin_init (pthread_spinlock_t *__lock, int __pshared)
         __THROW;}

    { Destroy the spinlock LOCK.}
    {extern int pthread_spin_destroy (pthread_spinlock_t *__lock) __THROW;}

    { Wait until spinlock LOCK is retrieved.}
    {extern int pthread_spin_lock (pthread_spinlock_t *__lock) __THROW;}

    { Try to lock spinlock LOCK.}
    {extern int pthread_spin_trylock (pthread_spinlock_t *__lock) __THROW;}

    { Release spinlock LOCK.}
    {extern int pthread_spin_unlock (pthread_spinlock_t *__lock) __THROW;}

{ Barriers are also a new feature in 1003.1j-2000.}

    {extern int pthread_barrier_init (pthread_barrier_t *__restrict __barrier,
                                     __const pthread_barrierattr_t *__restrict
                                     __attr, unsigned int __count) __THROW;}

    {extern int pthread_barrier_destroy (pthread_barrier_t *__barrier) __THROW;}

    {extern int pthread_barrierattr_init (pthread_barrierattr_t *__attr) __THROW;}

    {extern int pthread_barrierattr_destroy (pthread_barrierattr_t *__attr) __THROW;}

    {extern int pthread_barrierattr_getpshared (__const pthread_barrierattr_t *
                                               __restrict __attr,
                                               int *__restrict __pshared) __THROW;}

    {extern int pthread_barrierattr_setpshared (pthread_barrierattr_t *__attr,
                                               int __pshared) __THROW;}

    {extern int pthread_barrier_wait (pthread_barrier_t *__barrier) __THROW;}

  {$EndIf} {Use_XOpen2K}

{ Functions for handling thread-specific data.}

   { Create a key value identifying a location in the thread-specific data area.  Each thread maintains a distinct
     thread-specific data area.  DESTR_FUNCTION, if non-NULL, is called with the value associated to that key when
     the key is destroyed. DESTR_FUNCTION is not called if the value associated is NULL when the key is destroyed.}
    Function PThread_Key_Create( Var Key: PThread_Key_T; Destr_Function: PThread_Procedure_Type ): LongInt; Cdecl;

   { Destroy KEY.}
    Function PThread_Key_Delete( Key: PThread_Key_T ): LongInt; Cdecl;

   { Store POINTER in the thread-specific data slot identified by KEY.}
    Function PThread_SetSpecific( Key: PThread_Key_T; Const _Pointer: Pointer ): LongInt; Cdecl;

   { Return current value of the thread-specific data slot identified by KEY.}
    Function PThread_GetSpecific( Key: PThread_Key_T ): Pointer; Cdecl;

{ Functions for handling initialization.}

   { Guarantee that the initialization function INIT_ROUTINE will be called only once, even if pthread_once is executed several
     times with the same ONCE_CONTROL argument. ONCE_CONTROL must point to a static or extern variable initialized to PTHREAD_ONCE_INIT.}
    Function PThread_Once( Var Once_Control: PThread_Once_T; Init_Routine: PThread_Handler_Type ): LongInt; Cdecl;

{ Functions for handling cancellation.}

   { Set cancelability state of current thread to STATE, returning old state in *OLDSTATE if OLDSTATE is not NULL.}
    Function PThread_SetCancelState( State: LongInt; Var OldState: LongInt ): LongInt; Cdecl;

   { Set cancellation state of current thread to TYPE, returning the old type in *OLDTYPE if OLDTYPE is not NULL.}
    Function PThread_SetCancelType( _Type: LongInt; Var OldType: LongInt ): LongInt; Cdecl;

   { Cancel THREAD immediately or at the next possibility.}
    Function PThread_Cancel( Thread: PThread_T ): LongInt; CDecl; {okay}

   { Test for pending cancellation for the current thread and terminate the thread as per pthread_exit(PTHREAD_CANCELED)
     if it has been cancelled.}
    Procedure PThread_TestCancel; Cdecl;

   { Install a cleanup handler: ROUTINE will be called with arguments ARG when the thread is cancelled or calls pthread_exit.
     ROUTINE will also be called with arguments ARG when the matching pthread_cleanup_pop is executed with non-zero EXECUTE
     argument. pthread_cleanup_push and pthread_cleanup_pop are macros and must always be used in matching pairs at the same
     nesting level of braces.}

    Procedure PThread_Cleanup_Push( Routine: PThread_Procedure_Type; Arg: Pointer );

    Procedure Pthread_Cleanup_Pop( Execute: LongInt );

  {$IfDef Use_GNU}

# define pthread_cleanup_push_defer_np(routine,arg) \
  { struct _pthread_cleanup_buffer _buffer;                                   \
    _pthread_cleanup_push_defer (&_buffer, (routine), (arg));

extern void _pthread_cleanup_push_defer (struct _pthread_cleanup_buffer *__buffer,
                                         void ( *__routine) (void *),
                                         void *__arg) __THROW;

/* Remove a cleanup handler as pthread_cleanup_pop does, but also
   restores the cancellation type that was in effect when the matching
   pthread_cleanup_push_defer was called.  */

# define pthread_cleanup_pop_restore_np(execute) \
  _pthread_cleanup_pop_restore (&_buffer, (execute));}

extern void _pthread_cleanup_pop_restore (struct _pthread_cleanup_buffer *__buffer,
                                          int __execute) __THROW;

  {$EndIf} {Use_GNU}

  {$IfDef Use_XOpen2K}

   { Get ID of CPU-time clock for thread THREAD_ID.}
    Function PThread_GetCPUClockId( Thread_Id: PThread_T; Var Clock_ID: ClockID_T ): LongInt;

  {$EndIf} {Use_XOpen2K}

{ Functions for handling process creation and process execution.}

   {  Install handlers to be called when a new process is created with FORK.
      The PREPARE handler is called in the parent process just before performing
      FORK. The PARENT handler is called in the parent process just after FORK.
      The CHILD handler is called in the child process.  Each of the three
      handlers can be NULL, meaning that no handler needs to be called at that
      point.
      PTHREAD_ATFORK can be called several times, in which case the PREPARE
      handlers are called in LIFO order (last added with PTHREAD_ATFORK,
      first called before FORK), and the PARENT and CHILD handlers are called
      in FIFO (first added, first called).}
(*
    Function PThread_AtFork( Prepare, Parent, Child: PThread_Handler_Type ): LongInt; Cdecl;
*)
   {$IfDef Obsolete}
   { Terminate all threads in the program except the calling process. Should be called just before invoking one of the exec*() functions.}
    Procedure PThread_Kill_Other_Threads_Np; Cdecl;
   {$EndIf} {obselete}

{------------------}
{ bits/waitflags.h }
{------------------}

    Const
     { Bits in the third argument to `waitpid'.}
      WNoHang = 1; { Don't block waiting.}
      WUntraced = 2; { Report status of stopped children.}
      __WAll = $40000000; { Wait for any child.}
      __WClone = $80000000; { Wait for cloned process.}

{-----------------}
{ bits/resource.h }
{-----------------}

    Const
     { Kinds of resource limit.}
      RLimit_CPU = 0; { Per-process CPU limit, in seconds.}
      RLimit_FSize = 1; { Largest file that can be created, in bytes.}
      RLimit_Data = 2; { Maximum size of data segment, in bytes.}
      RLimit_Stack = 3; { Maximum size of stack segment, in bytes.}
      RLimit_Core = 4; { Largest core file that can be created, in bytes.}
      RLimit_RSS = 5; { Largest resident set size, in bytes.  This affects swapping; processes that are exceeding their
                        resident set size will be more likely to have physical memory taken from them.}
      RLimit_NProc = 6; { Number of processes.}
      RLimit_NoFile = 7; { Number of open files.}
      RLimit_OFile = 7;
      RLimit_MemLock = 8; { Locked-in-memory address space.}
      RLimit_AS = 9; { Address space limit.}
      RLimit_Locks = 10; { Maximum number of file locks.}
      RLimit_NLimits = 11;
      RLim_NLimits = 11;
     { Value to indicate that there is no limit.}
     {$IfNDef __Use_File_Offset64}
      RLim_Infinity = $ffffffff;
     {$Else}
      RLim_Infinity: Int64 = $ffffffffffffffff;
     {$EndIf}
     {$IfDef __Use_LargeFile64}
      RLim64_Infinity: Int64 = -1;
     {$EndIf}
     { We can represent all limits.}
      RLim_Saved_Max = RLim_Infinity;
      RLim_Saved_Cur = RLim_Infinity;
     { Whose usage statistics do you want?}
      RUsage_Self = 0; { The calling process.}
      RUsage_Children = -1; { All of its terminated child processes.}
      RUsage_Both = -2; { both.}
     { Priority limits.}
      Prio_Min = -20; { Minimum priority a process can have.}
      Prio_Max = 20; { Maximum priority a process can have.}
     { The type of the WHICH argument to `getpriority' and `setpriority', indicating what flavor of entity the WHO argument specifies.}
      PRIO_PROCESS = 0; { WHO is a process ID.}
      PRIO_PGRP = 1; { WHO is a process group ID.}
      PRIO_USER = 2; { WHO is a user ID.}

    Type
      __rlimit_resource = LongInt; {enum} {size is 4 bytes}
     { Type for resource quantity measurement.}
     {$IfNDef __Use_File_Offset64}
      rlim_t = __rlim_t;
     {$Else}
      rlim_t = __rlim64_t;
     {$EndIf}
     {$IfDef __Use_LargeFile64}
      rlim64_t = __rlim64_t;
     {$EndIf}
      RLimit = packed Record {current size is 8}
                        RLim_Cur, { the current soft limit}
                        RLim_Max: RLim_T; { the hard limit}
                      End;
     {$IfDef __Use_LargeFile64}
      RLimit64 = packed Record
                          RLim_Cur, { the current soft limit}
                          RLim_Max: RLim64_T; { the hard limit}
                        End;
     {$EndIf}
      __rusage_who = LongInt; {enum} {size is 4 bytes}
     { Structure which says how much of each resource has been used.}
      RUsage = packed Record { size in bytes is 72}
                        RU_UTime, { Total amount of user time used.}
                        RU_STime: TimeVal; { Total amount of system time used.}
                        RU_MaxRSS, { Maximum resident set size (in kilobytes).}
                        RU_IXRSS, { Amount of sharing of text segment memory with other processes (kilobyte-seconds).}
                        RU_IDRSS, { Amount of data segment memory used (kilobyte-seconds).}
                        RU_ISRSS, { Amount of stack memory used (kilobyte-seconds).}
                        RU_MinFlt, { Number of soft page faults (i.e. those serviced by reclaiming a page from the list of pages awaiting reallocation.}
                        RU_MajFlt, { Number of hard page faults (i.e. those that required I/O).}
                        RU_NSwap, { Number of times a process was swapped out of physical memory.}
                        RU_Inblock, { Number of input operations via the file system.  Note: This and `ru_oublock' do not include operations with the cache.}
                        RU_OuBlock, { Number of output operations via the file system.}
                        RU_MsgSnd, { Number of IPC messages sent.}
                        RU_MsgRcv, { Number of IPC messages received.}
                        RU_NSignals, { Number of signals delivered.}
                        RU_NVCSw, { Number of voluntary context switches, i.e. because the process gave up the process before it had to (usually to wait for some resource to be available).}
                        RU_NIvCSw: LongInt; { Number of involuntary context switches, i.e. a higher priority process became runnable or the current process used up its time slice.}
                      End;
      __priority_which = LongInt; {enum} {size is 4 bytes}

{----------------}
{ sys/resource.h }
{----------------}

   { The X/Open standard defines that all the functions below must use
     `int' as the type for the first argument.  When we are compiling with
     GNU extensions we change this slightly to provide better error checking.}
    Type
     {$IfDef __Use_GNU}
      __rlimit_resource_t = __rlimit_resource;
      __rusage_who_t = __rusage_who;
      __priority_which_t = __priority_which;
     {$Else}
      __rlimit_resource_t = LongInt;
      __rusage_who_t = LongInt;
      __priority_which_t = LongInt;
     {$EndIf}

{ Put the soft and hard limits for RESOURCE in *RLIMITS. Returns 0 if successful, -1 if not (and sets errno).}

   {$IfNDef __Use_File_Offset64}
    Function GetRLimit( Resource: __rlimit_resource_t; Var RLimits: RLimit ): LongInt; Cdecl;
   {$EndIf}

   {$IfDef __Use_LargeFile64}
    Function GetRLimit64( Resource: __rlimit_resource_t; Var RLimits: RLimit64 ): LongInt; Cdecl;
   {$EndIf}

   { Set the soft and hard limits for RESOURCE to *RLIMITS. Only the super-user can increase hard limits. Return 0 if successful, -1 if not (and sets errno).}
   {$IfNDef __Use_File_Offset64}
    Function SetRLimit( Resource: __rlimit_resource_t; Const RLimits: RLimit ): LongInt; Cdecl;
   {$EndIf}

   {$IfDef __Use_LargeFile64}
    Function SetRLimit64( Resource: __rlimit_resource_t; Const RLimits: RLimit64 ): LongInt; Cdecl;
   {$EndIf}

   { Return resource usage information on process indicated by WHO
     and put it in *USAGE.  Returns 0 for success, -1 for failure.}
    Function GetRUsage( Who: __rusage_who_t; Var Usage: RUsage ): LongInt; Cdecl;

   { Return the highest priority of any process specified by WHICH and WHO
     (see above); if WHO is zero, the current process, process group, or user
     (as specified by WHO) is used.  A lower priority number means higher
     priority.  Priorities range from PRIO_MIN to PRIO_MAX (above).}
    Function GetPriority( Which: __priority_which_t; Who: ID_T ): LongInt; Cdecl;

   { Set the priority of all processes specified by WHICH and WHO (see above)
     to PRIO.  Returns 0 on success, -1 on errors.}
    Function SetPriority( Which: __priority_which_t; Who: ID_T; Priority: LongInt ): LongInt; Cdecl;

{---------------}
{ bits/endian.h }
{---------------}

   {$IfDef Endian_Little}
    {$Define __Little_Endian}
    {$UnDef __Big_Endian}
    {$UnDef __PDP_Endian}
   {$Else}
    {$IfDef Endian_Big}
     {$Define __Big_Endian}
     {$UnDef __Little_Endian}
     {$UnDef __PDP_Endian}
    {$Else}
     {$Define __PDP_Endian}
     {$UnDef Big_Endian}
     {$UnDef Little_Endian}
    {$EndIf}
   {$EndIf}

{----------}
{ endian.h }
{----------}

   { Definitions for byte order, according to significance of bytes,
     from low addresses to high addresses.  The value is what you get by
     putting '4' in the most significant byte, '3' in the second most
     significant byte, '2' in the second least significant byte, and '1'
     in the least significant byte, and then writing down one digit for
     each byte, starting with the byte at the lowest address at the left,
     and proceeding to the byte with the highest address at the right.}
    Const
      Little_Endian = 1234;
      Big_Endian = 4321;
      PDP_Endian = 3412;

   { Some machines may need to use a different endianness for floating point values.}
   {$IfNDef __Float_Word_Order}
    {$Define __Float_Word_Order}
    {$IfDef __Little_Endian}
     {$Define __Float_Little_Endian}
     {$UnDef __Float_Big_Endian}
     {$UnDef __Float_PDP_Endian}
    {$Else}
     {$IfDef __Big_Endian}
      {$Define __Float_Big_Endian}
      {$UnDef __Float_Little_Endian}
      {$UnDef __Float_PDP_Endian}
     {$Else}
      {$Define __Float_PDP_Endian}
      {$UnDef __Float_Big_Endian}
      {$UnDef __Float_Little_Endian}
     {$EndIf}
    {$EndIf}
   {$EndIf}

   {$IfDef __LITTLE_ENDIAN}
    Const
      __LONG_LONG_PAIR(HI, LO) LO, HI
   {$Else}
   {$IfDef __BIG_ENDIAN}
    Const
      __LONG_LONG_PAIR(HI, LO) HI, LO
   {$EndIf} {big_Endian}
   {$EndIf} {Little_Endian}

{-------------------}
{ bits/waitstatus.h }
{-------------------}

    Const
      __WCoreFlag = $80;

   { If WIFEXITED(STATUS), the low-order 8 bits of the status.}
    Function __WExitStatus( Status: LongInt ): LongInt;

   { If WIFSIGNALED(STATUS), the terminating signal.}
    Function __WTermSig( Status: LongInt ): LongInt;

   { If WIFSTOPPED(STATUS), the signal that stopped the child.}
    Function __WStopSig( Status: LongInt ): LongInt;

   { Nonzero if STATUS indicates normal termination.}
    Function __WIfExited( Status: LongInt ): Boolean;

   { Nonzero if STATUS indicates termination by a signal.}
    Function __WIfSignaled( Status: LongInt ): Boolean;

   { Nonzero if STATUS indicates the child is stopped.}
    Function __WIfStopped( Status: LongInt ): Boolean;

   { Nonzero if STATUS indicates the child dumped core.}
    Function __WCoreDump( Status: LongInt ): LongInt;

   { Macros for constructing status values.}
    Function __W_ExitCode( Ret, Sig: LongInt ): LongInt;

    Function __W_StopCode( Sig: LongInt ): LongInt;

   {$IfDef __Use_BSD}
    Type
      Wait_Terminate_Type = packed Record {size is 4 bytes}
                                    {$IfDef __Little_Endian}
                                     __w_termSig: packed Array[ 1 .. 7 ] of Bit; {7} {terminating signal}
                                     __w_coredump: packed Array[ 1 .. 1 ] of Bit; {1} {set if dumped core}
                                     __w_retcode: Byte; {8} {return code if normal exit}
                                     extra: Word; {16}
                                    {$EndIf}
                                    {$IfDef __Big_Endian}
                                     extra: Word; {16}
                                     __w_retcode: Byte; {8}
                                     __w_coredump: packed Array[ 1 .. 1] of Bit; {1}
                                     __w_termsig: packed Array[ 1 .. 7 ] of Bit; {7}
                                    {$EndIf}
                                   End;
      Wait_Stopped_Type = packed Record {size is 4 bytes}
                                  {$IfDef __Little_Endian}
                                   __w_stopval, {W_Stopped if stopped}
                                   __w_stopsig: Byte; {Stopping signal}
                                   extra: Word;
                                  {$EndIf}
                                  {$IfDef __Big_Endian}
                                   extra: Word;
                                   __w_stopsig,
                                   __w_stopval: Byte;
                                  {$EndIf}
                                 End;
      Wait = Packed Record {size is 4 bytes}
                      Case Byte of
                        0: ( W_Status: LongInt );
                        1: ( __wait_terminate: Wait_Terminate_Type );
                        2: ( __wait_stopped: Wait_Stopped_Type );
                    End;

    {$Define w_termsig __wait_terminated.__w_termsig}
    {$Define w_coredump __wait_terminated.__w_coredump}
    {$Define w_retcode __wait_terminated.__w_retcode}
    {$Define w_stopsig __wait_stopped.__w_stopsig}
    {$Define w_stopval __wait_stopped.__w_stopval}
   {$EndIf}

{------------}
{ sys/wait.h }
{------------}

   {$IfDef __Use_BSD}

{ Lots of hair to allow traditional BSD use of `union wait' as well as POSIX.1 use of `int' for the status word.}

   {$IfDef __GNUC__}

#   define __WAIT_INT(status)                                                 \
  (__extension__ ( { union " __typeof(status) __in; int __i; " __u;           \
                    __u.__in = (status); __u.__i; } ))
   {$Else}

{#   define __WAIT_INT(status)  (*(int *) &(status))}

   {$EndIf} {__GNUC__}

   { This is the type of the argument to `wait'.  The funky union
     causes redeclarations with ether `int *' or `union wait *' to be
     allowed without complaint.  __WAIT_STATUS_DEFN is the type used in
     the actual function definitions.}
   {$IfNDef __GNUC__ or __GNUC__ < 2}

    Type
      __Wait_Status = Pointer;
      __Wait_Status_Defn = Pointer;

   {$EndIf} {__GNUC__}

   {$Else}

#  define __WAIT_INT(status)    (status)
#  define __WAIT_STATUS         int *
#  define __WAIT_STATUS_DEFN    int *

   {$EndIf} {__Use_BSD}

   { This will define all the `__W*' macros.}
    Type
      Status_Function_Type = Function( Status: LongInt ): LongInt;
      Status_Function_Type2 = Function( Value1, Value2: LongInt ): LongInt;
      Status_Function_Type3 = Function( Status: LongInt ): Boolean;

    Const
     {$IfDef VirtualPascal}
      WExitStatus: Status_Function_Type = __WExitStatus;
      WTermSig: Status_Function_Type = __WTermSig;
      WStopSig: Status_Function_Type = __WStopSig;
      WIfExited: Status_Function_Type3 = __WIfExited;
      WIfSignaled: Status_Function_Type3 = __WIfSignaled;
      WIfStopped: Status_Function_Type3 = __WIfStopped;
     {$IfDef __Use_BSD}
      WCoreFlag = __WCoreFlag;
      WCoreDump: Status_Function_Type = __WCoreDump;
      W_ExitCode: Status_Function_Type2 = __W_ExitCode;
      W_StopCode: Status_Function_Type = __W_StopCode;
     {$EndIf}
     {$Else}
      WExitStatus: Status_Function_Type = @__WExitStatus;
      WTermSig: Status_Function_Type = @__WTermSig;
      WStopSig: Status_Function_Type = @__WStopSig;
      WIfExited: Status_Function_Type3 = @__WIfExited;
      WIfSignaled: Status_Function_Type3 = @__WIfSignaled;
      WIfStopped: Status_Function_Type3 = @__WIfStopped;
     {$IfDef __Use_BSD}
      WCoreFlag = __WCoreFlag;
      WCoreDump: Status_Function_Type = @__WCoreDump;
      W_ExitCode: Status_Function_Type2 = @__W_ExitCode;
      W_StopCode: Status_Function_Type = @__W_StopCode;
     {$EndIf}
     {$EndIf} {VirtualPascal}

   { The following values are used by the `waitid' function.}
   {$IfDef __Use_SVid or defined __USE_XOPEN}
    Const
      P_All = 0; { Wait for any child.}
      P_PID = 1; { Wait for specified process.}
      P_PGID = 2; { Wait for members of process group.}
    Type
      IDType_T = LongInt; {enum}
   {$EndIf}

   { Wait for a child to die.  When one does, put its status in *STAT_LOC and return its process ID.  For errors, return (pid_t) -1.}
    Function _Wait( Stat_Loc: __Wait_Status ): __pid_t; Cdecl;

   {$IfDef __Use_BSD}
   { Special values for the PID argument to `waitpid' and `wait4'.}
    Const
      Wait_Any = -1; {any process}
      Wait_MyPGRP = 0; {any process in my process group}
   {$EndIf}

   {  Wait for a child matching PID to die.  If PID is greater than 0, match any process whose process ID is PID.
      If PID is (pid_t) -1, match any process.  If PID is (pid_t) 0, match any process with the same process group
      as the current process.  If PID is less than -1, match any process whose process group is the absolute value of PID.
      If the WNOHANG bit is set in OPTIONS, and that child is not already dead, return (pid_t) 0.  If successful, return
      PID and store the dead child's status in STAT_LOC.  Return (pid_t) -1 for errors.  If the WUNTRACED bit is set in OPTIONS,
      return status for stopped children; otherwise don't.}
    Function WaitPID( PID: __pid_t; Var Stat_Loc: LongInt; Options: LongInt ): __pid_T; Cdecl; {okay}

   {$IfDef __Use_SVid or defined __USE_XOPEN}
   { Wait for a childing matching IDTYPE and ID to change the status and place appropriate information in *INFOP.
     If IDTYPE is P_PID, match any process whose process ID is ID.  If IDTYPE is P_PGID, match any process whose process group
     is ID. If IDTYPE is P_ALL, match any process.  If the WNOHANG bit is set in OPTIONS, and that child is not already dead,
     clear *INFOP and return 0.  If successful, store exit code and status in *INFOP.}
    Function WaitID( IDType: IDType_T; Id: __id_t; Var InfoP: SigInfo_T; Options: LongInt ): LongInt; Cdecl;
   {$EndIf} {__Use_SVid}

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}
   { Wait for a child to exit.  When one does, put its status in *STAT_LOC and return its process ID.  For errors return (pid_t) -1.
     If USAGE is not nil, store information about the child's resource usage there.  If the WUNTRACED bit is set in OPTIONS, return
     status for stopped children; otherwise don't.}
    Function Wait3( Stat_Loc: __WAIT_STATUS; Options: LongInt; Var Usage: RUsage ): __pid_t; Cdecl;
   {$EndIf} {__Use_BSD}

   {$IfDef __Use_BSD}
   { PID is like waitpid.  Other args are like wait3.}
    Function Wait4( PID: __pid_t; Stat_Loc: __WAIT_STATUS; Options: LongInt; Var Usage: RUsage ): __pid_t; Cdecl;
   {$EndIf} {__Use_BSD}

{----------}
{ unistd.h }
{----------}

   { These may be used to determine what facilities are present at compile time. Their values can be obtained at run time from `sysconf'.}
    Const
     { POSIX Standard approved as ISO/IEC 9945-1 as of August, 1988 and extended by POSIX-1b (aka POSIX-4) and POSIX-1c (aka POSIX threads).}
      _POSIX_Version = 199506; {$Define _POSIX_Version 199506}

   { These are not #ifdef __USE_POSIX2 because they are in the theoretically application-owned namespace.}
    Const
     { POSIX Standard approved as ISO/IEC 9945-2 as of December, 1993.}
      _POSIX2_C_Version = 199209; {$Define _POSIX2_C_Version 199209}
     { The utilities on GNU systems also correspond to this version.}
      _POSIX2_Version = 199209; {$Define _POSIX2_Version 199209}
     { If defined, the implementation supports the C Language Bindings Option.}
      _POSIX2_C_Bind = 1; {$Define _POSIX2_C_Bind 1}
     { If defined, the implementation supports the C Language Development Utilities Option.}
      _POSIX2_C_Dev = 1; {$Define _POSIX2_C_DEV 1}
     { If defined, the implementation supports the Software Development Utilities Option.}
      _POSIX2_SW_Dev = 1; {$Define _POSIX2_SW_DEV 1}
     { If defined, the implementation supports the creation of locales with the localedef utility.}
      _POSIX2_LocaleDef = 1; {$Define _POSIX2_LOCALEDEF 1}
     { X/Open version number to which the library conforms.  It is selectable.}
     {$IfDef __Use_Unix98}
      _XOpen_Version = 500; {$Define _XOPEN_VERSION 500}
     {$Else}
      _XOpen_Version = 4; {$Define _XOPEN_VERSION 4}
     {$EndIf}
     { Commands and utilities from XPG4 are available.}
      _XOpen_XCU_Version = 4; {$Define _XOPEN_XCU_VERSION 4}
     { We are compatible with the old published standards as well.}
      _XOpen_XPG2 = 1; {$Define _XOPEN_XPG2 1}
      _XOpen_XPG3 = 1; {$Define _XOPEN_XPG3 1}
      _XOpen_XPG4 = 1; {$Define _XOPEN_XPG4 1}
     { The X/Open Unix extensions are available.}
      _XOpen_Unix = 1; {$Define _XOPEN_UNIX 1}
     { Encryption is present.}
      _XOpen_Crypt = 1; {$Define _XOPEN_CRYPT 1}
     { The enhanced internationalization capabilities according to XPG4.2 are present.}
      _XOpen_Enh_I18N = 1; {$Define _XOPEN_ENH_I18N 1}
     { The legacy interfaces are also available.}
      _XOpen_Legacy = 1; {$Define _XOPEN_LEGACY 1}

   { Get values of POSIX options:}

{#include <bits/posix_opt.h>}

   { Get the environment definitions from Unix98.}
   {$IfDef __Use_Unix98}
{# include <bits/environments.h>}
   {$EndIf}

    Const
     { Standard file descriptors.}
      StdIn_FileNo = 0; { Standard input.}
      StdOut_FileNo = 1; { Standard output.}
      StdErr_FileNo = 2; { Standard error output.}

{ All functions that are not declared anywhere else.}

{#include <bits/types.h>}

   {$IfDef __Use_XOpen}
   { The Single Unix specification says that some more types are available here.}
    Type
      GID_T = __gid_t;
      UID_T = __uid_t;
      Off_T = __off_t;
      useconds_t = __useconds_t;
      pid = __pid_t;
   {$EndIf}

   {$IfDef __USE_MISC || defined __USE_XOPEN_EXTENDED}
    Type
      intptr_t = __intptr_t;
   {$EndIf}

   {$IfDef __USE_BSD || defined __USE_XOPEN}
    type
      SockLen_t = __socklen_t;
   {$EndIf}

    Const
     { Values for the second argument to access. These may be OR'd together.}
      R_OK = 4; { Test for read permission.}
      W_OK = 2; { Test for write permission.}
      X_OK = 1; { Test for execute permission.}
      F_OK = 0; { Test for existence.}

   { Test for access to NAME using the real UID and real GID.}
    Function Access( Name: PChar; _Type: LongInt ): LongInt; Cdecl;

   {$IfDef __Use_GNU}
   { Test for access to NAME using the effective UID and GID (as normal file operations use).}
    Function EUIDAccess( Name: PChar; _Type: LongInt ): LongInt; Cdecl;
   {$EndIf} {__Use_GNU}


   { Values for the WHENCE argument to lseek.}
   {$IfNDef _STDIO_H}
    Const
      SEEK_SET = 0; { Seek from beginning of file.}
      SEEK_CUR = 1; { Seek from current position.}
      SEEK_END = 2; { Seek from end of file.}
   {$EndIf}

   {$IfDef __Use_BSD and not defined L_SET}
    Const
     { Old BSD names for the same constants; just for compatibility.}
      L_SET = SEEK_SET;
      L_INCR = SEEK_CUR;
      L_XTND = SEEK_END;
   {$EndIf}

   {  Move FD's file position to OFFSET bytes from the beginning of the file (if WHENCE is SEEK_SET),
      the current position (if WHENCE is SEEK_CUR), or the end of the file (if WHENCE is SEEK_END).
      Return the new file position.}
   {$IfNDef __Use_File_Offset64}
    Function LSeek( FD: LongInt; _Offset: __off_t; Whence: LongInt ): __off_t; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
     extern __off64_t __REDIRECT (lseek,
                             (int __fd, __off64_t __offset, int __whence)
                             __THROW,
                             lseek64);
   {$Else}
   {$Define lseek lseek64}
   {$EndIf} {__ReDirect}
   {$EndIf} {__UseFile_Offset64}
   {$IfDef __Use_LargeFile64}
    Function LSeek64( __Fd: LongInt; __Offset: __off64_t; Whence: LongInt ): __off64_t; Cdecl;
   {$EndIf}

   { Close the file descriptor FD.}
    Function FD_Close( _FD: LongInt ): LongInt; Cdecl;

   { Read NBYTES into BUF from FD.  Return the number read, -1 for errors or 0 for EOF.}
    Function FD_Read( _FD: LongInt; Var Buf; NBytes: Size_T ): ssize_t; Cdecl;

   { Write N bytes of BUF to FD.  Return the number written, or -1.}
    Function FD_Write( _FD: LongInt; Const Buf; NBytes: Size_T ): ssize_t; Cdecl;

   {$IfDef __Use_Unix98}
   {$IfNDef __Use_File_Offset64}
    Function PRead( _FD: LongInt; Var Buf; NBytes: Size_T; _Offset: __off_t ): ssize_t; Cdecl;

    Function PWrite( _FD: LongInt; Const Buf; NBytes: Size_T; _Offset: __off_t ): ssize_t; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
    extern ssize_t __REDIRECT (pread, (int __fd, void *__buf, size_t __nbytes,
                                   __off64_t __offset) __THROW, pread64);
    extern ssize_t __REDIRECT (pwrite, (int __fd, __const void *__buf,
                                    size_t __nbytes, __off64_t __offset)
                           __THROW, pwrite64);
   {$Else}
   {$Define pread pread64}
   {$Define pwrite pwrite64}
   {$EndIf} {--ReDirect}
   {$EndIf} {__Use_File_Offset64}

   {$IfDef __Use_LargeFile64}
   { Read NBYTES into BUF from FD at the given position OFFSET without changing the file pointer.  Return the number read, -1 for errors
     or 0 for EOF.}
    Function PRead64( _Fd: LongInt; Var Buf; NBytes: Size_T; _Offset: __off64_t ): ssize_t; Cdecl;

   { Write N bytes of BUF to FD at the given position OFFSET without changing the file pointer.  Return the number written, or -1.}
    Function PWrite64( _Fd: LongInt; Const Buf; NBytes: Size_T; _Offset: __off64_t ): ssize_t; Cdecl;
   {$EndIf} {__Use_LargeFile64}
   {$EndIf} {__Use_Unix98}

   { Create a one-way communication channel (pipe).  If successful, two file descriptors are stored in PIPEDES;
     bytes written on PIPEDES[1] can be read from PIPEDES[0]. Returns 0 if successful, -1 if not.}
    Type
      Integer2Array = packed Array[ 1 .. 2 ] of LongInt;

    Function Pipe( __PipeDes: Integer2Array ): LongInt; Cdecl;

   { Schedule an alarm.  In SECONDS seconds, the process will get a SIGALRM. If SECONDS is zero, any currently scheduled
     alarm will be cancelled. The function returns the number of seconds remaining until the last alarm scheduled would
     have signaled, or zero if there wasn't one. There is no return value to indicate an error, but you can set `errno'
     to 0 and check its value after calling `alarm', and this might tell you.  The signal may come late due to processor scheduling.}
    Function Alarm( Seconds: UnsignedInteger ): UnsignedInteger; Cdecl;

   { Make the process sleep for SECONDS seconds, or until a signal arrives
     and is not ignored.  The function returns the number of seconds less
     than SECONDS which it actually slept (thus zero if it slept the full time).
     If a signal handler does a `longjmp' or modifies the handling of the
     SIGALRM signal while inside `sleep' call, the handling of the SIGALRM
     signal afterwards is undefined.  There is no return value to indicate
     error, but if `sleep' returns SECONDS, it probably didn't work.}
    Function Sleep( Seconds: UnsignedInteger ): UnsignedInteger; Cdecl; {okay}

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

   { Set an alarm to go off (generating a SIGALRM signal) in VALUE microseconds.  If INTERVAL is nonzero, when the alarm goes off, the
     timer is reset to go off every INTERVAL microseconds thereafter. Returns the number of microseconds remaining before the alarm.}
    Function UAlarm( Value, Interval: __useconds_t ): __useconds_t; Cdecl;

   { Sleep USECONDS microseconds, or until a signal arrives that is not blocked or ignored.}
    Function USleep( USeconds: __useconds_t ): LongInt; Cdecl; {okay}

   {$EndIf} {__Use_BSD}

   { Suspend the process until a signal arrives. This always returns -1 and sets `errno' to EINTR.}
    Function Pause: LongInt; Cdecl;

   { Change the owner and group of FILE.}
    Function ChOwn( FileName: PChar; Owner: __uid_t; Group: __gid_t ): LongInt; Cdecl;

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

   { Change the owner and group of the file that FD is open on.}
    Function FChOwn( _Fd: LongInt; Owner: __uid_t; Group: __gid_t ):LongInt; Cdecl;

   { Change owner and group of FILE, if it is a symbolic link the ownership of the symbolic link is changed.}
    Function LChOwn( FileName: PChar; Owner: __uid_t; Group: __gid_t ): LongInt; Cdecl;

   {$EndIf} {__Use_BSD}

   { Change the process's working directory to PATH.}
    Function ChDir( Path: PChar ): LongInt; Cdecl;

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

   { Change the process's working directory to the one FD is open on.}
    Function FChDir( _Fd: LongInt ): LongInt; Cdecl;

   {$EndIf} {__Use_BSD}

   { Get the pathname of the current working directory, and put it in SIZE bytes of BUF.  Returns NULL if the
     directory couldn't be determined or SIZE was too small. If successful, returns BUF.  In GNU, if BUF is NULL,
     an array is allocated with `malloc'; the array is SIZE bytes long, unless SIZE == 0, in which case it is as
     big as necessary.}
    Function GetCWD( Buf: PChar; Size: Size_T ): PChar; Cdecl;

   {$IfDef __USE_GNU}
   { Return a malloc'd string containing the current directory name. If the environment variable `PWD' is set, and its value is correct,
     that value is used.}
    Function Get_Current_Dir_Name: PChar; Cdecl;
   {$EndIf}

   {$IfDef Obsolete}
   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Put the absolute pathname of the current working directory in BUF. If successful, return BUF.  If not, put an error message in
     BUF and return NULL.  BUF should be at least PATH_MAX bytes long.}
    Function GetWD( Buf: PChar ): PChar; Cdecl;
   {$EndIf}
   {$EndIf} {Obsolete}

   { Duplicate FD, returning a new file descriptor on the same file.}
    Function Dup( _Fd: LongInt ): LongInt; Cdecl;

   { Duplicate FD to FD2, closing FD2 and making it open on the same file.}
    Function Dup2( _Fd1, Fd2: LongInt ): LongInt; Cdecl;

   { NULL-terminated array of "NAME=VALUE" environment variables.}
    Var
     {$IfNDef VirtualPascal}
      __Environ: PChar; external 'c' name '__environ';
     {$Else}
      Temp4: Byte;
     {$EndIf}

     {$IfDef __Use_GNU}
     {$IfNDef VirtualPascal}
      Environ: PChar; external 'c' name 'environ';
     {$Else}
      Temp5: Byte;
     {$EndIf} {VirtualPascal}
     {$EndIf} {__Use_GNU}

   { Replace the current process, executing PATH with arguments ARGV and environment ENVP.  ARGV and ENVP are terminated by NULL pointers.}
    Function ExecVe( Path: PChar; Var ArgV, EnvP ): LongInt; Cdecl;

   {$IfDef __USE_GNU}
   { Execute the file FD refers to, overlaying the running program image. ARGV and ENVP are passed to the new program, as for `execve'.}
    Function FExecVe( _Fd: LongInt; Var ArgV, EnvP ): LongInt; Cdecl;
   {$EndIf}

   { Execute PATH with arguments ARGV and environment from `environ'.}
    Function ExecV( Path: PChar; Var ArgV ): LongInt; Cdecl;

   { Execute PATH with all arguments after PATH until a NULL pointer, and the argument after that for environment.}
   {extern int execle (__const char *__path, __const char *__arg, ...) __THROW;}

   { Execute PATH with all arguments after PATH until a NULL pointer and environment from `environ'.}
   {extern int execl (__const char *__path, __const char *__arg, ...) __THROW;}

   { Execute FILE, searching in the `PATH' environment variable if it contains no slashes, with arguments ARGV and environment from `environ'.}
   {extern int execvp (__const char *__file, char *__const __argv[]) __THROW;}

   { Execute FILE, searching in the `PATH' environment variable if it contains no slashes, with all arguments after FILE until a
     NULL pointer and environment from `environ'.}
   {extern int execlp (__const char *__file, __const char *__arg, ...) __THROW;}


   {$IfDef __USE_MISC or defined __USE_XOPEN}
   { Add INC to priority of the current process.}
    Function nice( Amount: LongInt ): LongInt; Cdecl;
   {$EndIf}

   { Terminate program execution with the low-order 8 bits of STATUS.}
    Procedure _exit( Status: LongInt ); Cdecl;

   { Get the `_PC_*' symbols for the NAME argument to `pathconf' and `fpathconf'; the `_SC_*' symbols for the NAME argument to `sysconf';
     and the `_CS_*' symbols for the NAME argument to `confstr'.}

{#include <bits/confname.h>}

   { Get file-specific configuration information about PATH.}
   {extern long int pathconf (__const char *__path, int __name) __THROW;}

   { Get file-specific configuration about descriptor FD.}
   {extern long int fpathconf (int __fd, int __name) __THROW;}

   { Get the value of the system variable NAME.}
   {extern long int sysconf (int __name) __THROW __attribute__ ((__const__));}

   {$IfDef __USE_POSIX2}
   { Get the value of the string-valued system variable NAME.}
   {extern size_t confstr (int __name, char *__buf, size_t __len) __THROW;}
   {$EndIf}

   { Get the process ID of the calling process.}
    Function Get_PID: __pid_t; Cdecl;

   { Get the process ID of the calling process's parent.}
    Function Get_PPID: __pid_t; Cdecl;

   { Get the process group ID of the calling process. This function is different on old BSD.}
   {$IfNDef __FAVOR_BSD}
    Function GetPGrp: __pid_t; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
   extern __pid_t __REDIRECT (getpgrp, (__pid_t __pid) __THROW, __getpgid);
   {$Else}
   {$Define getpgrp __getpgid}
   {$EndIf} {__ReDirect}
   {$EndIf} {__Flavor_BSD}

   { Get the process group ID of process PID.}
    Function __getpgid( PID: __pid_t ): __pid_t; Cdecl;

   {$IfDef __USE_XOPEN_EXTENDED}
    Function GetPGID( PID: __pid_t ): __pid_t; Cdecl;
   {$EndIf} {__Use_XOpen_Extended}

   { Set the process group ID of the process matching PID to PGID.  If PID is zero, the current process's process group ID is set.
     If PGID is zero, the process ID of the process is used.}
    Function SetPGID( PID, PGID: __pid_t ): LongInt; Cdecl;

  {$IfDef __USE_SVID or defined __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Both System V and BSD have `setpgrp' functions, but with different calling conventions.  The BSD function is the same as
     POSIX.1 `setpgid' (above).  The System V function takes no arguments and puts the calling process in its on group like
     `setpgid (0, 0)'.

     New programs should always use `setpgid' instead.

     The default in GNU is to provide the System V function.  The BSD
     function is available under -D_BSD_SOURCE.}
   {$IfDef __FAVOR_BSD}
   { Set the process group ID of the calling process to its own PID. This is exactly the same as `setpgid (0, 0)'.}
    extern int setpgrp (void) __THROW;
   {$Else}
   { Another name for `setpgid' (above).}
   {$IfDef __REDIRECT}
    extern int __REDIRECT (setpgrp, (__pid_t __pid, __pid_t __pgrp) __THROW, setpgid);
   {$Else}
    Function SetPGrp( PID, PGID: __pid_t ): LongInt; Cdecl;
   {$EndIf} {__ReDirect}
   {$EndIf} {__Favor_BSD}
   {$EndIf} {__Use_SVID}

   { Create a new session with the calling process as its leader.  The process group IDs of the session and the calling process
     are set to the process ID of the calling process, which is returned.}
    Function SetSID: __pid_t; Cdecl;

   {$IfDef __USE_XOPEN_EXTENDED}
   { Return the session ID of the given process.}
    Function GetSID( PID: __pid_t ): __pid_t; Cdecl;
   {$EndIf} {__Use_XOpen_Extended}

   { Get the real user ID of the calling process.}
    Function GetUID: __uid_t; Cdecl;

   { Get the effective user ID of the calling process.}
    Function GetEUID: __uid_t; Cdecl;

   { Get the real group ID of the calling process.}
    Function GetGID: __gid_t; Cdecl;

   { Get the effective group ID of the calling process.}
    Function GetEGID: __gid_t; Cdecl;

   { If SIZE is zero, return the number of supplementary groups the calling process is in.  Otherwise, fill in the group IDs
     of its supplementary groups in LIST and return the number written.}
    Function GetGroups( Size: LongInt; Var List: __gid_t ): LongInt; Cdecl;

   {$IfDef __USE_GNU}
   { Return nonzero iff the calling process is in group GID.}
    Function Group_Member( GID: __gid_t ): LongInt; Cdecl;
   {$EndIf} {__Use_GNU}

   { Set the user ID of the calling process to UID. If the calling process is the super-user, set the real
     and effective user IDs, and the saved set-user-ID to UID; if not, the effective user ID is set to UID.}
    Function SetUID( UID: __uid_t ): LongInt; Cdecl;

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}
   { Set the real user ID of the calling process to RUID, and the effective user ID of the calling process to EUID.}
    Function SetReUID( RUID, EUID: __uid_t ): LongInt; Cdecl;
   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}
   { Set the effective user ID of the calling process to UID.}
    Function SetEUID( UID: __uid_t ): LongInt; Cdecl;
   {$EndIf}

   { Set the group ID of the calling process to GID. If the calling process is the super-user, set the real
     and effective group IDs, and the saved set-group-ID to GID; if not, the effective group ID is set to GID.}
    Function SetGID( GID: __gid_t ): LongInt; Cdecl;

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Set the real group ID of the calling process to RGID, and the effective group ID of the calling process to EGID.}
    Function SetReGID( RGID, EGID: __gid_t ): LongInt; Cdecl;
   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}
   { Set the effective group ID of the calling process to GID.}
    Function SetEGID( GID: __gid_t ): LongInt; Cdecl;
   {$EndIf}

   { Clone the calling process, creating an exact copy. Return -1 for errors, 0 to the new process,
     and the process ID of the new process to the old process.}
    Function Fork: __pid_t; Cdecl;

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Clone the calling process, but without copying the whole address space.  The calling process is suspended until the new
     process exits or is replaced by a call to `execve'.  Return -1 for errors, 0 to the new process, and the process ID of
     the new process to the old process.}
    Function VFork: __pid_t; Cdecl;
   {$EndIf}

   { Return the pathname of the terminal FD is open on, or NULL on errors.  The returned storage is good only until the next
     call to this function.}
    Function TTyName( FD: LongInt ): PChar; Cdecl;

   { Store at most BUFLEN characters of the pathname of the terminal FD is open on in BUF.  Return 0 on success, otherwise an error number.}
    Function TTyName_R( Fd: LongInt; Buf: PChar; BufLen: Size_T ): LongInt; Cdecl;

   { Return 1 if FD is a valid descriptor associated with a terminal, zero if not.}
    Function IsAtty( Fd: LongInt ): LongInt; Cdecl;

   {$IfDef __USE_BSD or (defined __USE_XOPEN_EXTENDED && !defined __USE_UNIX98)}
   { Return the index into the active-logins file (utmp) for the controlling terminal.}
    Function TTySlot: LongInt; Cdecl;
   {$EndIf}

   { Make a link to FROM named TO.}
    Function Link( _From, _To: PChar ): LongInt; Cdecl;

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Make a symbolic link to FROM named TO.}
    Function SymLink( _From, _To: PChar ): LongInt; Cdecl;

   { Read the contents of the symbolic link PATH into no more than LEN bytes of BUF.  The contents are not null-terminated.
     Returns the number of characters read, or -1 for errors.}
    Function ReadLink( _Path: PChar; Buf: PChar; Length: Size_T ): LongInt; Cdecl;
   {$EndIf} {__Use_BSD}

   { Remove the link NAME.}
    Function UnLink( Name: PChar ): LongInt; Cdecl;

   { Remove the directory PATH.}
    Function RmDir( Path: PChar ): LongInt; Cdecl;

   { Return the foreground process group ID of FD.}
    Function TCGetPGrp( Fd: LongInt ): __pid_t; Cdecl;

   { Set the foreground process group ID of FD set PGRP_ID.}
    Function TCSetPGrp( Fd: LongInt; PGrp_ID: __pid_t ): LongInt; Cdecl;

   { Return the login name of the user.}
    Function GetLogin: PChar; Cdecl;

   {$IfDef __USE_REENTRANT or defined __USE_UNIX98}
   { Return at most NAME_LEN characters of the login name of the user in NAME. If it cannot be determined or some other error
     occurred, return the error code.  Otherwise return 0.}
    extern int getlogin_r (char *__name, size_t __name_len) __THROW;
   {$EndIf}

   {$IfDef Obsolete}
   {$IfDef __USE_BSD}
   { Set the login name returned by `getlogin'.}
    Function SetLogin( Name: PChar ): LongInt; Cdecl;
   {$EndIf} {__Use_BSD}
   {$EndIf} {Obsolete}

   {$IfDef __USE_POSIX2}
   { Get definitions and prototypes for functions to process the arguments in ARGV (ARGC of them, minus the program name) for
     options given in OPTS.}
   {$Define __need_getopt}
{# include <getopt.h>}
   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}
   { Put the name of the current host in no more than LEN bytes of NAME. The result is null-terminated if LEN is large enough for the full name and the terminator.}
    Function GetHostName( Name: PChar; Length: Size_T ): LongInt; Cdecl;
   {$EndIf} {__USe_BSD}


   {$IfDef __USE_BSD or (defined __USE_XOPEN and not defined __USE_UNIX98)}
   { Set the name of the current host to NAME, which is LEN bytes long. This call is restricted to the super-user.}
    Function SetHostName( Name: PChar; Length: Size_T ): LongInt; Cdecl;

   { Set the current machine's Internet number to ID. This call is restricted to the super-user.}
    Function SetHostId( Id: LongInt ): LongInt; Cdecl;

   { Get and set the NIS (aka YP) domain name, if any.  Called just like `gethostname' and `sethostname'.
     The NIS domain name is usually the empty string when not using NIS.}
    Function GetDomainName( Name: PChar; Length: Size_T ): LongInt; Cdecl;

    Function SetDomainName( Name: PChar; Length: Size_T ): LongInt; Cdecl;

   { Revoke access permissions to all processes currently communicating with the control terminal, and then send a SIGHUP
     signal to the process group of the control terminal.}
    Function VHangUp: LongInt; Cdecl;

   { Revoke the access of all descriptors currently open on FILE.}
   {$IfDef Obsolete}
    Function Revoke( _File: PChar ): LongInt; Cdecl;
   {$EndIf} {obsolete}

   { Enable statistical profiling, writing samples of the PC into at most SIZE bytes of SAMPLE_BUFFER; every processor clock
     tick while profiling is enabled, the system examines the user PC and increments SAMPLE_BUFFER[((PC - OFFSET) / 2) * SCALE / 65536].
     If SCALE is zero, disable profiling.  Returns zero on success, -1 on error.}
    Function Profil( Var Sample_Buffer: UnsignedShortInteger; _Size, _Offset: Size_T; _Scale: UnsignedInteger ): LongInt; Cdecl;

   { Turn accounting on if NAME is an existing file.  The system will then write a record for each process as it terminates, to this
     file.  If NAME is NULL, turn accounting off.  This call is restricted to the super-user.}
    Function Acct( Name: PChar ): LongInt; Cdecl;

   { Successive calls return the shells listed in `/etc/shells'.}
    Function GetUserShell: PChar; Cdecl;

    Procedure EndUserShell; CDecl; { Discard cached info.}

    Procedure SetUserShell; Cdecl; { Rewind and re-read the file.}

   { Put the program in the background, and dissociate from the controlling terminal.  If NOCHDIR is zero, do `chdir ("/")'.
     If NOCLOSE is zero, redirects stdin, stdout, and stderr to /dev/null.}
    Function Daemon( NoChDir, NoClose: LongInt ): LongInt; Cdecl;
   {$EndIf} {__Use_BSD}

   {$IfDef __USE_BSD or (defined __USE_XOPEN and not defined __USE_XOPEN2K)}
   { Make PATH be the root directory (the starting point for absolute paths). This call is restricted to the super-user.}
    Function ChRoot( Path: PChar ): LongInt; Cdecl;

   { Prompt with PROMPT and read a string from the terminal without echoing. Uses /dev/tty if possible; otherwise stderr and stdin.}
    Function GetPass( Prompt: PChar ): PChar; Cdecl;
   {$EndIf} {__Use_BSD}

   {$IfDef __USE_BSD or defined __USE_XOPEN}
   { Make all changes done to FD actually appear on disk.}
    Function FSync( Fd: LongInt ): LongInt; Cdecl;
   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}
   { Return the current machine's Internet number.}
    Function GetHostID: LongInt; Cdecl;

   { Make all changes done to all files actually appear on disk.}
    Procedure Sync; Cdecl;

   { Return the number of bytes in a page.  This is the system's page size, which is not necessarily the same as the hardware page size.}
    Function GetPageSize: LongInt; Cdecl;

   { Truncate FILE to LENGTH bytes.}
   {$IfNDef __USE_FILE_OFFSET64}
    Function Truncate( _File: PChar; Length: __off_t ): LongInt; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
    extern int __REDIRECT (truncate,
                       (__const char *__file, __off64_t __length) __THROW,
                       truncate64);
   {$Else}
   {$Define truncate truncate64}
   {$EndIf} {__ReDirect}
   {$EndIf} {__Use_File_Offset64}

   {$IfDef __USE_LARGEFILE64}
    Function Truncate64( _File: PChar; Length: __off64_t ): LongInt; Cdecl;
   {$EndIf} {__Use_LargeFile64}

   { Truncate the file FD is open on to LENGTH bytes.}
   {$IfNDef __USE_FILE_OFFSET64}
    Function FTruncate( Fd: LongInt; Length: __off_t ): LongInt; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
    extern int __REDIRECT (ftruncate, (int __fd, __off64_t __length) __THROW,
                       ftruncate64);
   {$Else}
   {$Define ftruncate ftruncate64}
   {$EndIf} {__ReDirect}
   {$EndIf} {__Use_File_Offset64}
   {$IfDef __USE_LARGEFILE64}
    Function FTruncate64( Fd: LongInt; Length: __off64_t ): LongInt; Cdecl;
   {$EndIf} {__Use_LargeFile64}

   { Return the maximum number of file descriptors the current process could possibly have.}
    Function GetDTableSize: LongInt; Cdecl;

   {$EndIf} {__USE_File_Offset64}

   {$IfDef __USE_MISC or defined __USE_XOPEN_EXTENDED}
   { Set the end of accessible data space (aka "the break") to ADDR. Returns zero on success and -1 for errors (with errno set).}
    Function Brk( Addr: Pointer ): LongInt; Cdecl;
   { Increase or decrease the end of accessible data space by DELTA bytes.  If successful, returns the address the previous end
     of data space (i.e. the beginning of the new space, if DELTA > 0); returns (void *) -1 for errors (with errno set).}
    Function sBrk( Delta: intptr_t ): Pointer; Cdecl;
   {$EndIf} {__Use_Misc}


   {$IfDef __USE_MISC}
   { Invoke `system call' number SYSNO, passing it the remaining arguments.
     This is completely system-dependent, and not often useful.

     In Unix, `syscall' sets `errno' for all errors and most calls return -1 for errors; in many systems you cannot pass
     arguments or get return values for all system calls (`pipe', `fork', and `getppid' typically among them).

     In Mach, all system calls take normal arguments and always return an error code (zero for success).}

   {extern long int syscall (long int __sysno, ...) __THROW;}

   {$EndIf}

   {$IfNDef F_Lock}
   {$IfDef __USE_MISC or __USE_XOPEN_EXTENDED}
   { NOTE: These declarations also appear in <fcntl.h>; be sure to keep both files consistent.  Some systems have them there
     and some here, and some software depends on the macros being defined without including both.}

   { `lockf' is a simpler interface to the locking facilities of `fcntl'.  LEN is always relative to the current file position.
     The CMD argument is one of the following.}
    Const
      F_ULOCK = 0; { Unlock a previously locked region.}
      F_LOCK = 1; { Lock a region for exclusive use.}
      F_TLOCK = 2; { Test and lock a region for exclusive use.}
      F_TEST = 3; { Test a region for other processes locks.}

   {$IfNDef __USE_FILE_OFFSET64}
    Function LockF( FD, Cmd: LongInt; Length: __off_t ): LongInt; Cdecl;
   {$Else}
   {$IfDef __REDIRECT}
    extern int __REDIRECT (lockf, (int __fd, int __cmd, __off64_t __len) __THROW,
                       lockf64);
   {$Else}
   {$Define lockf lockf64}
   {$EndIf} {__ReDirect}
   {$EndIf} {__Use_File_Offset64}
   {$IfDef __USE_LARGEFILE64}
    Function LockF64( FD, CMD: LongInt; Length: __Off64_T ): LongInt; Cdecl;
   {$EndIf} {__Use_LargeFile64}
   {$EndIf} {__USE_MISC}
   {$EndIf} {F_Lock}

   {$IfDef __USE_GNU}
   { Evaluate EXPRESSION, and repeat as long as it returns -1 with `errno' set to EINTR.}
{
    Function Temp_Failure_Entry( Expression ): LongInt;
      Var
        Result: LongInt;
      Begin
        Repeat
          Result = Expression;
        Until ( Result <> -1 ) or ( ErrNo <> EIntr );
        Temp_Failure_Entry := Result;
      End;
}
   {$EndIf}

   {$IfDef __USE_POSIX199309 or __USE_UNIX98}
   { Synchronize at least the data part of a file with the underlying media.}
    extern int fdatasync (int __fildes) __THROW;
   {$EndIf}


   { XPG4.2 specifies that prototypes for the encryption functions must be defined here.}
   {$IfDef __USE_XOPEN}
   { Encrypt at most 8 characters from KEY using salt to perturb DES.}
    extern char *crypt (__const char *__key, __const char *__salt) __THROW;

   { Encrypt data in BLOCK in place if EDFLAG is zero; otherwise decrypt block in place.}
    extern void encrypt (char *__block, int __edflag) __THROW;


   { Swab pairs bytes in the first N bytes of the area pointed to by FROM and copy the result to TO.  The value of TO must not be in the
     range [FROM - N + 1, FROM - 1].  If N is odd the first byte in FROM is without partner.}
    extern void swab (__const void *__restrict __from, void *__restrict __to, ssize_t __n) __THROW;
   {$EndIf}


   { The Single Unix specification demands this prototype to be here. It is also found in <stdio.h>.}
   {$IfDef __USE_XOPEN}
   { Return the name of the controlling terminal.}
    extern char *ctermid (char *__s) __THROW;
   {$EndIf}

   {$IfDef __USE_POSIX199309}
   { This function is only available if the system has POSIX threads.}

   { Install handlers to be called when a new process is created with FORK.  The PREPARE handler is called in the parent process just
     before performing FORK. The PARENT handler is called in the parent process just after FORK.  The CHILD handler is called in the
     child process.  Each of the three handlers can be NULL, meaning that no handler needs to be called at that point. PTHREAD_ATFORK
     can be called several times, in which case the PREPARE handlers are called in LIFO order (last added with PTHREAD_ATFORK, first
     called before FORK), and the PARENT and CHILD handlers are called in FIFO (first added, first called).}
(*
    extern int pthread_atfork (void ( *__prepare) (void),
                               void ( *__parent) (void),
                               void ( *__child) (void)) __THROW;
*)
   {$EndIf}

{========}
{ extras }
{========}

    Const
      S_IFMT = $170000;
      S_IFSOCK = $140000;
      S_IFLNK = $120000;
      S_IFREG = $100000;
      S_IFBLK = $60000;
      S_IFDIR = $40000;
      S_IFCHR = $20000;
      S_IFIFO = $10000;

      S_ISVTX = $1000;

{new}
{------------}
{ sys/stat.h }
{------------}

    Type
      Long = LongInt;
      Stat = Packed Record
               st_dev: Dev_T;      { inode's device }
               st_ino: Ino_t;      { inode's number }
               st_mode: Mode_T;    { inode protection mode }
               st_nlink: NLink_T;  { number of hard links }
               st_uid: UId_T;      { user ID of the file's owner }
               st_gid: GId_T;      { group ID of the file's group }
               st_rdev: Dev_T;     { device type }
               st_size: Off_T;     { file size, in bytes }
               st_atime: Time_T;   { time of last access }
               st_spare1: Long;
               st_mtime: Time_T;   { time of last data modification }
               st_spare2: Long;
               st_ctime: Time_T;   { time of last file status change }
               st_spare3,
               st_blksize,         { optimal blocksize for I/O }
               st_blocks: Long;    { blocks allocated for file }
               st_flags,           { user defined flags for file }
               st_gen: U_Long;     { file generation number }
             End;

    Const
      S_ISUID = $4000;           { set user id on execution }
      S_ISGID = $2000;           { set group id on exec }
     {$IfDef _POSIX_SOURCE}
      S_ISTXT = $1000;           { sticky bit }
     {$EndIf}

      S_IRWXU = $700;            { RWX mask for owner }
      S_IRUSR = $400;            { R for owner }
      S_IWUSR = $200;            { W for owner }
      S_IXUSR = $100;            { X for owner }

     {$IfNDef _POSIX_SOURCE}
      S_IREAD = S_IRUSR;
      S_IWRITE = S_IWUSR;
      S_IEXEC = S_IXUSR;
     {$EndIf}

      S_IRWXG = $70;     { RWX mask for group }
      S_IRGRP = $40;     { R for group }
      S_IWGRP = $20;     { W for group }
      S_IXGRP = $10;     { X for group }

      S_IRWXO = $7;      { RWX mask for other }
      S_IROTH = $4;      { R for other }
      S_IWOTH = $2;      { W for other }
      S_IXOTH = $1;       { X for other }

     {$IfNDef _POSIX_SOURCE}
      S_IFMT =  $170000;  { type of file }
      S_IFIFO = $10000;   { named pipe (fifo) }
      S_IFCHR = $20000;   { character special }
      S_IFDIR = $40000;   { directory }
      S_IFBLK = $60000;   { block special }
      S_IFREG = $100000;  { regular }
      S_IFLNK = $120000;  { symbolic link }
      S_IFSOCK = $140000; { socket }

      S_ISVTX = $1000;    { save swapped text even after use }

      S_BLKSIZE = 512;    { block size used in the stat struct }

                           { 0666 }
      DEFFILEMODE = (S_IRUSR or S_IWUSR or S_IRGRP or S_IWGRP or S_IROTH or S_IWOTH );
     {$EndIf}

(*Untranslated

      S_ISDIR(m)      ((m & 0170000) == 0040000)      /* directory */
      S_ISCHR(m)      ((m & 0170000) == 0020000)      /* char special */
      S_ISBLK(m)      ((m & 0170000) == 0060000)      /* block special */
      S_ISREG(m)      ((m & 0170000) == 0100000)      /* regular file */
      S_ISFIFO(m)     ((m & 0170000) == 0010000)      /* fifo */
     {$IfNDef _POSIX_SOURCE}
      S_ISLNK(m)      ((m & 0170000) == 0120000)      /* symbolic link */
      S_ISSOCK(m)     ((m & 0170000) == 0140000)      /* socket */
     {$EndIf}

      {$IfNDef KERNEL}

{$Include <sys/cdefs.h> }

__BEGIN_DECLS

mode_t  umask __P((mode_t));
int     chmod __P((const char *, mode_t));
int     fstat __P((int, struct stat * ));
int     mkdir __P((const char *, mode_t));
int     mkfifo __P((const char *, mode_t));
int     stat __P((const char *, struct stat * ));
{$IfNDef _POSIX_SOURCE}
int     fchmod __P((int, mode_t));
int     lstat __P((const char *, struct stat * ));
{$EndIf} { not POSIX }
__END_DECLS

{$EndIf}

*)
{---------------------}
{ linux/posix_types.h }
{---------------------}

(* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note *)
{$Define _LINUX_POSIX_TYPES_H}

{#include <linux/stddef.h>}

(*
  This allows for 1024 file descriptors: if NR_OPEN is ever grown
  beyond that you'll have to change this too. But 1024 fd's seem to be
  enough even for such "real" unices like OSF/1, so hopefully this is
  one limit that doesn't have to be changed [again].

  Note that POSIX wants the FD_CLEAR(fd,fdsetp) defines to be in
  <sys/time.h> (and thus <linux/time.h>) - but this is a more logical
  place for them. Solved by having dummy defines in <sys/time.h>.
*)

(*
  This macro may have been defined in <gnu/types.h>. But we always
  use the one here.
*)

{$UnDef __FD_SETSIZE}
{$Define __FD_SETSIZE}

    Type
      __kernel_fd_set = Record
                          fds_bits: Array[ 0 .. ( __Fd_SetSize div ( 8 * SizeOf( LongInt ) ) ) ] of LongWord;
                        End;
(*
typedef struct {
        unsigned long fds_bits[__FD_SETSIZE / (8 * sizeof(long))];
} __kernel_fd_set;  *)

(* Type of a signal handler.  *)
      __kernel_sighandler_t = Procedure( Data: LongInt );
{ typedef void (*__kernel_sighandler_t)(int); }


(* Type of a SYSV IPC key.  *)
      __kernel_key_t = LongInt; {Int}
      __kernel_mqd_t = LongInt; {Int}

{#include <asm/posix_types.h> }


{-------------}
{ asm/types.h }
{-------------}

{---------------}
{ linux/types.h }
{---------------}

{$Define _LINUX_TYPES_H}

{$IfDef  __KERNEL__}
{#include <linux/config.h>}
{$EndIf}

    Type
      __kernel_dev_t = dev_t;
      __kernel_ino_t = ino_t;
      __kernel_mode_t = mode_t;
      __kernel_nlink_t = nlink_t;
      __kernel_off_t = off_t;
      __kernel_pid_t = pid_t;
      __kernel_daddr_t = daddr_t;

      __kernel_suseconds_t = suseconds_t;


{$IfNDef __KERNEL_STRICT_NAMES}

{$IfDef __KERNEL__}

    Type
      __kernel_uid32_t = uid_t;
      __kernel_gid32_t = gid_t;
      __kernel_uid16_t = uid16_t;
      __kernel_gid16_t = gid16_t;

{$IfDef CONFIG_UID16}

(* This is defined by include/asm-{arch}/posix_types.h *)
    Type
      __kernel_old_uid_t = old_uid_t;
      __kernel_old_gid_t = old_gid_t;

{$EndIf} { CONFIG_UID16 }

(* libc5 includes this file to define uid_t, thus uid_t can never change
 * when it is included by non-kernel code
 *)

{$Else}

    Type
      __kernel_uid_t = uid_t;
      __kernel_gid_t = gid_t;

{$EndIf} { __KERNEL__ }

{$IfDef __GNUC__ }
{$IfDef __STRICT_ANSI__}

    Type
      __kernel_loff_t = loff_t;

{$EndIf}
{$EndIf}

(*
 * The following typedefs are also protected by individual ifdefs for
 * historical reasons:
 *)

{$IfNDef _SIZE_T}
 {$Define _SIZE_T}

    Type
      __kernel_size_t = size_t;

{$EndIf}

{$IfNDef _SSIZE_T}
{$Define _SSIZE_T}

    Type
      __kernel_ssize_t = ssize_t;

{$EndIf}

{$IfNDef _PTRDIFF_T}
{$Define _PTRDIFF_T}

    Type
      __kernel_ptrdiff_t = ptrdiff_t;

{$EndIf}

{$IfNDef _TIME_T}
{$Define _TIME_T}

    Type
      __kernel_time_t = time_t;

{$EndIf}

{$IfNDef _CLOCK_T}
{$Define _CLOCK_T}

    Type
      __kernel_clock_t = clock_t;

{$EndIf}

{$IfNDef _CADDR_T}
{$Define _CADDR_T}

    Type
      __kernel_caddr_t = caddr_t;

{$EndIf}

(* bsd *)
typedef unsigned char           u_char;
typedef unsigned short          u_short;
typedef unsigned int            u_int;
typedef unsigned long           u_long;

(* sysv *)
typedef unsigned char           unchar;
typedef unsigned short          ushort;
typedef unsigned int            uint;
typedef unsigned long           ulong;

{$IfNDef __BIT_TYPES_DEFINED__}
{$Define __BIT_TYPES_DEFINED__}

typedef         __u8            u_int8_t;
typedef         __s8            int8_t;
typedef         __u16           u_int16_t;
typedef         __s16           int16_t;
typedef         __u32           u_int32_t;
typedef         __s32           int32_t;

{$EndIf} { !(__BIT_TYPES_DEFINED__) }

typedef         __u8            uint8_t;
typedef         __u16           uint16_t;
typedef         __u32           uint32_t;

#if defined(__GNUC__) && !defined(__STRICT_ANSI__)
typedef         __u64           uint64_t;
typedef         __u64           u_int64_t;
typedef         __s64           int64_t;
#endif

{$EndIf} { __KERNEL_STRICT_NAMES }

(*
 * Below are truly Linux-specific types that should never collide with
 * any application/library that wants linux/types.h.
 *)

(*
struct ustat {
        __kernel_daddr_t        f_tfree;
        __kernel_ino_t          f_tinode;
        char                    f_fname[6];
        char                    f_fpack[6];
}; *)

{------------}
{ io/fcntl.h }
{------------}

(* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note *)
    {$Define _ASM_GENERIC_FCNTL_H}

(*
  FMODE_EXEC is 0x20
  FMODE_NONOTIFY is 0x4000000
  These cannot be used by userspace O_* until internal and external open
  flags are split.
  -Eric Paris
*)

(*
  When introducing new O_* bits, please check its uniqueness in fcntl_init().
*)

    Const
      O_ACCMODE = $3;
      O_RDONLY = $0;
      O_WRONLY = $1;
      O_RDWR = $2;

      O_CREAT     = $100;   { not fcntl }
      O_EXCL      = $200;   { not fcntl }
      O_NOCTTY    = $400;  { not fcntl }
      O_TRUNC     = $1000;  { not fcntl }
      O_APPEND    = $2000;
      O_NONBLOCK  = $4000;
      O_DSYNC     = $10000; { used to be O_SYNC, see below }
      FASYNC      = $20000;  { fcntl, for BSD compatibility }
      O_DIRECT    = $40000; { direct disk access hint }
      O_LARGEFILE = $100000;

      O_DIRECTORY = $200000; { must be a directory }
      O_NOFOLLOW  = $400000; { don't follow links }
      O_NOATIME   = $1000000;
      O_CLOEXEC   = $2000000; { set close_on_exec }

(*
 Before Linux 2.6.33 only O_DSYNC semantics were implemented, but using
 the O_SYNC flag.  We continue to use the existing numerical value
 for O_DSYNC semantics now, but using the correct symbolic name for it.
 This new value is used to request true Posix O_SYNC semantics.  It is
 defined in this strange way to make sure applications compiled against
 new headers get at least O_DSYNC semantics on older kernels.

 This has the nice side-effect that we can simply test for O_DSYNC
 wherever we do not care if O_DSYNC or O_SYNC is used.

 Note: __O_SYNC must never be used directly.
*)

      __O_SYNC    = $4000000;
      O_SYNC      = ( __O_SYNC or O_DSYNC );

      O_PATH      = $10000000;
      __O_TMPFILE = $20000000;

(* a horrid kludge trying to make sure that this will fail on old kernels *)

      O_TMPFILE = ( __O_TMPFILE or O_DIRECTORY );
      O_TMPFILE_MASK = ( __O_TMPFILE or O_DIRECTORY or O_CREAT );

      O_NDELAY = O_NONBLOCK;


      F_DUPFD     = 0;  { dup }
      F_GETFD     = 1;  { get close_on_exec }
      F_SETFD     = 2;  { set/clear close_on_exec }
      F_GETFL     = 3;  { get file->f_flags }
      F_SETFL     = 4;  { set file->f_flags }
      F_GETLK     = 5;
      F_SETLK     = 6;
      F_SETLKW    = 7;
      F_SETOWN    = 8;  { for sockets. }
      F_GETOWN    = 9;  { for sockets. }
      F_SETSIG    = 10; { for sockets. }
      F_GETSIG    = 11; { for sockets. }
      F_GETLK64   = 12; { using 'struct flock64' }
      F_SETLK64   = 13;
      F_SETLKW64  = 14;
      F_SETOWN_EX = 15;
      F_GETOWN_EX = 16;
      F_GETOWNER_UIDS = 17;

(*
  Open File Description Locks

  Usually record locks held by a process are released on *any* close and are
  not inherited across a fork().

  These cmd values will set locks that conflict with process-associated
  record  locks, but are "owned" by the open file description, not the
  process. This means that they are inherited across fork() like BSD (flock)
  locks, and they are only released automatically when the last reference to
  the the open file against which they were acquired is put.
*)

      F_OFD_GETLK = 36;
      F_OFD_SETLK = 37;
      F_OFD_SETLKW = 38;

      F_OWNER_TID = 0;
      F_OWNER_PID = 1;
      F_OWNER_PGRP = 2;

    Type
      f_owner_ex = Record
                     Type_: LongInt;
                     PID: __kernel_pid_T;
                   End;

(*
struct f_owner_ex {
        int     type;
        __kernel_pid_t  pid;
};
*)

(* for F_[GET|SET]FL *)

    Const
      FD_CLOEXEC = 1; { actually anything with low bit set goes }

     { for posix fcntl() and lockf() }
      F_RDLCK = 0;
      F_WRLCK = 1;
      F_UNLCK = 2;

     { for old implementation of bsd flock () }
      F_EXLCK = 4; { or 3 }
      F_SHLCK = 8; { or 4 }

     { operations for bsd flock(), also used by the kernel implementation }
      LOCK_SH = 1;       { shared lock }
      LOCK_EX = 2;       { exclusive lock }
      LOCK_NB = 4;       { or'd with one of the above to prevent blocking }
      LOCK_UN = 8;       { remove lock }

      LOCK_MAND = 32;    { This is a mandatory flock ... }
      LOCK_READ = 64;    { which allows concurrent read operations }
      LOCK_WRITE = 128;  { which allows concurrent write operations }
      LOCK_RW = 192;     { which allows concurrent read & write ops }

      F_LINUX_SPECIFIC_BASE = 1024;

{$IfNDef HAVE_ARCH_STRUCT_FLOCK}
{$IfNDef __ARCH_FLOCK_PAD}
{$Define __ARCH_FLOCK_PAD}
{$EndIf}

    Type
      FLock = Record
                l_Type,
                l_whence: Integer;
                l_Start,
                l_len: __kernel_off_t;
                l_pid: __kernel_pid_t
              End;
(*
struct flock {
        short   l_type;
        short   l_whence;
        __kernel_off_t  l_start;
        __kernel_off_t  l_len;
        __kernel_pid_t  l_pid;
        __ARCH_FLOCK_PAD
};
*)
{$EndIf}

{$IfNDef HAVE_ARCH_STRUCT_FLOCK64}
{$IfNDef __ARCH_FLOCK64_PAD}
{$Define __ARCH_FLOCK64_PAD}
{$EndIf}

    Type
      FLock64 = Record
                  l_Type,
                  l_whence: Integer;
                  l_Start,
                  l_Len: loff_t;
                  l_pid: __kernel_pid_t;
                End;

(*
struct flock64 {
        short  l_type;
        short  l_whence;
        __kernel_loff_t l_start;
        __kernel_loff_t l_len;
        __kernel_pid_t  l_pid;
        __ARCH_FLOCK64_PAD
};
*)

{$EndIf} { _ASM_GENERIC_FCNTL_H }


{---------}
{ fcntl.h }
{---------}

{#include <io/fcntl.h> }

{$IfNDef _ISOMAC}

(* Now define the internal interfaces.  *)

    Function FD_Open( PathName: PChar; Flags, Mode: LongInt ): LongInt; Cdecl;

(* Unfinished.

extern int __open64 (const char *__file, int __oflag, ...);
libc_hidden_proto (__open64)
extern int __libc_open64 (const char *file, int oflag, ...);
extern int __libc_open (const char *file, int oflag, ...);
libc_hidden_proto (__libc_open)
extern int __libc_creat (const char *file, mode_t mode);
extern int __libc_fcntl (int fd, int cmd, ...);
*)

{$IfNDef NO_CANCELLATION}

(* Unfinished.
extern int __fcntl_nocancel (int fd, int cmd, ...) attribute_hidden;
libc_hidden_proto (__libc_fcntl)

*)
{$EndIf}

(* Unfinished.

extern int __open (const char *__file, int __oflag, ...);
libc_hidden_proto (__open)
extern int __fcntl (int __fd, int __cmd, ...);
libc_hidden_proto (__fcntl)
extern int __openat (int __fd, const char *__file, int __oflag, ...)
  __nonnull ((2));
libc_hidden_proto (__openat)
extern int __openat64 (int __fd, const char *__file, int __oflag, ...)
  __nonnull ((2));
libc_hidden_proto (__openat64)

extern int __open_2 (const char *__path, int __oflag);
extern int __open64_2 (const char *__path, int __oflag);
extern int __openat_2 (int __fd, const char *__path, int __oflag);
extern int __openat64_2 (int __fd, const char *__path, int __oflag);

*)

(* Helper functions for the various *at functions.  For Linux.  *)

(* Unfinished.
extern void __atfct_seterrno (int errval, int fd, const char *buf)
  attribute_hidden;
extern void __atfct_seterrno_2 (int errval, int fd1, const char *buf1,
                                int fd2, const char *buf2)
  attribute_hidden;

*)

(* Flag determining whether the *at system calls are available.  *)

(* Unfinished.
extern int __have_atfcts attribute_hidden;
*)

{$IfDef O_CLOEXEC}
extern int __have_o_cloexec attribute_hidden;
{$EndIf}
{$EndIf}

{new}

{----------------------------------------------------------------------------}

  Implementation

    Uses
     {$IfDef FreePascal}
      CThreads,
     {$EndIf}
      ECodes;

   { Generates additional debugging code}
    {$UnDef Debug}
    {$Define noDebug}

{----------------------------------------------------------------------------}

{ features.h}

    Function __GNUC_PreReq( Maj, Min: SignedLongInteger ): Boolean;
      Begin
       {$IfDef __GNUC__}
       {$IfDef __GNUC_Minor__}
        __GNUC_PreReq := ( ( __GNUC__ shl 16) + __GNUC_Minor__ ) >= ( ( Maj shl 16 ) + Min );
       {$Else}
        __GNUC_PreReq := False
       {$EndIf}
       {$Else}
        __GNUC_PreReq := False;
       {$EndIf}
      End;

    Function __GLibC_PreReq( Maj, Min: SignedLongInteger ): Boolean;
      Begin
        __GLibC_PreReq := ( ( __GLibC__ shl 16 ) + __GLibC_Minor__ ) >= ( ( Maj shl 16 ) + Min );
      End;

{ time.h }

    Function __IsLeap( Year: LongInt ): Boolean;
      Begin
        __IsLeap := ( ( Year mod 4 ) = 0 ) and ( ( ( Year mod 100 ) <> 0 ) or ( ( Year mod 400 ) = 0 ) );
      End;

{ signal.h }

    Function SigPause( Sig: LongInt ): LongInt;
      Begin
        SigPause := __sigpause( Sig, 1 );
      End;

{ bits/sigset.h}

    Function __sigmask( Sig: LongInt ): LongInt;
      Begin
        __Sigmask := 1 shl ( ( Sig - 1 ) mod ( 8 * SizeOf( UnsignedLongInteger ) ) );
      End;

    Function __sigword( Sig: LongInt ): LongInt;
      Begin
        __sigword := ( Sig - 1 ) div ( 8 * SizeOf( UnsignedLongInteger ) );
      End;

    Function __sigemptyset( Var _Set: SigSet_T ): LongInt;
      Var
        Index: LongInt;
      Begin
        For Index := 1 to _SigSet_NWords do
          _Set^.__val[ Index ] := 0;
        __sigemptyset := 0;
      End;

    Function __sigfillset( Var _Set: SigSet_T ): LongInt;
      Var
        Index: LongInt;
        Hold: LongWord;
      Begin
       {$IfDef VirtualPascal}
        Asm
          Push EAx
          Mov EAx, $FFFFFFFF
          Mov Hold, EAx
          Pop EAx
        End;
       {$Else}
        Hold := $FFFFFFFF;
       {$EndIf}
        For Index := 1 to _SigSet_NWords do
          _Set^.__val[ Index ] := Hold;
        __sigfillset := 0;
      End;

    Function __sigisemptyset( Const _Set: SigSet_T ): Boolean;
      Var
        Index,
        Return: LongInt;
      Begin
        Index := _SigSet_NWords;
        Return := _Set^.__val[ Index ];
        While ( Return <> 0 ) and ( Index > 1 ) do
          Begin
            Dec( Index );
            Return := _Set^.__val[ Index ];
          End;
        __sigisemptyset := Return = 0;
      End;

    Function __sigandset( Var Dest: SigSet_T; Const Left, Right: SigSet_T ): LongInt;
      Var
        Index: LongInt;
      Begin
        For Index := 1 to _SigSet_NWords do
          Dest^.__val[ Index ] := Left^.__val[ Index ] and Right^.__val[ Index ];
        __sigandset := 0;
      End;

    Function __sigorset( Var Dest: SigSet_T; Const Left, Right: SigSet_T ): LongInt;
      Var
        Index: LongInt;
      Begin
        For Index := 1 to _SigSet_NWords do
          Dest^.__val[ Index ] := Left^.__val[ Index ] or Right^.__val[ Index ];
        __sigorset := 0;
      End;

{ errno.h }

    Function __errno_location: LongIntegerPointer;
      {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__errno_location';

    Procedure __set_errno( Value: LongInt );
      Var
        Hold: LongIntegerPointer;
      Begin
        Hold := __errno_location;
        Hold^ := Value;
      End;

    Function Get_ErrNo: LongInt;
      Var
        Hold: LongIntegerPointer;
      Begin
        Hold := __errno_location;
        Get_ErrNo := Hold^;
      End;

{ pthread.h }

    Var
      Buffer: _pthread_cleanup_buffer;

    Procedure _pthread_cleanup_push( Var Buffer: _pthread_cleanup_buffer; _routine: PThread_Procedure_Type; Arg: Pointer );
      Cdecl; external 'pthread' name '_pthread_cleanup_push';

    Procedure _pthread_cleanup_pop( Var Buffer: _pthread_cleanup_buffer; _execute: LongInt );
      Cdecl; external 'pthread' name '_pthread_cleanup_pop';

    Procedure PThread_Cleanup_Push( Routine: PThread_Procedure_Type; Arg: Pointer );
      Begin;
        _pthread_cleanup_push( Buffer, Routine, Arg );
      End;

    Procedure Pthread_Cleanup_pop( Execute: LongInt );
      Begin
        _pthread_cleanup_pop( Buffer, Execute );
      End;

{ bits/waitstatus.h }

    Function __WExitStatus( Status: LongInt ): LongInt;
      Begin
        __WExitStatus := ( Status and $FF00 ) shr 8;
      End;

    Function __WTermSig( Status: LongInt ): LongInt;
      Begin
        __WTermSig := Status and $7F;
      End;

    Function __WStopSig( Status: LongInt ): LongInt;
      Begin
        __WStopSig := __WExitStatus( Status );
      End;

    Function __WIfExited( Status: LongInt ): Boolean;
      Begin
        __WIfExited := __WTermSig( Status ) = 0;
      End;

    Function __WIfSignaled( Status: LongInt ): Boolean;
      Begin
        __WIfSignaled := ( not __WIfStopped( Status ) ) and ( not __WIfExited( Status ) );
      End;

    Function __WIfStopped( Status: LongInt ): Boolean;
      Begin
        __WIfStopped := ( Status and $FF ) = $7F;
      End;

    Function __WCoreDump( Status: LongInt ): LongInt;
      Begin
        __WCoreDump := Status and __WCoreFlag;
      End;

    Function __W_ExitCode( Ret, Sig: LongInt ): LongInt;
      Begin
        __W_ExitCode := ( Ret shl 8 ) or Sig;
      End;

    Function __W_StopCode( Sig: LongInt ): LongInt;
      Begin
        __W_StopCode := ( Sig shl 8 ) or $7F;
      End;

    Function Clone( Fn: Thread_Function; Child_Stack: Pointer; Flags: Integer; Args: Pointer ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'clone';

    Function __sysconf( Value: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sysconf';

    Function Clock: Clock_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock';

    Function Time( Var Timer: Time_T ): Time_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'time';

    Function DiffTime( Time1, Time0: Time_T ): Double;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'difftime';

    Function MkTime( Var TP: Tm ): Time_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'mktime';

    Function StrfTime( S: PChar; MaxSize: Size_T; const Format: PChar; Const TP: TM ): Size_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'strftime';

    Function StrpTime( Const S, Fmt: PChar; Var Tp: Tm ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'strptime';

    Function GMTime( Const Timer: Time_T ): PTm;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'gmtime';

    Function LocalTime( Const Timer: Time_T ): PTm;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'localtime';

    Function GMTime_R( Const Timer: Time_T; Var TP: Tm ): PTm;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'gmtime_r';

    Function LocalTime_R( Const Timer: Time_T; Var TP: Tm ): PTm;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'localtime_r';

    Function AscTime( Const TP: Tm ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'asctime';

    Function CTime( Const Timer: Time_T ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ctime';

    Function AscTime_R( Const TP: Tm; Buf: PChar ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'asctime_r';

    Function CTime_R( Const Timer: Time_T; Buf: PChar ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ctime_r';

    Procedure TZSet;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'tzset';

    Function DayLight: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'daylight';

    Function TimeZone: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timezone';
(*
    Function STime( Const When: Time_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'stime';
*)
    Function TimeGM( Var TP: Tm ): Time_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timegm';

    Function TimeLocal( Var TP: Tm ): Time_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timelocal';

    Function DYSize( Year: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'dysize';

    Function NanoSleep( Const Requested_Time: TimeSpec; Var Remaining: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'nanosleep';

{$IfNDef Arm32}

    Function Clock_GetRes( Clock_ID: ClockID_T; Var Res: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock_getres';

    Function Clock_GetTime( Clock_ID: ClockID_T; Var TP: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock_gettime';

    Function Clock_SetTime( Clock_ID: ClockID_T; Const TP: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock_settime';

    Function Clock_NanoSleep( Clock_Id: ClockID_T; Flags: LongInt; Const Req: TimeSpec; Var Rem: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock_nanosleep';

    Function Clock_GetCPUClockID( PID: PID_T; Var Clock_ID: ClockID_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'clock_getcpuclockid';

{$EndIf}

   {$IfDef Obsolete}
    Function Timer_Create( Clock_ID: ClockID_T; Var Evp: SigEvent; Var TimerID: Timer_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timer_create';

    Function Timer_Delete( TimerID: Timer_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timer_delete';

    Function Timer_SetTime( TimerID: Timer_T; Flags: LongInt; Const Value: ITimerSpec; Var OValue: ITimerSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timer_settime';

    Function Timer_GetTime( TimerID: Timer_T; Var Value: ITimerSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timer_gettime';

    Function Timer_GetOverRun( TimerID: Timer_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'timer_getoverrun';
   {$EndIf} {Obsolete}

    Function GetDate( _String: PChar ): PTM;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getdate';

    Function GetDate_R( _String: PChar; Var ResBuf: Tm ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getdate_r';

    Function __sigismember( Const Data1: __sigset_t; Data2: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sigismember';

    Function __sigaddset( Var Data1: __sigset_t; Data2: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sigaddset';

    Function __sigdelset( Var Data1: __sigset_t; Data2: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sigdelset';

    Function GetContext( Var UCP: UContext_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getcontext';

    Function SetContext( Const UCP: UContext_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setcontext';

    Function SwapContext( Var OUCP: UContext_T; Const UCP: UContext_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'swapcontext';

    Procedure MakeContext( Var UCP: UContext_T; Func: Procedure_Type; ArgC: LongInt );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'makecontext';

    Function PThread_SigMask( How: LongInt; Const NewMask: __sigset_t; Var OldMask: __sigset_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_sigmask';

    Function PThread_Kill( Thread: PThread_T; SigNo: LongInt ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_kill';

    Function SemCTL( SemID, SemNum, Cmd: LongInt; Extra: Pointer ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'semctl';

    Function SemGet( Key: Key_T; NSem, SemFlg: LongInt ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'semget';

    Function SemOp( SemId: LongInt; Var SOps: SemBuf; NsOps: Size_T ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'semop';

    Function Sem_Init( Var Sem: Sem_T; PShared: LongInt; Value: LongWord ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_init';

    Function Sem_Destroy( Var Sem: Sem_T ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_destroy';

    Function Sem_Open( Name: PChar; OFlag: Integer ): Sem_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_open';

    Function Sem_Unlink( Name: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_unlink';

    Function Sem_Wait( Var Sem: Sem_T ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_wait';

    Function Sem_TimedWait( Var Sem: Sem_T; Const AbsTime: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_timedwait';

    Function Sem_TryWait( Var Sem: Sem_T ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_trywait';

    Function Sem_Post( Var Sem: Sem_T ): Integer; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_post';

    Function Sem_GetValue( Var Sem: Sem_T; Var SVal: LongInt ): LongInt; {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'sem_getvalue';

    Function Sched_SetParam ( PID: __pid_t; Const Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_setparam';

    Function Sched_GetParam( PID: __pid_t; Var Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_getparam';

    Function Sched_SetScheduler( PID: __pid_t; Policy: LongInt; Const Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_setscheduler';

    Function Sched_GetScheduler( PID: __pid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_getscheduler';

    Function Sched_Yield: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_yield';

    Function Sched_Get_Priority_Max( Algorithm: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_get_priority_max';

    Function Sched_Get_Priority_Min( Algorithm: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_get_priority_min';

    Function Sched_rr_Get_Interval( PID: __pid_t; Var T: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sched_rr_get_interval';

    Function PThread_Create( Var Thread: PThread_T; Attr: PThread_Attr_T_Pointer; Routine: Thread_Function; Arg: Pointer ): LongInt;  {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_create';

    Function PThread_Self: PThread_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_self';

    Function PThread_Equal( Thread1, Thread2: PThread_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_equal';

    Procedure PThread_Exit( RetVal: Pointer );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_exit';

    Function PThread_Join( Th: PThread_T; Thread_Return: Pointer ): LongInt;  {okay}
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_join';

    Function PThread_Detach( Th: PThread_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_detach';

    Function PThread_Attr_Init( Var Attr: PThread_Attr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_init';

    Function PThread_Attr_Destroy( Var Attr: PThread_Attr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_destroy';

    Function PThread_Attr_SetDetachState( Var Attr: PThread_Attr_T; DetachState: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setdetachstate';

    Function PThread_Attr_GetDetachState( Var Attr: PThread_Attr_T; Var DetachState: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getdetachstate';

    Function PThread_Attr_SetSchedParam( Var Attr: PThread_Attr_T; Const Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setschedparam';

    Function PThread_Attr_GetSchedParam( Const Attr: PThread_Attr_T; Var Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getschedparam';

    Function PThread_Attr_SetSchedPolicy( Var Attr: PThread_Attr_T; Policy: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setschedpolicy';

    Function PThread_Attr_GetSchedPolicy( Const Attr: PThread_Attr_T; Var Policy: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getschedpolicy';

    Function PThread_Attr_SetInheritSched( Var Attr: PThread_Attr_T; Inherit: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setinheritsched';

    Function PThread_Attr_GetInheritSched( Const Attr: PThread_Attr_T; Var Inherit: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getinheritsched';

    Function PThread_Attr_SetScope( Var Attr: PThread_Attr_T; Scope: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setscope';

    Function PThread_Attr_GetScope( Const Attr: PThread_Attr_T; Var Scope: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getscope';

  {$IfDef Use_Unix98}
    Function PThread_Attr_SetGuardSize( Var Attr: PThread_Attr_T; GuardSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setguardsize';

    Function PThread_Attr_GetGuardSize( Const Attr: PThread_Attr_T; Var GuardSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getguardsize';
  {$EndIf}

  {$IfDef Obsolete}

    Function PThread_Attr_SetStackAddr( Var Attr: PThread_Attr_T; StackAddr: Pointer ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setstackaddr';

    Function PThread_Attr_GetStackAddr( Const Attr: PThread_Attr_T; Var StackAddr: Pointer ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getstackaddr';

  {$EndIf}

  {$IfDef Use_XOpen2K}
    Function PThread_Attr_SetStack( Var Attr: PThread_Attr_T; StackAddr: Pointer; StackSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setstack';

    Function Pthread_Attr_GetStack( Const Attr: PThread_Attr_T; Var StackAddr: Pointer; Var StackSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getstack';
  {$EndIf}

    Function PThread_Attr_SetStackSize( Var Attr: PThread_Attr_T; StackSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_setstacksize';

    Function PThread_Attr_GetStackSize( Const Attr: PThread_Attr_T; Var StackSize: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_attr_getstacksize';

  {$IfDef Use_GNU}
    Function PThread_GetAttr_NP( Th: PThread_T; Var Attr: PThread_Attr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_getattr_np';

    Function PThread_Yield: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_yield';
  {$EndIf}

    Function PThread_SetSchedParam( Target_Thread: PThread_T; Policy: LongInt; Const Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_setschedparam';

    Function PThread_GetSchedParam( Target_Thread: PThread_T; Var Policy: LongInt; Var Param: Sched_Param ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_getschedparam';

  {$IfDef Use_Unix98}
    Function PThread_GetConcurrency: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_getconcurrency';

    Function PThread_SetConcurrency( Level: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_setconcurrency';
  {$EndIf}

    Function PThread_Mutex_Init( Var Mutex: PThread_Mutex_T; Const Mutex_Attr: PThread_MutexAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_init';

    Function PThread_Mutex_Destroy( Var Mutex: PThread_Mutex_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_destroy';

    Function PThread_Mutex_TryLock( Var Mutex: PThread_Mutex_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_trylock';

    Function PThread_Mutex_Lock( Var Mutex: PThread_Mutex_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_lock';

  {$IfDef USE_XOpen2K}
    Function PThread_Mutex_TimedLock( Var Mutex: PThread_Mutex_T; Const AbsTime: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_timedlock';
  {$EndIf}

    Function PThread_Mutex_Unlock( Var Mutex: PThread_Mutex_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutex_unlock';

    Function PThread_MutexAttr_Init( Var Attr: PThread_MutexAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_init';

    Function PThread_MutexAttr_Destroy( Var Attr: PThread_MutexAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_destroy';

    Function PThread_MutexAttr_GetPShared( Const Attr: PThread_MutexAttr_T; Var PShared: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_getpshared';

    Function PThread_MutexAttr_SetPShared( Var Attr: PThread_MutexAttr_T; PShared: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_setpshared';

  {$IfDef Use_Unix98}
    Function PThread_MutexAttr_SetType( Var Attr: PThread_MutexAttr_T; Kind: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_settype';

    Function PThread_MutexAttr_GetType( Const Attr: PThread_MutexAttr_T; Var Kind: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_mutexattr_gettype';
  {$EndIf}

    Function PThread_Cond_Init( Var Cond: PThread_Cond_T; Const Cond_Attr: PThread_CondAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_init';

    Function PThread_Cond_Destroy( Var Cond: PThread_Cond_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_destroy';

    Function PThread_Cond_Signal( Var Cond: PThread_Cond_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_signal';

    Function PThread_Cond_BroadCast( Var Cond: PThread_Cond_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_broadcast';

    Function PThread_Cond_Wait( Var Cond: PThread_Cond_T; Var Mutex: PThread_Mutex_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_wait';

    Function PThread_Cond_TimedWait( Var Cond: PThread_Cond_T; Var Mutex: PThread_Mutex_T; Const AbsTime: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cond_timedwait';

    Function PThread_CondAttr_Init( Var Attr: PThread_CondAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_condattr_init';

    Function PThread_CondAttr_Destroy( Var Attr: PThread_CondAttr_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_condattr_destroy';

    Function PThread_CondAttr_GetPShared( Const Attr: PThread_CondAttr_T; Var PShared: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_condattr_getpshared';

    Function PThread_CondAttr_SetPShared( Var Attr: PThread_CondAttr_T; PShared: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_condattr_setpshared';

    Function __sysv_signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sysv_signal'; {or sysv_signal}

    Function Signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'signal';

    Function bsd_Signal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'bsd_signal';

    Function sSignal( Sig: LongInt; Handler: __sighandler_t ): __sighandler_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ssignal';

    Function Kill( PID: __pid_t; Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'kill';

    Function Killpg( PGrp: __pid_t; Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'killpg';

    Function _Raise( Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'raise';

    Function gsignal( Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'gsignal';

    Procedure psignal( Sig: LongInt; Const S: PChar );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'psignal';

    Function __sigpause( Sig_Or_Mask, Is_Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__sigpause';

    Function SigBlock( Mask: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigblock';

    Function SigSetMask( Mask: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigsetmask';

    Function SigGetMask: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'siggetmask';

    Function SigEmptySet( Var _Set: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigemptyset';

    Function SigFillSet( Var _Set: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigfillset';

    Function SigAddSet( Var _Set: SigSet_T; SigNo: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigaddset';

    Function SigDelSet( Var _Set: SigSet_T; SigNo: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigdelset';

    Function SigIsMember( Const _Set: SigSet_T; SigNo: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigismember';

    Function SigIsEmptySet( Const _Set: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigisemptyset';

    Function SigAndSet( Var _Set: SigSet_T; Const Left, Right: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigandset';

    Function SigOrSet( Var _Set: SigSet_T; Const Left, Right: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigorset';

    Function SigProcMask( How: LongInt; Const _Set: SigSet_T; Var OSet: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigprocmask';

    Function SigSuspend( Const _Set: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigsuspend';

    Function SigActionFunction( Sig: LongInt; Const Act: SigAction; Var OAct: SigAction ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigaction';

    Function SigPending( Var _Set: SigSet_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigpending';

    Function SigWait( Const _Set: SigSet_T; Var Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigwait';

    Function SigWaitInfo( Const _Set: SigSet_T; Var Info: SigInfo_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigwaitinfo';

    Function SigTimedWait( Const _Set: SigSet_T; Var Info: SigInfo_T; Const TimeOut: TimeSpec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigtimedwait';

    Function SigQueue( PID: __pid_t; Sig: LongInt; Const Val: SigVal ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigqueue';

    Function SigVecFunction( Sig: LongInt; Const Vec: SigVec; Var OVec: SigVec ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigvec';

   {$IfDef Obsolete}
    Function SigReturn( Var SPC: SigContext ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigreturn';
   {$EndIf} {obsolete}

    Function SigInterrupt( Sig, Interrupt: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'siginterrupt';

    Function SigStackFunction( Var __SS, _OSS: SigStack ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigstack';

    Function SigaltStackFunction( Const __SS: SigaltStack; Var __Oss: SigaltStack ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigaltstack';

    Function SigHold( Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sighold';

    Function SigRelse( Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigrelse';

    Function SigIgnore( Sig: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigignore';

    Function SigSet( Sig: LongInt; _Disp: __sighandler_t ): __sighandler_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sigset';

    Function __libc_current_sigrtmin: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__libc_current_sigrtmin';

    Function __libc_current_sigrtmax: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__libc_current_sigrtmax';

    Function FTOk( Const PathName: PChar; Proj_Id: LongInt ): Key_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ftok';

    Function PThread_Key_Create( Var Key: PThread_Key_T; Destr_Function: PThread_Procedure_Type ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_key_create';

    Function PThread_Key_Delete( Key: PThread_Key_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_key_delete';

    Function PThread_SetSpecific( Key: PThread_Key_T; Const _Pointer: Pointer ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_setspecific';

    Function PThread_GetSpecific( Key: PThread_Key_T ): Pointer;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_getspecific';

    Function PThread_Once( Var Once_Control: PThread_Once_T; Init_Routine: PThread_Handler_Type ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_once';

    Function PThread_SetCancelState( State: LongInt; Var OldState: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_setcancelstate';

    Function PThread_SetCancelType( _Type: LongInt; Var OldType: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_setcanceltype';

    Function PThread_Cancel( Thread: PThread_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_cancel';

    Procedure PThread_TestCancel;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_testcancel';

  {$IfDef Use_XOpen2K}

    Function PThread_GetCPUClockId( Thread_Id: PThread_T; Var Clock_ID: ClockID_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_getcpuclockid';

  {$EndIf} {Use_XOpen2K}
(*
    Function PThread_AtFork( Prepare, Parent, Child: PThread_Handler_Type ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_atfork';
*)
   {$IfDef Obsolete}
      Procedure PThread_Kill_Other_Threads_Np;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'pthread' name 'pthread_kill_other_threads_np';
   {$EndIf} {obsolete}

   {$IfNDef __Use_File_Offset64}

    Function GetRLimit( Resource: __rlimit_resource_t; Var RLimits: RLimit ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getrlimit';

   {$EndIf}

   {$IfDef __Use_LargeFile64}

    Function GetRLimit64( Resource: __rlimit_resource_t; Var RLimits: RLimit64 ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getrlimit64';

   {$EndIf}

   {$IfNDef __Use_File_Offset64}

    Function SetRLimit( Resource: __rlimit_resource_t; Const RLimits: RLimit ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setrlimit';
   {$EndIf}
   {$IfDef __Use_LargeFile64}

    Function SetRLimit64( Resource: __rlimit_resource_t; Const RLimits: RLimit64 ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setrlimit64';

   {$EndIf}

    Function GetRUsage( Who: __rusage_who_t; Var Usage: RUsage ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getrusage';

    Function GetPriority( Which: __priority_which_t; Who: ID_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpriority';

    Function SetPriority( Which: __priority_which_t; Who: ID_T; Priority: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setpriority';

    Function _Wait( Stat_Loc: __Wait_Status ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'wait';

    Function WaitPID( PID: __pid_t; Var Stat_Loc: LongInt; Options: LongInt ): __pid_T;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'waitpid';

   {$IfDef __Use_SVid or defined __USE_XOPEN}

    Function WaitID( IDType: IDType_T; Id: __id_t; Var InfoP: SigInfo_T; Options: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'waitid';

   {$EndIf} {__Use_SVid}

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

    Function Wait3( Stat_Loc: __WAIT_STATUS; Options: LongInt; Var Usage: RUsage ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'wait3';

   {$EndIf} {__Use_BSD}

   {$IfDef __Use_BSD}

    Function Wait4( PID: __pid_t; Stat_Loc: __WAIT_STATUS; Options: LongInt; Var Usage: RUsage ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'wait4';

   {$EndIf} {__Use_BSD}

    Function Access( Name: PChar; _Type: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'access';

   {$IfDef __Use_GNU}

    Function EUIDAccess( Name: PChar; _Type: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'euidaccess';

   {$EndIf} {__Use_GNU}

   {$IfNDef __Use_File_Offset64}

    Function LSeek( FD: LongInt; _Offset: __off_t; Whence: LongInt ): __off_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'lseek';

   {$EndIf} {__UseFile_Offset64}

   {$IfDef __Use_LargeFile64}

    Function LSeek64( __Fd: LongInt; __Offset: __off64_t; Whence: LongInt ): __off64_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'lseek64';

   {$EndIf}

    Function FD_Open( PathName: PChar; Flags, Mode: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'open';

    Function FD_Close( _FD: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'close';

    Function FD_Read( _FD: LongInt; Var Buf; NBytes: Size_T ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'read';

    Function FD_Write( _FD: LongInt; Const Buf; NBytes: Size_T ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'write';

   {$IfDef __Use_Unix98}
   {$IfNDef __Use_File_Offset64}

    Function PRead( _FD: LongInt; Var Buf; NBytes: Size_T; _Offset: __off_t ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pread';

    Function PWrite( _FD: LongInt; Const Buf; NBytes: Size_T; _Offset: __off_t ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pwrite';

   {$EndIf} {__Use_File_Offset64}
   {$IfDef __Use_LargeFile64}

    Function PRead64( _Fd: LongInt; Var Buf; NBytes: Size_T; _Offset: __off64_t ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pread64';

    Function PWrite64( _Fd: LongInt; Const Buf; NBytes: Size_T; _Offset: __off64_t ): ssize_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pwrite64';

   {$EndIf} {__Use_LargeFile64}
   {$EndIf} {__Use_Unix98}

    Function Pipe( __PipeDes: Integer2Array ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pipe';

    Function Alarm( Seconds: UnsignedInteger ): UnsignedInteger;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'alarm';

    Function Sleep( Seconds: UnsignedInteger ): UnsignedInteger;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sleep';

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

    Function UAlarm( Value, Interval: __useconds_t ): __useconds_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ualarm';

    Function USleep( USeconds: __useconds_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'usleep';

   {$EndIf} {__Use_BSD}

    Function Pause: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'pause';

    Function ChOwn( FileName: PChar; Owner: __uid_t; Group: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'chown';

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function FChOwn( _Fd: LongInt; Owner: __uid_t; Group: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'fchown';

    Function LChOwn( FileName: PChar; Owner: __uid_t; Group: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'lchown';

   {$EndIf} {__Use_BSD}

    Function ChDir( Path: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'chdir';

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

    Function FChDir( _Fd: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'fchdir';

   {$EndIf} {__Use_BSD}

    Function GetCWD( Buf: PChar; Size: Size_T ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getcwd';

   {$IfDef __USE_GNU}

    Function Get_Current_Dir_Name: PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'get_current_dir_name';

   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function GetWD( Buf: PChar ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getwd';

   {$EndIf}

    Function Dup( _Fd: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'dup';

    Function Dup2( _Fd1, Fd2: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'dup2';

    Function ExecVe( Path: PChar; Var ArgV, EnvP ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'execve';

   {$IfDef __USE_GNU}

    Function FExecVe( _Fd: LongInt; Var ArgV, EnvP ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'fexecve';

   {$EndIf}

    Function ExecV( Path: PChar; Var ArgV ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'execv';

   {$IfDef __USE_MISC or defined __USE_XOPEN}

    Function nice( Amount: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'nice';

   {$EndIf}

    Procedure _exit( Status: LongInt );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '_exit';

    Function Get_PID: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpid';

    Function Get_PPID: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getppid';

   {$IfNDef __FAVOR_BSD}

    Function GetPGrp: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpgrp';

   {$EndIf} {__Flavor_BSD}

    Function __getpgid( PID: __pid_t ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name '__getpgid';

   {$IfDef __USE_XOPEN_EXTENDED}

    Function GetPGID( PID: __pid_t ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpgid';

   {$EndIf} {__Use_XOpen_Extended}

    Function SetPGID( PID, PGID: __pid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setpgid';

   {$IfDef __USE_SVID or defined __USE_BSD or defined __USE_XOPEN_EXTENDED}
   {$IfDef __FAVOR_BSD}
   { Set the process group ID of the calling process to its own PID. This is exactly the same as `setpgid (0, 0)'.}
    extern int setpgrp (void) __THROW;
   {$Else}
   {$IfDef __REDIRECT}
    extern int __REDIRECT (setpgrp, (__pid_t __pid, __pid_t __pgrp) __THROW, setpgid);
   {$Else}

    Function SetPGrp( PID, PGID: __pid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setpgid';

   {$EndIf} {__ReDirect}
   {$EndIf} {__Favor_BSD}
   {$EndIf} {__Use_SVID}

    Function SetSID: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setsid';

   {$IfDef __USE_XOPEN_EXTENDED}

    Function GetSID( PID: __pid_t ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getsid';

   {$EndIf} {__Use_XOpen_Extended}

    Function GetUID: __uid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getuid';

    Function GetEUID: __uid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'geteuid';

    Function GetGID: __gid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getgid';

    Function GetEGID: __gid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getegid';

    Function GetGroups( Size: LongInt; Var List: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getgroups';

   {$IfDef __USE_GNU}

    Function Group_Member( GID: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'group_member';

   {$EndIf} {__Use_GNU}

    Function SetUID( UID: __uid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setuid';

   {$IfDef __Use_BSD or defined __USE_XOPEN_EXTENDED}

    Function SetReUID( RUID, EUID: __uid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setreuid';

   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}

    Function SetEUID( UID: __uid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'seteuid';

   {$EndIf}

    Function SetGID( GID: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setgid';

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function SetReGID( RGID, EGID: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setregid';

   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}

    Function SetEGID( GID: __gid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setegid';

   {$EndIf}

    Function Fork: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'fork';

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function VFork: __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'vfork';

   {$EndIf}

    Function TTyName( FD: LongInt ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ttyname';

    Function TTyName_R( Fd: LongInt; Buf: PChar; BufLen: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ttyname_r';

    Function IsAtty( Fd: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'isatty';

   {$IfDef __USE_BSD or (defined __USE_XOPEN_EXTENDED && !defined __USE_UNIX98)}

    Function TTySlot: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ttyslot';

   {$EndIf}

    Function Link( _From, _To: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'link';

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function SymLink( _From, _To: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'symlink';

    Function ReadLink( _Path: PChar; Buf: PChar; Length: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'readlink';

   {$EndIf} {__Use_BSD}

    Function UnLink( Name: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'unlink';

    Function RmDir( Path: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'rmdir';

    Function TCGetPGrp( Fd: LongInt ): __pid_t;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'tcgetpgrp';

    Function TCSetPGrp( Fd: LongInt; PGrp_ID: __pid_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'tcsetpgrp';

    Function GetLogin: PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getlogin';

   {$IfDef Obsolete}
   {$IfDef __USE_BSD}

    Function SetLogin( Name: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setlogin';

   {$EndIf} {__Use_BSD}
   {$EndIf} {Obsolete}

   {$IfDef __USE_BSD or defined __USE_XOPEN2K}

    Function GetHostName( Name: PChar; Length: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'gethostname';

   {$EndIf} {__USe_BSD}

   {$IfDef __USE_BSD or (defined __USE_XOPEN and not defined __USE_UNIX98)}

    Function SetHostName( Name: PChar; Length: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sethostname';

    Function SetHostId( Id: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sethostid';

    Function GetDomainName( Name: PChar; Length: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getdomainname';

    Function SetDomainName( Name: PChar; Length: Size_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setdomainname';

    Function VHangUp: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'vhangup';

   {$IfDef Obsolete}
    Function Revoke( _File: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'revoke';
   {$EndIf} {obsolete}

    Function Profil( Var Sample_Buffer: UnsignedShortInteger; _Size, _Offset: Size_T; _Scale: UnsignedInteger ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'profil';

    Function Acct( Name: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'acct';

    Function GetUserShell: PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getusershell';

    Procedure EndUserShell;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'endusershell';

    Procedure SetUserShell;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'setusershell';

    Function Daemon( NoChDir, NoClose: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'daemon';

   {$EndIf} {__Use_BSD}

   {$IfDef __USE_BSD or (defined __USE_XOPEN and not defined __USE_XOPEN2K)}

    Function ChRoot( Path: PChar ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'chroot';

    Function GetPass( Prompt: PChar ): PChar;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpass';

   {$EndIf} {__Use_BSD}

   {$IfDef __USE_BSD or defined __USE_XOPEN}

    Function FSync( Fd: LongInt ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'fsync';

   {$EndIf}

   {$IfDef __USE_BSD or defined __USE_XOPEN_EXTENDED}

    Function GetHostID: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'gethostid';

    Procedure Sync;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sync';

    Function GetPageSize: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getpagesize';

   {$IfNDef __USE_FILE_OFFSET64}

    Function Truncate( _File: PChar; Length: __off_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'truncate';

   {$EndIf} {__Use_File_Offset64}

   {$IfDef __USE_LARGEFILE64}

    Function Truncate64( _File: PChar; Length: __off64_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'truncate64';

   {$EndIf} {__Use_LargeFile64}

   {$IfNDef __USE_FILE_OFFSET64}

    Function FTruncate( Fd: LongInt; Length: __off_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ftruncate';

   {$EndIf} {__Use_File_Offset64}

   {$IfDef __USE_LARGEFILE64}

    Function FTruncate64( Fd: LongInt; Length: __off64_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'ftruncate64';

   {$EndIf} {__Use_LargeFile64}

    Function GetDTableSize: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'getdtablesize';

   {$EndIf} {__USE_BSD}

   {$IfDef __USE_MISC or defined __USE_XOPEN_EXTENDED}

    Function Brk( Addr: Pointer ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'brk';

    Function sBrk( Delta: intptr_t ): Pointer;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'sbrk';

   {$EndIf} {__Use_Misc}


   {$IfNDef F_Lock}
   {$IfDef __USE_MISC or __USE_XOPEN_EXTENDED}
   {$IfNDef __USE_FILE_OFFSET64}

    Function LockF( FD, Cmd: LongInt; Length: __off_t ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'lockf';

   {$Else}
   {$EndIf} {__Use_File_Offset64}
   {$IfDef __USE_LARGEFILE64}

    Function LockF64( FD, CMD: LongInt; Length: __Off64_T ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      external 'c' name 'lockf64';

   {$EndIf} {__Use_LargeFile64}
   {$EndIf} {__USE_MISC}
   {$EndIf} {F_Lock}

{----------------------------------------------------------------------------}

  Const
    Bad_Size = 6;

  Var
    Sig_Err_Integer: LongInt absolute Sig_Err;
    Sig_Dfl_Integer: LongInt absolute Sig_Dfl;
    Sig_Ign_Integer: LongInt absolute Sig_Ign;
    Sig_Hold_Integer: LongInt absolute Sig_Hold;

  Begin
   {$IfDef PTrace}
    WriteOut( 'LinuxAPI starting' );
   {$EndIf}
   {bits/signum.h}
    SigRtMin := __libc_current_sigrtmin;
    SigRtMax := __libc_current_sigrtmax;
    Sig_Err_Integer := -1;
    Sig_Dfl_Integer := 0;
    Sig_Ign_Integer := 1;
    Sig_Hold_Integer := 2;
   { Verify sizes for linux }
    If ( SizeOf( SignedChar ) <> 1 ) or ( SizeOf( UnsignedChar ) <> 1 )
      then
        RunError( Bad_Size );
    If ( SizeOf( SignedShortInteger ) <> 2 ) or ( SizeOf( ShortInteger ) <> 2 ) or ( SizeOf( UnsignedShortInteger ) <> 2 )
      then
        RunError( Bad_Size );
   {$IfDef CPU32}
    If ( SizeOf( SignedInteger ) <> 4 ) or ( SizeOf( UnsignedInteger ) <> 4 ) or ( SizeOf( SignedLongInteger ) <> 4 ) or ( SizeOf( UnsignedLongInteger ) <> 4 )
      then
        RunError( Bad_Size );
    If SizeOf( Sem_T ) <> 16
      then
        RunError( Bad_Size );
    If SizeOf( _fpstate ) <> 624
      then
        RunError( Bad_Size );
   {$Else}
   {$IfDef CPU64}
    If ( SizeOf( SignedInteger ) <> 4 ) or ( SizeOf( UnsignedInteger ) <> 4 ) or ( SizeOf( SignedLongInteger ) <> 8 ) or ( SizeOF( UnsignedLongInteger ) <> 8 )
      then
        RunError( Bad_Size );
    If SizeOf( Sem_T ) <> 32
      then
        RunError( Bad_Size );
    If SizeOf( _fpstate ) <> 1036 { Uncertain }
      then
        RunError( Bad_Size );
   {$Else}
    WriteLn( 'Size of SignedInteger is ', SizeOf( SignedInteger ) );
    WriteLn( 'Size of UnsignedInteger is ', SizeOf( UnsignedInteger ) );
    WriteLn( 'Size of SignedLongInteger is ', SizeOf( SignedLongInteger ) );
    WriteLn( 'Size of UnsignedLongInteger is ', SizeOf( UnsignedLongInteger ) );
    WriteLn( 'Size of Sem_T is ', SizeOf( Sem_T ) );
    WriteLn( 'Size of _fpState is ', SizeOf( _fpState ) );
   {$EndIf} {CPU64}
   {$EndIf} {CPU32}
    If SizeOf( SemBuf ) <> 6
      then
        RunError( Bad_Size );
    If SizeOf( _fpreg ) <> 10
      then
        RunError( Bad_Size );
   {$IfDef CPU32}
    If SizeOf( __sigset_t ) <> 4
      then
        RunError( Bad_Size );
    If SizeOf( SigContext ) <> 88
      then
        RunError( Bad_Size );
    If SizeOf( SigAction ) <> 16
      then
        RunError( Bad_Size );
    If SizeOf( PThread_Attr_T ) <> 36
      then
        RunError( Bad_Size );
    If SizeOf( RLimit ) <> 8
      then
        RunError( Bad_Size );
    If SizeOf( TimeVal ) <> 8
      then
        RunError( Bad_Size );
    If SizeOf( RUsage ) <> 72
      then
        RunError( Bad_Size );
   {$Else}
   {$IfDef CPU64}
    If SizeOf( __sigset_t ) <> 8
      then
        RunError( Bad_Size );
    If SizeOf( SigContext ) <> 160 {Uncertain}
      then
        RunError( Bad_Size );
    If SizeOf( SigAction ) <> 32
      then
        RunError( Bad_Size );
    If SizeOf( PThread_Attr_T ) <> 72 {uncertain}
      then
        RunError( Bad_Size );
    If SizeOf( RLimit ) <> 16
      then
        RunError( Bad_Size );
    If SizeOf( TimeVal ) <> 16
      then
        RunError( Bad_Size );
    If SizeOf( RUsage ) <> 88 {Uncertain}
      then
        RunError( Bad_Size );
   {$Else}
    WriteLn( 'Size of __sigst_t is ', SizeOf( __sigset_t ) );
    WriteLn( 'Size of SigContext is ', SizeOf( SigContext ) );
    WriteLn( 'Size of SigAction is ', SizeOf( SigAction ) );
    WriteLn( 'Size of PThread_Attr_T is ', SizeOf( PThread_Attr_T ) );
    WriteLn( 'Size of RLimit is ', SizeOf( RLimit ) );
    WriteLn( 'Size of TimeVal is ', SizeOf( TimeVal ) );
    WriteLn( 'Size of RUsage is ', SizeOf( RUsage ) );
   {$EndIf} {CPU64}
   {$EndIf} {CPU32}
    If SizeOf( Sched_Param ) <> 4
      then
        RunError( Bad_Size );
{New}
    If SizeOf( PThread_Cond_T ) <> 48
      then
        RunError( Bad_Size );
    If SizeOf( PThread_CondAttr_T ) <> 4
      then
        RunError( Bad_Size );
   {$IfDef CPU32}
    If SizeOf( PThread_MutEx_T ) <> 24
      then
        RunError( Bad_Size );
    If SizeOf( _PThread_RWLock_T ) <> 32
      then
        RunError( Bad_Size );
    If SizeOf( PThread_MutExAttr_T ) <> 4
      then
        RunError( Bad_Size );
    If SizeOf( PThread_RWLockAttr_T ) <> 8
      then
        RunError( Bad_Size );
   {$Else}
   {$IfDef CPU64}
    If SizeOf( PThread_MutEx_T ) <> 48 {Uncertain}
      then
        RunError( Bad_Size );
    If SizeOf( _PThread_RWLock_T ) <> 64 {Uncertain}
      then
        RunError( Bad_Size );
    If SizeOf( PThread_MutExAttr_T ) <> 8
      then
        RunError( Bad_Size );
    If SizeOf( PThread_RWLockAttr_T ) <> 16
      then
        RunError( Bad_Size );
   {$Else}
    WriteLn( 'Size of PThread_MutEx_T is ', SizeOf( PThread_MutEx_T ) );
    WriteLn( 'Size of _PThread_RWLock_T is ', SizeOf( _PThread_RwLock_T ) );
    WriteLn( 'Size of PThread_MutExAttr_T is ', SizeOf( PThread_MutExAttr_T ) );
    WriteLn( 'Size of PThread_RWLockAttr_T is ', SizeOf( PThread_RWLockAttr_T ) );
   {$EndIf} {CPU64}
   {$EndIf} {CPU32}
    If SizeOf( PThread_BarrierAttr_T ) <> 4
      then
        RunError( Bad_Size );
   {$IfDef CPU32}
    If SizeOf( Off_T ) <> 4
      then
        RunError( Bad_Size );
    If SizeOf( PThread_Barrier_T ) <> 20
      then
        RunError( Bad_Size );
    If SizeOf( TimeSpec ) <> 8
      then
        RunError( Bad_Size );
   {$Else}
   {$IfDef CPU64}
    If SizeOf( Off_T ) <> 8
      then
        RunError( Bad_Size );
    If SizeOf( PThread_Barrier_T ) <> 32
      then
        RunError( Bad_Size );
    If SizeOf( TimeSpec ) <> 16
      then
        RunError( Bad_Size );
   {$Else}
    WriteLn( 'Size of Off_T is ', SizeOf( Off_T ) );
    WriteLn( 'Size of PThread_Barrier_T is ', SizeOf( PThread_Barrier_T ) );
    WriteLn( 'Size of TimeVal is ', SizeOf( TimeVal ) );
    WriteLn( 'Size of TimSpec is ', SizeOf( TimeSpec ) );
   {$EndIf} {CPU64}
   {$EndIf} {CPU32}
   {$IfDef PTrace}
    WriteOut( 'LinuxAPI started' );
   {$EndIf}
  End.


