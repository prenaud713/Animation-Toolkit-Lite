(*****************************************************************************

  Check CPU
    Unit version 4.43

  This unit is supplies information regarding the CPU(s) and memory in the
    system.

  How it works:
    Various function use the cpu's extended features to extract information
    about it/them.
    This unit attempts to poll the system for the number and type of CPU's in
    use.  This gives programs an advantage of knowing if multiple threads
    will allow it to take full advantage of additional cores.

  Features:
    Allows determination of CPU type.
    Attempts to determine number of CPUs (Cores) available.
    Allows determination of system memory. (to a point)
    Attempts to determine various CPU features.
    Attempts to determine CPU vender.
    Attempts to determine Operating system.

  Limitations:
    Haven't figured out yet how to get an accurate memory value for Win64.
    Can't yet count the CPUs available with ARM processors.
    Arm code is still in alpha stage.

  Warnings:
    Due to lack of available processors for testing purposes, not all
      features may be identified properly.
    Does not return total system memory properly when running on some
      operating systems, only what the OS allows to be returned.

  Notes:
    ARM processors appear to intentionally make identification difficult.
    I've learned that by trapping exceptions, I'm able to determine
      specific processor features, but it comes at a cost.

  Versions
    1.00 - original version derived from FastMath code.
    1.10 - Updated unit to support Free Pascal compiler.
    1.11 - Updated unit to work with BeOS & Linux. (Intel only)
    2.00 - Updated code for new processors & AMD64.
    3.00 - Updated code to include feature values.
    4.00 - Updated code for operating system and version number.
    4.10 - Updated code to identify Linux32 versus Linux64.
    4.11 - Updated code for tracing.
    4.20 - Updated code with more information routines, particually polling
           active cpus and physical system memory.
    4.21 - Changed code to deal with Virtual Pascal's dword to comp
           conversion issues.
    4.30 - Added various revisions.
    4.40 - New revisions to support Arm based processors.
    4.41 - Added code to test for various AVX-512 instruction support.
    4.42 - Minor changes for Speed Pascal/2 windows support.
    4.43 - Changes for identifying VFP on Arm64 machines.
    4.44 - Added Arm64 code.

  Authors:
    Paul Renaud - 2022-2024, 2020, 2015-2017, 1999-2003.

  Dedication:
    To Jesus the Christ.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    IBM OS/2, EComStation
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

Unit CheckCPU;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,E+,N+}  { Set unit up for overlay & Numeric coprocessor }
   {$EndIf}

    Type
     {$IfDef TurboPascal}
      Value_Type = LongInt;
     {$EndIf}
     {$IfDef SpeedPascal}
      Value_Type = LongWord;
     {$EndIf}
     {$IfDef VirtualPascal}
      Value_Type = Cardinal;
     {$EndIf}
     {$IfDef FreePascal}
      Value_Type = LongWord;
     {$EndIf}
     {$IfDef Delphi}
      Value_Type = LongInt;
     {$EndIf}
      Make_Array_Type = packed Array[ 0 .. 11 ] of Char;

    Const
     { These define various processor types }
      i8086 = 86;
      i8088 = 86;
      i80186 = 86;
      i80286 = 286;
      i80386 = 386;
      i80486 = 486;
      i80586 = 586;
      Pentium = 586;
      i80686mx = 686;
      PentiumMmx = 686;
      Pentium2 = 786;
      X86w3DNow = 1786;
      X86x64 = 2586;
      X86x64MMX = 2686;
      X86x64MMX3DNow = 2786;
     { These define various ARM type processors }
      ArmV1    = 101; {32bit}
      ArmV2    = 102;
      ArmV3    = 103;
      ArmV4    = 104;
      ArmV4T   = 105;
      ArmV5    = 106;
      ArmV5T   = 107;
      ArmV5TE  = 108;
      ArmV5TEJ = 109;
      ArmV6    = 110;
      ArmV6M   = 111;
      ArmV7A   = 112;
      ArmV7M   = 113;
      ArmV7R   = 114;
      ArmV7EM  = 115;
      ArmV80A  = 116; {64bit}
      ArmV80M  = 117;
      ArmV80R  = 118;
      ArmV81A  = 119;
      ArmV82A  = 120;
      ArmV83A  = 121;
      ArmV84A  = 122;
      ArmV85A  = 123;
      ArmV86A  = 124;
      ArmV87A  = 125;
      ArmV88A  = 126;
      ArmV90A  = 127;
      ArmV91A  = 128;
      ArmV92A  = 129;
      ArmV93A  = 130;
      ArmMax   = 199;
      ArmEnd   = 199;
      ArmUnknown = 200;

     { These constants define operating systems }
      MSDOS = 0;
      PCDOS = 0;
      OS2 = 1;
      BeOS = 2;
      Linux32 = 3;
      Windows32 = 4;
      Windows64 = 5;
      WindowsCE = 6;
      Linux64 = 7;
      Haiku32 = 8;
      Haiku64 = 9;

     { These constants define specific features }
      SSE_Level1   = 1;
      SSE_Level2   = 2;
      SSE_Level3   = 3;
      SSE_Level4_1 = 4;
      SSE_Level4_2 = 5;
      SSE_Level4A  = 6;
      AVX_Level1   = 1;
      AVX_Level2   = 2;

     { These are used for AVX512 features }
      AVX512_F            = 1;
      AVX512_DQ           = 2;
      AVX512_PF           = 4;
      AVX512_ER           = 8;
      AVX512_CD           = 16;
      AVX512_BW           = 32;
      AVX512_VL           = 64;
      AVX512_VBMI         = 128;
      AVX512_VBMI2        = 256;
      AVX512_VNNI         = 512;
      AVX512_BitALG       = 1024;
      AVX512_4VNNIW       = 2048;
      AVX512_4FMaps       = 4096;
      AVX512_VPopCntDQ    = 8192;
      AVX512_VP2Intersect = 16384;
      AVX512_Bf16         = 32768;

    Var
     { These variables are set depending on what the processor supports }
      Has_AVX512: LongInt;      {x86}
      SVE_Length: Word;
      Has_AVX,       { 0 .. 2 } {x86}
      Has_FMA,       { 0 .. 4 } {x86}
      Has_SSE,       { 0 .. 6 } {x86}
      Has_VFP,       { 0 .. 4 } {arm}
      Has_SVE,       { 0 .. 2 } {arm}
      VFP_D_Registers: Byte;    {arm}
      Has_87,                   {x86}
      Has_FPU,                  {arm}
      Has_MMX,                  {x86}
      Has_XOP,                  {x86}
      Has_IDiv,                 {arm}
      Has_MOps,                 {arm}
      Has_NEON,                 {arm}
      Has_F32MM,                {arm}
      Has_F64MM,                {arm}
      Has_3DNow,                {x86}
      Has_MMXExt,               {x86}
      Has_DotProd,              {arm}
      Hardware_FPU,             {arm}
      Has_3dNowExt,             {x86}
      Right_Alignment: Boolean; {arm}

(***********************************************************

  Function:  Get CPU type.

    This function returns a number cooresponding to the
    type of CPU the unit is running on.

    An 8086, 8088 or 80186 will return 86.
    An 80286 will return 286.
    An 80386 will return 386.
    An 80486sx or 80486dx will return 486.
    An 80586 or Pentium will return 586.
    An 80686mx or Pentium w/mmx will return 686.
    A Pentium II will return 786.
    A X86-3DNow processor will return 1786.
    A X86-64bit processor will return 2586
    A X86-64bit processor with MMX will return 2686
    A X86-64bit processor with MMX/3d-Now will return 2786.

    An unknown ARM processor will return 200.
    An ArmV4 processor will return 101.
    An ArmV4T processor will return 102.
    An ArmV5 processor will return 103.
    An ArmV5T processor will return 104.
    An ArmV5TE processor will return 105.
    An ArmV5TEJ processor will return 106.
    An ArmV6 processor will return 107.
    An ArmV6-M processor will return 108.
    An ArmV7-A processor will return 109
    An ArmV7-M processor will return 110.
    An ArmV7-R processor will return 111.
    An ArmV7E-M processor will return 112.
    An ArmV8-A processor will return 113.
    An ArmV8-M processor will return 114.
    An ArmV8-R processor will return 115.
    An ArmV8.1-A processor will return 116.
    An ArmV8.2-A processor will return 117.
    An ArmV8.3-A processor will return 118.
    An ArmV8.4-A processor will return 119.
    An ArmV8.5-A processor will return 120.
    An ArmV8.6-A processor will return 121.
    An ArmV8.7-A processor will return 122.
    An ArmV9.0-A processor will return 123.

***********************************************************)

    Function Get_CPU_Type: Word;

(***************************************

  Function:  Get number CPUs.

    This function returns the number of
    CPUs in the system.  On older
    systems, it can identify only if
    there are more than one.

      Note:
        This is NOT how many CPUs are
        actually active.

***************************************)

    Function Get_Number_CPUs: Word;

(***************************************

  Function:  Get Operating System.

    This function returns a number
    representing the current operating
    system.

    0 = Microsoft MS-DOS, PC-DOS or MDOS
    1 = IBM OS/2
    2 = BeOS
    3 = Linux 32
    4 = Microsoft Windows 32
    5 = Microsoft Windows 64
    6 = Microsoft Windows CE
    7 = Linux 64
    8 = Haiku 32
    9 = Haiku 64

***************************************)

    Function Get_Operating_System: LongInt;

(***************************************

  Function:  Get Operating System version.

    This function returns three numbers
    representing the current operating
    system version.

    Returned in Major is the major
      version.
    Returned in Minor is the minor
      version.
    Returned in Revision is the
      revision number.
    All values returned are zero if
      any error occured.

***************************************)

    Procedure Get_OS_Version( Var Major, Minor, Revision: LongInt );

(***************************************

  Function:  Get Real Memory.

    This function attempts to determine
    how much real memory the operating
    system has total.  It will most
    likely not be all available for
    program use of course.

***************************************)

    Function Get_Real_Memory: Comp;

(***************************************

  Function:  Get Active CPUs.

    This function attempts to determine
    how many CPUs the operating system
    is using.  This may not be the same
    as how many CPUs exist in the system
    as some operating system do not
    support multi-processors.  Also on
    some operating systems like BeOS,
    the active CPUs can be changed by
    the user at any time.  Therefore
    this routine will check the system
    at the time it's called, not when
    the program starts.

***************************************)

    Function Get_Active_CPUs: LongInt;

(***************************************

  Procedure:  Get CPU make..

    This procedure returns the cpu maker
    if it exists.  Note that any cpu
    prior to the 486 may not return
    a value.  In that case the value
    returned will be a bunch of zeros.

***************************************)

    Procedure Get_CPU_Make( Var Data: Make_Array_Type );

(***************************************

  Function:  Read CPUID.

     This function opens the CPUID
     operation to other units.  It
     returns false if the value passed
     in R1 isn't supported, otherwise
     true.
     This function doesn't support
     CPUID leafs that use ECX as input.

       For x86 compatible processors,
       R1 is EAx,
       R2 is EBx,
       R3 is ECx,
       R4 is EDx.

     Note: This function doesn't work
           with ARM processors.

***************************************)

    Function Read_CPUID( Var R1, R2, R3, R4: Value_Type ): Boolean;

{----------------------------------------------------------------------------}

  Implementation

    {$IfDef VirtualPascal}
     {&Optimize-}  { Turn off optimizations }
    {$EndIf} {VP}

   { Only supports Turbo Pascal versions 6+}
    {$IfDef TurboPascal}
     {$IfDef Ver50}
      This compiler version unsupported.
     {$Else}
     {$IfDef Ver40}
      This compiler version unsupported.
     {$EndIf} {4}
     {$EndIf} {5}
    {$EndIf} {TP}

   {$R-}  { Turn off range checking for this unit }

    Uses
     {$IfDef BeOS}
      BeKernel,
     {$EndIf} {BeOS}
     {$IfDef Linux}
     {$IfDef SpeedPascal}
      LinuxAPI,
     {$Else}
      Linux,
     {$IfDef FreePascal}
      BaseUnix,
     {$EndIf} {FP}
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      LinuxAPI,
     {$EndIf} {VP}
      DOS,
      StrngUtl,
     {$EndIf} {Lnx}
     {$IfDef MSDOS}
      DOS,
     {$EndIf}
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      BSEDos,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      DOSCalls,
     {$EndIf} {FP}
     {$EndIf} {OS2}
     {$IfDef WindowsAll}
     {$IfDef SpeedPascal}
      DOS,
      WinBase,
     {$Else}
      Windows,
     {$EndIf} {SP}
     {$EndIf} {Win}
      ECodes;

    Const
     { These are defined for OS/2 }
      QSV_Max_Path_Length = 1;
      QSV_Max_Text_Sessions = 2;
      QSV_Max_PM_Sessions = 3;
      QSV_Max_VMD_Sessions = 4;
      QSV_Boot_Drive = 5;
      QSV_Dyn_Pri_Variation = 6;
      QSV_Max_Wait = 7;
      QSV_Min_Slice = 8;
      QSV_Max_Slice = 9;
      QSV_Page_Size = 10;
      QSV_Version_Major = 11;
      QSV_Version_Minor = 12;
      QSV_Version_Revision = 13;
      QSV_MS_Count = 14;
      QSV_Time_Low = 15;
      QSV_Time_High = 16;
      QSV_TotPhySMem = 17;
      QSV_TotResMem = 18;
      QSV_TotAvailMem = 19;
      QSV_MaxPrMem = 20;
      QSV_MaxShMem = 21;
      QSV_Timer_Interval = 22;
      QSV_Max_Comp_Length = 23;
      QSV_Foreground_FS_Session = 24;
      QSV_Foreground_Process = 25;
      QSV_NumProcessors = 26;
      QSV_HaxHPrMem = 27;
      QSV_MaxHSrMem = 28;
      QSV_MaxProcesses = 29;
      QSV_VirtualAddressLimit = 30;
      QSV_Int10Enabled = 31;
      QSV_Max = QSV_Int10Enabled;

     { This defines the maximum elements in the array }
      Max_Array = 40;

     { These are codes used for reading the CPUID }
      CPU_Read1: LongInt = $80000001;
      CPU_Read2: LongInt = $80000008;

    Type
     { This defines the data array }
      Data_Array_Type = packed Array[ 1 .. Max_Array ] of Value_Type;

     {$IfDef VirtualPascal}
      Int64 = Comp;
     {$EndIf}

     {$IfDef SpeedPascal}
     {$IfDef WindowsAll}
      TSystemInfo = System_Info;
      TMemoryStatus = MemoryStatus;
     {$EndIf} {Win}
     {$EndIf} {SP}

    Var
     { These are used internally }
      My_CPU_Type,
      My_CPU_Number: Word;
      Max,
      MaxE: LongInt;
      My_CPU_Make: packed Array[ 1 .. 3 ] of LongInt;
      My_Memory_Amount: Comp;
     {$IfDef Arm}
      UniProcessor: Boolean;  {$ModeSwitch Exceptions+}
     {$Else}
      HyperThreading: Boolean;  { This will be set if the CPU has hyper-threading }
     {$EndIf} {Arm}


{----------------------------------------------------------------------------}

(*************************************************

  Function: Internal test processor 86.

    This function performs a series of tests on
    the microprocessor running it's code.  It
    returns a different value depending on the
    processor class.

    An 8086, 8088 or 80186 will return 86.
    An 80286 will return 286.
    An 80386 will return 386.
    An 80486sx or 80486dx will return 486.
    An 80586 or Pentium will return 586.
    An 80686mx or Pentium w/mmx will return 686.
    A Pentium III will return 786.
    A 3d-Now processor will return 1786.

*************************************************)

    Function Internal_Test_Processor86: Word;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
       { Test for 80386 class processor }
        PushFD
        Pop EAx
        Mov ECx, EAx
        XOr EAx, $40000
        Push EAx
        PopFD
        PushFD
        Pop EAx
        XOr EAx, ECx        { can't toggle AC bit, CPU = 80386 }
        JZ !Is_80386
       { Test for 80486 class processor }
        Push ECx
        PopFD
        Mov EAx, ECx
        XOr EAx, $200000    { flip ID bit in EFLAGS }
        Push EAx
        PopFD
        PushFD
        Pop EAx
        XOr EAx, ECx        { can't toggle ID bit, CPU = 80486 }
        JE !Is_80486
       { Test for pentium class processor }
        Mov EAx, 1          { Specify a request for feature information }
       {CPUId} Dw $A20F     { Get CPU information }
        Test EDx, $100000   { Test for MMX instructions }
        JNZ !Is_80586
       { Test for pentium with MMX instructions }
        Test EDx, $400000   { Test for SSIMD instructions }
        JNZ !Is_80586MMX
       { Test for pentium III with SIMD instructions }
        Mov EAx, $80000000  { Test for extended functions }
       {CPUId} Dw $A20F
        Cmp EAx, $80000000
        JBE !Is_80586SSIMD
       { Test for processor with 3dnow instructions }
        Mov EAx, $80000001
       {CPUId} Dw $A20F
        Test EDx, $80000000
        JZ !Is_80586MMX
        !Is_80586_3DNow:
        Mov EAx, 1786
        Jmp !Done
        !Is_80586SSIMD:
        Mov EAx, 786
        Jmp !Done
        !Is_80586MMX:
        Mov EAx, $80000000  { Test for extended functions }
       {CPUId} Dw $A20F
        Cmp EAx, $80000000
        JBE !Is_80586SSIMD
        Mov EAx, 686
        Jmp !Done
        !Is_80586:
        Mov EAx, 586
        Jmp !Done
        !Is_80486:
        Mov EAx, 486
        Jmp !Done
        !Is_80386:
        Mov EAx, 386
        !Done:
      End;
     {$Else}
      Asm
        Push EBx
        Push ECx
        Push EDx
        Push EDi
        Push ESi
       { Test for 80386 class processor }
        PushFD
        Pop EAx
        Mov ECx, EAx
        XOr EAx, $40000
        Push EAx
        PopFD
        PushFD
        Pop EAx
        XOr EAx, ECx        { can't toggle AC bit, CPU = 80386 }
        JZ @Is_80386
       { Test for 80486 class processor }
        Push ECx
        PopFD
        Mov EAx, ECx
        XOr EAx, $200000    { flip ID bit in EFLAGS }
        Push EAx
        PopFD
        PushFD
        Pop EAx
        XOr EAx, ECx        { can't toggle ID bit, CPU = 80486 }
        JE @Is_80486
       { Test for pentium class processor }
        Mov EAx, 1          { Specify a request for feature information }
       {CPUId} Dw $A20F     { Get CPU information }
        Test EDx, $100000   { Test for MMX instructions }
        JNZ @Is_80586
       { Test for pentium with MMX instructions }
        Test EDx, $400000   { Test for SSIMD instructions }
        JNZ @Is_80586MMX
       { Test for pentium III with SIMD instructions }
        Mov EAx, $80000000  { Test for extended functions }
       {CPUId} Dw $A20F
        Cmp EAx, $80000000
        JBE @Is_80586SSIMD
       { Test for processor with 3Dnow instructions }
        Mov EAx, $80000001
       {CPUId} Dw $A20F
        Test EDx, $80000000
        JZ @Is_80586MMX
        @Is_80586_3DNow:
        Mov EAx, 1786
        Jmp @Done
        @Is_80586SSIMD:
        Mov EAx, 786
        Jmp @Done
        @Is_80586MMX:
        Mov EAx, $80000000  { Test for extended functions }
       {CPUId} Dw $A20F
        Cmp EAx, $80000000
        JBE @Is_80586SSIMD
        Mov EAx, 686
        Jmp @Done
        @Is_80586:
        Mov EAx, 586
        Jmp @Done
        @Is_80486:
        Mov EAx, 486
        Jmp @Done
        @Is_80386:
        Mov EAx, 386
        @Done:
        Pop ESi
        Pop EDi
        Pop EDx
        Pop ECx
        Pop EBx
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Var
        Stack_Storage: Word;
        Stuff: LongInt;
      Asm
        Mov Stack_Storage, SP         { save current stack pointer }
        And SP, $FFFC                 { align stack to avoid AC fault } {not 3}
       { Test for 8088/ 8086 class processor }
        PushF
        Pop Bx
        And Bx, $0FFF                 { Clear bits 12 - 15 }
        Push Bx
        PopF
        PushF
        Pop Ax
        And Ax, $F000                 { If bits 12-15 are set, CPU = 8086/8088 }
        Cmp Ax, $F000
        JZ @Is_8086
       { Test for 80286 class processor }
        Or Bx, $F000                  { Try to set flag bits 12-15 }
        Push Bx
        PopF
        PushF
        Pop Ax
        And Ax, $F000                 { If bits 12-15 are cleared, CPU = 80286 }
        JZ @Is_80286
       { Test for 80386 class processor }
        Db $66; PushF
        Db $66; Pop Ax
        Db $66; Mov Cx, Ax
        Db $66, $35; Dd $40000
        Db $66; Push Ax
        Db $66; PopF
        Db $66; PushF
        Db $66; Pop Ax
        Db $66; XOr Ax, Cx            { can't toggle AC bit, CPU = 80386 }
        JZ @Is_80386
       { Test for 80486 class processor }
        Db $66; Push Cx
        Db $66; PopF
        Db $66; Mov Ax, Cx
        Db $66, $35; Dd $200000       { flip ID bit in EFLAGS }
        Db $66; Push Ax
        Db $66; PopF
        Db $66; PushF
        Db $66; Pop Ax
        Db $66; XOr Ax, Cx            { can't toggle ID bit, CPU = 80486 }
        JE @Is_80486
       { Test for Pentium class processor }
        Db $66; Db $B8; Dd $1
        Dw $A20F                      { Get CPU information }
        Db $66; Dw $C2F7; Dd $100000  { Test for MMX instructions }
        JNZ @Is_80586
       { Test for pentium with MMX instructions }
        Db $66; Dw $C2F7; Dd $400000  { Test for SSIMD instructions }
        JNZ @Is_80586MMX
       { Test for pentium III with SIMD instructions }
        Db $66; Db $B8; Dd $80000000  { Test for extended functions }
        Dw $A20F
        Db $66; Db $3D; Dd $80000000
        JBE @Is_80586SSIMD
       { Test for processor with 3dnow instructions }
        Db $66; Db $B8; Dd $80000001
        Dw $A20F
        Db $66; Db $A9; Dd $80000000
        JZ @Is_80586MMX
        @Is_80586_3DNow:
        Mov Ax, 1786
        Jmp @Done
        @Is_80586SSIMD:
        Mov Ax, 786
        Jmp @Done
        @Is_80586MMX:
        Db $66; Db $B8; Dd $80000000  { Test for extended functions }
        Dw $A20F
        Db $66; Db $3D; Dd $80000000
        JBE @Is_80586SSIMD
        Mov Ax, 686
        Jmp @Done
        @Is_80586:
        Mov Ax, 586
        Jmp @Done
        @Is_80486:
        Mov Ax, 486
        Jmp @Done
        @Is_80386:
        Mov Ax, 386
        Jmp @Done
        @Is_80286:
        Mov Ax, 286
        Jmp @Done
        @Is_8086:
        Mov Ax, 86
        @Done:
        Mov SP, Stack_Storage
      End;
     {$Else}
     {$IfDef AMD64}
      Assembler;
      Asm
        Push RBx
        Push RCx
        Push RDx
        Push RDi
        Push RSi
       { Test for pentium class processor }
        Mov RAx, 1          { Specify a request for feature information }
        CPUId               { Get CPU information }
        Test EDx, $100000   { Test for MMX instructions }
        JNZ @Is_80586
       { Test for pentium with MMX instructions }
        Test EDx, $400000   { Test for SSIMD instructions }
        JNZ @Is_80586MMX
       { Test for pentium III with SIMD instructions }
        Mov RAx, $80000000  { Test for extended functions }
        CPUID
        Cmp EAx, $80000000
        JBE @Is_80586SSIMD
       { Test for processor with 3DNow instructions }
        Mov RAx, $80000001
        CPUId
        Test EDx, $80000000
        JZ @Is_80586MMX
        @Is_80586_3DNow:
        Mov RAx, 1786
        Jmp @Done
        @Is_80586SSIMD:
        Mov RAx, 786
        Jmp @Done
        @Is_80586MMX:
        Mov RAx, $80000000  { Test for extended functions }
        CPUId
        Cmp EAx, $80000000
        JBE @Is_80586SSIMD
        Mov RAx, 1686
        Jmp @Done
        @Is_80586:
        Mov RAx, 1586
        Jmp @Done
        @Done:
        Pop RSi
        Pop RDi
        Pop RDx
        Pop RCx
        Pop RBx
      End;
     {$Else}
      Begin
        Internal_Test_Processor86 := 0;
      End;
     {$EndIf} {AMD64}
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(*************************************************

  Function: Internal test processor Arm.

    This function performs a series of tests for
    the ARM microprocessor running it's code.  It
    returns a different value depending on the
    processor class.  The values returned are
    pre-defined.

*************************************************)

    Function Internal_Test_ProcessorArm: Word;
      Const
        File_Name = '/proc/cpuinfo';
      Var
       {$IfDef Arm64}
        Hold: Int64;
       {$Else}
        Hold: LongInt;
       {$EndIf}
        Variant,
        PartNum,
        Revision,
        Implementer,
        Architecture: Integer;
        Feat_FPDP,
        Feat_FPSP,
        Feat_SIMD,
        Feat_Swap,
        Feat_ASIMD,
        Feat_Divide,
        Feat_Extend,
        Feat_CoProcessor: Byte;
        Feat_SB,
        Feat_DIT,
        Feat_ECV,
        Feat_FHM,
        Feat_RAS,
        Feat_RDM,
        Feat_MOps,
        Feat_CSV2,
        Feat_CSV3,
        Feat_FCMA,
        Feat_SHA1,
        Feat_SHA3,
        Feat_AMUv1,
        Feat_CRC32,
        Feat_JSCvt,
        Feat_SHA256,
        Feat_SHA512,
        Feat_AMUv1p1,
        Feat_SpecRes,
        Feat_Jazelle,
        Feat_RASV1p1,
        Feat_AA32BF16,
        Feat_AA32I8MM,
        Feat_CSV2_1p1: Boolean;
       {$IfDef Linux}
        Infile: Text;
        Data: String;
       {$EndIf}
       {$IfDef Arm64}
        Has_APA,
        Has_API,
        Feat_APA3: Byte;
        Has_PacImp,
        Feat_FP,
        Feat_XS,
        Feat_AES,
        Feat_DGH,
        Feat_DPB,
        Feat_HBC,
        Feat_LSE,
        Feat_Rng,
        Feat_SM3,
        Feat_SM4,
        Feat_TME,
        Feat_BF16,
        Feat_DPB2,
        Feat_EPac,
        Feat_FPac,
        Feat_I8MM,
        Feat_LS64,
        Feat_WFxT,
        Feat_EBF16,
        Feat_FlagM,
        Feat_LRCPC,
        Feat_PAuth,
        Feat_PMull,
        Feat_RPRES,
        Feat_FlagM2,
        Feat_LS64_V,
        Feat_LRCPC2,
        Feat_PacImp,
        Feat_PAuth2,
        Feat_TLBIOS,
        Feat_AdvSIMD,
        Feat_FrIntTS,
        Feat_TLBIRange,
        Feat_PacQarma3,
        Feat_PacQarma5,
        Feat_FPacCombine,
        Feat_LS64_AccData,
        Feat_ConstPACField: Boolean;
       {$EndIf} {Arm64}

     (* This sub-function reads in cpu info provided by Linux *)
      Procedure Read_CPU_Info;
        Var
          Position,
          My_Result: Word;
        Begin
         {$IfDef Linux}
          Position := Pos( 'implementer', Data );
          If Position <> 0
            then
              Begin
               { Back of the string contains the implementer }
                Position := Pos( ':', Data );
                If Position <> 0
                  then
                    Begin
                      Delete( Data, 1, Position );
                      My_Result := Hex_Value( Data, Implementer );
                      Exit;
                    End;
              End;
          Position := Pos( 'architecture', Data );
          If Position <> 0
            then
              Begin
               { Back of the string contains the architecture }
                Position := Pos( ':', Data );
                If Position <> 0
                  then
                    Begin
                      Delete( Data, 1, Position );
                      My_Result := Hex_Value( Data, Architecture );
                      Exit;
                    End;
              End;
          Position := Pos( 'variant', Data );
          If Position <> 0
            then
              Begin
               { Back of the string contains the variant }
                Position := Pos( ':', Data );
                If Position <> 0
                  then
                    Begin
                      Delete( Data, 1, Position );
                      My_Result := Hex_Value( Data, Variant );
                      Exit;
                    End;
              End;
          Position := Pos( 'part', Data );
          If Position <> 0
            then
              Begin
               { Back of the string contains the part }
                Position := Pos( ':', Data );
                If Position <> 0
                  then
                    Begin
                      Delete( Data, 1, Position );
                      My_Result := Hex_Value( Data, PartNum );
                      Exit;
                    End;
              End;
          Position := Pos( 'revision', Data );
          If Position <> 0
            then
              Begin
               { Back of the string contains the revision }
                Position := Pos( ':', Data );
                If Position <> 0
                  then
                    Begin
                      Delete( Data, 1, Position );
                      My_Result := Hex_Value( Data, Revision );
                      Exit;
                    End;
              End;
         {$EndIf} {Lnx}
        End;

     (* This sub-function reads in CPU features provided by Linux *)
      Procedure Read_Features;
        Var
          Position: Word;
        Begin
         {$IfDef Linux}
         { We'll look at the various flags }
          Position := Pos( ' 26bit', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has 26bit wide address space' );
              End;
          Position := Pos( ' java', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor supports jazelle' );
                Feat_Jazelle := True;
              End;
          Position := Pos( ' asimd', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor features advanced SIMD extentions' );
                Feat_ASIMD := 1;
                Feat_SIMD := 2;
{new}
                Has_VFP := 3;
                Has_Neon := True;
                VFP_D_Registers := 32;
               { Also, note the processor is most likely a 64-bit machine }
{new}
              End;
          Position := Pos( ' lpae', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor supports Large Physical Address Extension' );
                {Feat_LPA := True;}
              End;
          Position := Pos(  'thumb', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor supports thumb (16-bit) instructions' );
              End;
          Position := Pos( ' thumbee', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor had ThumbEE instructions' );
              End;
          Position := Pos( ' swp', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has swap instructions' );
                Feat_Swap := 1;
              End;
          Position := Pos( ' half', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has half word instructions' );
              End;
          Position := Pos( ' fastmult', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Fast multiply instructions' );
              End;
          Position := Pos( ' fpa', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Floating Point acceleration' );
                Has_FPU := True;
              End;
          Position := Pos( ' edsp', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has DSP extensions' );
              End;
          Position := Pos( ' iwmmxt', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has SIMD instructions' );
                If Feat_SIMD = 0
                  then
                    Feat_SIMD := 1;
              End;
          Position := Pos( ' tls', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has TLS register' );
              End;
         { Check for VFP levels }
          Position := Pos( ' vfp', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has vector floating point coprocessor' );
                Has_VFP := 1;
                VFP_D_Registers := 16;
              End;
          Position := Pos( ' vfpd32', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has 32 Vector floating point coprocessor registers' );
                VFP_D_Registers := 32;
              End;
          Position := Pos( ' vfpv3', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Vector floating point coprocessor level 3' );
                Has_VFP := 3;
                VFP_D_registers := 32;
              End;
          Position := Pos( ' vfpv3d16', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Vector floating point coprocessor level 3 reduced' );
                Has_VFP := 3;
                VFP_D_Registers := 16;
              End;
          Position := Pos( ' vfpv4', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Vector floating point coprocessor level 4' );
                Has_VFP := 4;
                VFP_D_Registers := 32;
              End;
          Position := Pos( ' vfpv4d16', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Vector floating point coprocessor level 4 reduced' );
                Has_VFP := 4;
                VFP_D_Registers := 16;
              End;
          Position := Pos( ' vfpv5d16m', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor has Vector floating point coprocessor level 5' );
                Has_VFP := 5;
                VFP_D_Registers := 16;
              End;
          Position := Pos( ' neon', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor features neon extentions' );
(*
               {$IfDef ARM32}
                Try
                  Asm
                    EOR R0, R0, R0
                   {$IfDef Old}
                    VMRS R0, FPSID
                   {$Else}
                    .Long 0x100AF0EE
                   {$EndIf}
                    StR R0, Hold
                  End;
                Except
                  Hold := 0;
                End;
                { Implementation defined revision number is Hold and $F }
                { Implementation defined variant number is ( Hold shr 4 ) and $F }
                { Implementation defined part number is ( Hold shr 8 ) and $FF }
                { Sub architecture version number is ( Hold shr 16 ) and $3F }
                { Neon hardware/software implementation is ( Hold shr 23 ) and $1 }
                { Implementer code is ( Hold shr 24 ) }
               {$EndIf} {ARM32}
*)
                If Feat_SIMD = 0
                  then
                    Feat_SIMD := 1;
                If Feat_ASIMD = 0
                  then
                    Feat_SIMD := 2;
                Has_Neon := True;
                VFP_D_Registers := 32;
              End;
          Position := Pos( ' idiva', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'SDiv & UDiv hardware division in ARM mode' );
                Feat_Divide := Feat_Divide or 2;
              End;
          Position := Pos( ' idivt', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'SDiv & UDiv hardware division in thumb mode' );
                Feat_Divide := Feat_Divide or 1;
              End;
          Position := Pos( ' lpae', Data );
          If Position <> 0
            then
              Begin
                WriteLn( 'Processor supports Large Physical Address Extension' );
              End;
          Position := Pos( ' sha1', Data );
          If Position <> 0
            then
              Feat_SHA1 := True;
          Position := Pos( ' sha2', Data );
          If Position <> 0
            then
              Feat_SHA256 := True;
          Position := Pos( ' sha3', Data );
          If Position <> 0
            then
              Feat_SHA3 := True;
          Position := Pos( ' sha512', Data );
          If Position <> 0
            then
              Feat_SHA512 := True;
          Position := Pos( ' crc32', Data );
          If Position <> 0
            then
              Feat_CRC32 := True;
         {$IfDef ARM64}
          Position := Pos( ' aes', Data );
          If Position <> 0
            then
              Feat_AES := True;
          Position := Pos( ' sm3', Data );
          If Position <> 0
            then
              Feat_SM3 := True;
          Position := Pos( ' sm4', Data );
          If Position <> 0
            then
              Feat_SM4 := True;
         {$EndIf} {Arm64}
          Position := Pos( ' pmull{2}', Data );

         {$EndIf} {Lnx}
        End;

      Var
        CPU_Maker: Make_Array_Type absolute My_CPU_Make;
        Float1: Single;
        My_Result: LongInt;
        Count,
        Position,
        Processor: Word;
      Begin
       { Initialize variables }
        Count := 0;
        PartNum := 0;
        Processor := 0;
        Variant := 0;
        Revision := 0;
        Feat_FPDP := 0;
        Feat_FPSP := 0;
        Feat_SIMD := 0;
        Feat_Swap := 0;
        Feat_ASIMD := 0;
        Implementer := 0;
        Feat_Divide := 0;
        Feat_Extend := 0;
        Architecture := 0;
        Feat_CoProcessor := 0;
        VFP_D_Registers := 0;
        Feat_SB := False;
        Feat_DIT := False;
        Feat_ECV := False;
        Feat_FHM := False;
        Feat_RAS := False;
        Feat_RDM := False;
        Feat_CSV2 := False;
        Feat_CSV3 := False;
        Feat_FCMA := False;
        Feat_MOps := False;
        Feat_SHA1 := False;
        Feat_SHA3 := False;
        Feat_AMUv1 := False;
        Feat_CRC32 := False;
        Feat_JSCvt := False;
        Feat_SHA256 := False;
        Feat_SHA512 := False;
        Feat_AMUv1p1 := False;
        Feat_SpecRes := False;
        Feat_Jazelle := False;
        Feat_RASV1p1 := False;
        Feat_AA32BF16 := False;
        Feat_AA32I8MM := False;
        Feat_CSV2_1p1 := False;
       {$IfDef Arm64}
        Has_APA := 0;
        Has_API := 0;
        Feat_APA3 := 0;
        Has_PacImp := False;
        Feat_FP := False;
        Feat_XS := False;
        Feat_AES := False;
        Feat_DGH := False;
        Feat_DPB := False;
        Feat_HBC := False;
        Feat_LSE := False;
        Feat_Rng := False;
        Feat_SM3 := False;
        Feat_SM4 := False;
        Feat_TME := False;
        Feat_BF16 := False;
        Feat_DPB2 := False;
        Feat_EPac := False;
        Feat_FPac := False;
        Feat_I8MM := False;
        Feat_LS64 := False;
        Feat_WFxT := False;
        Feat_EBF16 := False;
        Feat_FlagM := False;
        Feat_LRCPC := False;
        Feat_PAuth := False;
        Feat_PMull := False;
        Feat_RPRES := False;
        Feat_FlagM2 := False;
        Feat_LS64_V := False;
        Feat_LRCPC2 := False;
        Feat_PacImp := False;
        Feat_PAuth2 := False;
        Feat_TLBIOS := False;
        Feat_AdvSIMD := False;
        Feat_FrIntTS := False;
        Feat_TLBIRange := False;
        Feat_PacQarma3 := False;
        Feat_PacQarma5 := False;
        Feat_FPacCombine := False;
        Feat_LS64_AccData := False;
        Feat_ConstPACField := False;
       {$EndIf} {Arm64}
        CPU_Maker := 'XXXXXXXXXXXX';
{ This function's code is mostly untested }
       {$IfDef Arm}

       {$IfDef Linux}
        { This method polls the operating system for these values }
        Assign( Infile, File_Name );
       {$I-} { Disable I/O error checking }
        Reset( Infile );
        My_Result := IOResult;
        Try
          While ( not EOF( Infile ) ) and ( My_Result = 0 ) do
            Begin
             { Read line from the system }
              ReadLn( Infile, Data );
              My_Result := IOResult;
              If My_Result = 0
                then
                  Begin
                   { Check for the feature flags }
                    Position := Pos( 'Features', Data );
                    If Position <> 0
                      then
                        Begin
                          Read_Features;
                          Inc( Count );
                          If Count > 1
                            then
                              UniProcessor := False;
                        End;
                   { Check for processor version }
                    Position := Pos( ' ARMv1', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV1' );
                          Processor := ArmV1;
                          Right_Alignment := False;
                        End;
                    Position := Pos( ' ARMv2', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV2' );
                          Processor := ArmV2;
                          Right_Alignment := False;
                        End;
                    Position := Pos( ' ARMv3', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV3' );
                          Processor := ArmV3;
                          Right_Alignment := False;
                        End;
                    Position := Pos( ' ARMv4', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV4' );
                          Processor := ArmV4;
                          Right_Alignment := False;
                        End;
                    Position := Pos( ' ARMv5', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV5' );
                          Processor := ArmV5;
                          Right_Alignment := False;
                        End;
                    Position := Pos( ' ARMv6', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV6' );
                          Processor := ArmV6;
                          Right_Alignment := True; { possibly false }
                        End;
                    Position := Pos( ' ARMv7', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV7' );
                          Processor := ArmV7A;
                          Right_Alignment := True;
                        End;
                    Position := Pos( ' ARMv8', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV8' );
                          Processor := ArmV80A;
                          Right_Alignment := True;
                        End;
                    Position := Pos( ' ARMv9', Data );
                    If Position <> 0
                      then
                        Begin
                          WriteLn( 'Processor is ArmV9' );
                          Processor := ArmV90A;
                          Right_Alignment := True;
                        End;
                   { Check for CPU features }
                    Position := Pos( 'CPU', Data );
                    If Position <> 0
                      then
                        Read_CPU_Info;
                   { Check for additional processors }
                    Position := Pos( 'processor', Data );
                    If Position <> 0
                      then
                        Inc( My_CPU_Number );
                  End;
            End;
        Finally
          Close( Infile );
        End;
       {$I+} { Reenable I/O error checking }
{new}
       { Test for integer division }
        Try
         {$IfDef Arm32}
          Asm
            Mov R0, #100
            Mov R1, #10
            SDiv R0, R0, R1
            StR R0, My_Result
          End [ 'R0', 'R1' ];
         {$Else}
         {$IfDef Arm64}
{Untested alpha code}
          Asm
            Mov X0, #100
            Mov X1, #10
            SDiv X0, X0, X1
            StR W0, My_Result
          End [ 'X0', 'X1' ];
         {$Else}
          Unfinished.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
          If My_Result = 10
            then
              Feat_Divide := Feat_Divide or 2;
        Except
          Feat_Divide := Feat_Divide and 1;
        End;
{new}

       {$Else}

       (* These tests would be depended upon if the operating system wasn't Linux *)

       {$IfDef Arm32}
        Right_Alignment := False;
       { Test to rule out a version 1 processor }
        Try
         { There is no multiply instruction in the ARM version 1 processor }
          Asm
            Mov R0, #2
            Mul R1, R0, R0
          End [ 'R0', 'R1' ];
        Except
         { If an exception is generated, it must be an ArmV1 processor }
          Processor := ArmV1;
        End;
       { If the processor is already identified, we needn't go any further }
        If Processor <> 0
          then
            Begin
              Internal_Test_ProcessorArm := Processor;
              Exit;
            End;
       { Test to rule out a version 2 processor }
        Try
         { There is no SWP instruction in the ARM version 2 processor }
          Asm
            Mov R0, #0
            AdR R1, Hold
            Swp R0, R0, [ R1 ]
          End [ 'R0', 'R1' ];
        Except
         { If an exception was generated, it must be an ArmV2 processor }
          Processor := ArmV2;
        End;
       { If the processor is already identified, we needn't go any further }
        If Processor <> 0
          then
            Begin
              Internal_Test_ProcessorArm := Processor;
              Exit;
            End;
       { Test to rule out a version 3 processor }
        Try
          Asm
           { There is no CPSR register in a version 2as ARM processor }
            EOr R0, R0, R0
            .Long 0xE10F0000  (* MRS R0, CPSR - verified *)
            StR R0, Hold
          End [ 'R0' ];
        Except
         { If an exception was generated, it must be an ArmV3 processor }
          Processor := ArmV3;
        End;
       { If the processor is already identified, we needn't go any further }
        If Processor <> 0
          then
            Begin
              Internal_Test_ProcessorArm := Processor;
              Exit;
            End;
       { If this value is 0, it's little endian, otherwise it's big endian }
        Byte_Order := ( Hold shr 9 ) and $1;
       { There are no version 4 & 5 processors }

       { Test for a version 3M processor }
        Try
          Asm
           { Test for extended multiply instructions }
            Mov R2, #1
            UMulL R0, R1, R2, R2
          End [ 'R0', 'R1', 'R2' ];
        Except
          Processor := ArmV6;
        End;
       { Test for a version 4 processor }
        Try
          Asm
           { Test for halfworld load and stores }
            LdRH R0, PartNum
          End [ 'R0' ];
        Except
          Processor := ArmV6M;
        End;
       { Test for a version 5 processor }
        Try
          Asm
           { Test for count leading zeros instruction }
            CLZ R0, R0
          End [ 'R0' ];
        Except
          Processor := ArmV7A;
        End;
       {$EndIf} {Arm32}

(* While most of these tests would truly be useful,
   they also require an elevated execution level.

        Try
          Hold := 0;
         {$IfDef Arm32} { From G8.2.112 }
          Asm
            Mov R0, #0
            MRS R0, MIDR
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.100 }
          Asm
            Mov R0, #0
            MRS X0, MIDR_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Implementer  := ( ( Hold shr 24 ) and $FF;
        Variant      := ( ( Hold shr 20 ) and $F;
        Architecture := ( ( Hold shr 16 ) and $F;
        PartNum      := ( Hold shr 4 ) and $FFF;
        Revision     := Hold and $F;
*)

       {$EndIf} {Lnx}

        If Processor = 0
          then
            Begin
              Case Architecture of
                0:
                  Processor := ArmUnknown;
                1: { Armv4 }
                  Processor := ArmV4;
                2: { Armv4T }
                  Processor := ArmV4T;
                3: { Armv5 }
                  Processor := ArmV5;
                4: { Armv5T }
                  Processor := ArmV5T;
                5: { Armv5TE }
                  Processor := ArmV5TE;
                6:{ Armv5TEJ }
                  Processor := ArmV5TEJ;
                7: { Armv6 }
                  Processor := ArmV6;
                else
                  Processor := ArmUnknown;
              End; {case}
             {$IfDef Arm64}
              Processor := ArmV80A;  { Minimum for 64-bit ARM code }
             {$EndIf}
           End;

        Case Implementer of
          0:
            Begin
             { Software use }
              CPU_Maker := 'Software Use';
            End;
          $41:
            Begin
             { Arm Limited }
              CPU_Maker := 'ARM Limited ';
            End;
          $42:
            Begin
             { Broadcom Corporation }
              CPU_Maker := 'BroadcomCorp';
            End;
          $43:
            Begin
             { Cavium Inc }
              CPU_Maker := 'Cavium Inc  ';
            End;
          $44:
            Begin
             { Digital Equipment Corporation }
              CPU_Maker := 'DigitalEquip';
            End;
          $46:
            Begin
             { Fujitsu Ltd }
              CPU_Maker := 'Fujitsu Ltd ';
            End;
          $49:
            Begin
             { Infineon Technologiies AG }
              CPU_Maker := 'InfineonTech';
            End;
          $4D:
            Begin
             { Motorola or Freescale Semiconductor Inc }
              CPU_Maker := 'Motorola    ';
            End;
          $4E:
            Begin
             { NVIDIA Corporation }
              CPU_Maker := 'NVIDIA Corp ';
            End;
          $50:
            Begin
             { Applied Micro Circuits Corporation }
              CPU_Maker := 'AppliedMicro';
            End;
          $51:
            Begin
             { Qualcomm Inc }
              CPU_Maker := 'QualcommInc ';
            End;
          $56:
            Begin
             { Marvell International Ltd }
              CPU_Maker := 'MarvellIntLd';
            End;
          $69:
            Begin
             { Intel Corporation }
              CPU_Maker := 'IntelCorp   ';
            End;
          $C0:
            Begin
             { Ampere Computing }
              CPU_Maker := 'AmpereComput';
            End;
          else
            Begin
              CPU_Maker := 'Unknown     ';
            End;
        End; {case}
       { Test for uniprocessor }
(* Again, this code would require an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.113 }
          Asm
            EOr R0, R0, R0
            MRS R0, MPIDR
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.101 }
          Asm
            EOr X0, X0, X0
            MRS X0, MPIDR_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Uniprocessor := ( ( Hold shr 30 ) and $1 ) <> 0;
*)
       { Test for a floating point register }
       {$IfDef Arm32}
        Try
          Hold := 0;
         { Read FPU status register }
          Asm
            EOr R0, R0, R0
            .Long 0xEE300110  (* RFS R0 *) (* this value hasn't yet been verified *)
            StR R0, Hold
          End [ 'R0' ];
        Except
          Hold := 0;
        End;
        Hardware_FPU := ( ( Hold shr 31 ) and $1 ) <> 0;
       {$Else}
       {$IfDef Arm64}
        Hardware_FPU := True;
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
(*
       { Test for floating point support }
        Try
          Float1 := -2.0;
          Point := Addr( Float );
          Asm
            LdR R0, Point
            LdFS F0, [ R0 ]
            AbsS F0, F0
            StFS F0, [ R0 ]
          End [ 'R0', 'F0' ];
          Has_FPU := Float1 = 2.0;
        Except
          Has_FPU := False;
        End;
*)
       { Test for floating point instructions }
(* Again, this code would require an elevated execution level.
        Try
          Hold := 0;
         {$IfDef Arm32} { From G8.2.115 }
          Asm
            EOr R0, R0, R0
            MRS R0, MVFR0
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.102 }
          Asm
            EOr X0, X0, X0
            MRS X0, MVFR0_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_FPRound  := ( ( Hold shr 28 ) and $F ) > 0;
        Feat_FPShVec  := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_FPSqrt   := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_FPDivide := ( ( Hold shr 16 ) and $F ) > 0;
        Feat_FPTrap   := ( ( Hold shr 12 ) and $F ) > 0;
        Feat_FPDP     := ( Hold shr 8 ) and $F;
        Feat_FPSP     := ( Hold shr 4 ) and $F;
        Feat_ASIMD    := Hold and $F;
*)

       { Test for divide / Coprocessors }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.85 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_ISAR0
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.74 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_ISAR0_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_Divide      := ( Hold shr 24 ) and $F;
        Feat_CoProcessor := ( Hold shr 16 ) and $F;
        Feat_BitField    := ( Hold shr 8 ) and $F;
        Feat_BitCount    := ( Hold shr 4 ) and $F;
        Feat_Swap        := Hold and $F;

*)
       { Test for Jazell, Extend & Endian }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.86 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_ISAR1
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.75 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_ISAR1_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_Jazelle := ( ( Hold shr 28 ) and $F ) > 0;
        Feat_Extend  := ( Hold shr 12 ) and $F;
        Feat_Endian := ( Hold and $F ) > 0;
*)
       { Test for SIMD }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.88 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_ISAR3
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.77 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_ISAR3_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_SIMD := ( Hold shr 4 ) and $F;
*)
       { Test for FCMA & RDM }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.90 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_ISAR5
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.79 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_ISAR5_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_FCMA   := ( ( Hold shr 28 ) and $F ) > 0;
        Feat_RDM    := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_CRC32  := ( ( Hold shr 16 ) and $F ) > 0;
        Feat_SHA256 := ( ( Hold shr 12 ) and $F ) > 0;
        Feat_SHA1   := ( ( Hold shr 8 ) and $F ) > 0;
*)
       { Test for various other values }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.91 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_ISAR6
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.80 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_ISAR6_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_AA32I8MM := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_AA32BF16 := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_SpecRes  := ( ( Hold shr 16 ) and $F ) > 0;
        Feat_SB       := ( ( Hold shr 12 ) and $F ) > 0;
        Feat_FHM      := ( ( Hold shr 8 ) and $F ) > 0;
        Has_DotProd   := ( ( Hold shr 4 ) and $F ) > 0;
        Feat_JSCvt    := ( Hold and $F ) > 0;
*)
       { Check for various features }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.98 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_PFR0
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.87}
          Asm
            EOr X0, X0, X0
            MRS X0, ID_PFR0_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_RAS      := ( ( Hold shr 28 ) and $F ) > 0;
        Feat_RASV1p1  := ( ( Hold shr 28 ) and $F ) > 1;
        Feat_DIT      := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_AMUv1    := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_AMUv1p1  := ( ( Hold shr 20 ) and $F ) > 1;
        Feat_CSV2     := ( ( Hold shr 16 ) and $F ) > 0;
        Feat_CSV2_1p1 := ( ( Hold shr 16 ) and $F ) > 1;
*)
       { Check for enhanced counter virtualization }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.99 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_PFR1
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.88 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_PFR1_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_ECV := ( ( hold shr 16 ) and $F ) > 0;
*)
       { Check for Cache speculation variant 3 }
(* Again, this code requires an elevated execution level.
        Try
         {$IfDef Arm32} { From G8.2.100 }
          Asm
            EOr R0, R0, R0
            MRS R0, ID_PFR2
            StR R0, Hold
          End [ 'R0' ];
         {$Else}
         {$IfDef Arm64} { From D17.2.89 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_PFR2_EL1
            StR X0, Hold
          End [ 'X0' ];
         {$Else}
          Undefined.
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
        Except
          Hold := 0;
        End;
        Feat_CSV3 := ( hold and $F ) > 0;
*)
       { Various other 64-bit system values }
       {$IfDef Arm64}
(* Again, this code requires an elevated execution level.
        Try
         { From D17.2.61 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_AA64ISAR0_EL1
            StR X0, Hold
          End [ 'X0' ];
        Except
          Hold := 0;
        End;
        Feat_Rng       := ( ( Hold shr 60 ) and $F ) > 0;
        Feat_TLBIOS    := ( ( Hold shr 56 ) and $F ) > 0;
        Feat_TLBIRange := ( ( Hold shr 56 ) and $F ) > 1;
        Feat_FlagM     := ( ( Hold shr 52 ) and $F ) = 1;
        Feat_FlagM2    := ( ( Hold shr 52 ) and $F ) = 2;
        Feat_SM4       := ( ( Hold shr 40 ) and $F ) > 0;
        Feat_SM3       := ( ( Hold shr 36 ) and $F ) > 0;
        Feat_SHA3      := ( ( Hold shr 32 ) and $F ) > 0;
        Feat_TME       := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_LSE       := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_SHA512    := ( ( Hold shr 12 ) and $F ) > 1;
        Feat_AES       := ( ( Hold shr 4 ) and $F ) > 0;
        Feat_PMull     := ( ( Hold shr 4 ) and $F ) > 1;
        Try
         { From D17.2.62 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_AA64ISAR1_EL1
            StR X0, Hold
          End [ 'X0' ];
        Except
          Hold := 0;
        End;
        Feat_LS64         := ( ( Hold shr 60 ) and $F ) > 0;
        Feat_LS64_V       := ( ( Hold shr 60 ) and $F ) > 1;
        Feat_LS64_AccData := ( ( Hold shr 60 ) and $F ) > 2;
        Feat_XS           := ( ( Hold shr 56 ) and $F ) > 0;
        Feat_I8MM         := ( ( Hold shr 52 ) and $F ) > 0;
        Feat_DGH          := ( ( Hold shr 48 ) and $F ) > 0;
        Feat_BF16         := ( ( Hold shr 44 ) and $F ) > 0;
        Feat_EBF16        := ( ( Hold shr 44 ) and $F ) > 1;
        Feat_FrIntTS      := ( ( Hold shr 32 ) and $F ) > 0;
        Feat_PacImp       := ( ( Hold shr 28 ) and $F ) > 0;
        Feat_PacQarma5    := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_LRCPC        := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_LRCPC2       := ( ( Hold shr 20 ) and $F ) > 1;
        Has_API           := ( Hold shr 8 ) and $F;
        Has_APA           := ( Hold shr 4 ) and $F;
        Has_PacImp        := Has_AMI > 0;
        Feat_PAuth        := ( Has_API = 1 ) and ( Has_APA = 1 );
        Feat_EPac         := ( Has_API = 2 ) and ( Has_APA = 2 );
        Feat_PAuth2       := ( Has_API = 3 ) and ( Has_APA = 3 );
        Feat_FPac         := ( Has_API = 4 ) and ( Has_APA = 4 );
        Feat_FPacCombine  := ( Has API = 5 ) and ( Has_APA = 5 );
        Feat_DPB          := ( Hold and $F ) > 0;
        Feat_DPB2         := ( Hold and $F ) > 1;
        Try
         { From D17.2.63 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_AA64ISAR2_EL1
            StR X0, Hold
          End [ 'X0' ];
        Except
          Hold := 0;
        End;
        Feat_ConstPACField := ( ( Hold shr 24 ) and $F ) > 0;
        Feat_HBC           := ( ( Hold shr 20 ) and $F ) > 0;
        Feat_MOPS          := ( ( Hold shr 16 ) and $F ) > 0;
        Feat_APA3          := ( ( Hold shr 12 ) and $F );
        Feat_PacQarma3     := ( ( Hold shr 8 ) and $F ) > 0;
        Feat_RPRES         := ( ( Hold shr 4 ) and $F ) > 0;
        Feat_WFxT          := ( Hold and $F ) > 0;
        Try
         { From D17.2.67 }
          Asm
            EOr X0, X0, X0
            MRS X0, ID_AA64PFR0_EL1
            StR X0, Hold
          End [ 'X0' ];
        Except
          Hold := 0;
        End;
        If ( ( Hold shr 32 ) and $F ) <> 0
          then
            Has_SVE := 1;
        Feat_AdvSIMD := ( ( Hold shr 20 ) and $F ) <> $F;
        Feat_FP      := ( Hold shr 16 ) and $F ) <> $F
        If Has_SVE > 0
          then
            Begin
              Try
               { From D17.2.70 }
                Asm
                  EOr X0, X0, X0
                  MRS X0, ID_AA64ZFR0_EL1
                  StR X0, Hold
                End [ 'X0' ];
              Except
                Hold := 0;
              End;
              Has_F64MM := ( ( Hold shr 56 ) and $F ) > 0;
              Has_F32MM := ( ( Hold shr 52 ) and $F ) > 0;
              If ( Hold and $F ) > 0
                then
                  Has_SVE := 2;
            End;

*)
       {$EndIf} {Arm64}

       {$Else}
        Processor := 0;
       {$EndIf} {Arm}
       { Now we try to determine additional processors }
        If Processor = ArmUnknown
          then
            Begin
             { These are optional for ArmV8.0 }
              If Feat_CSV2 or Feat_CSV2_1p1 or Feat_CSV3 or Feat_SpecRes or
                 Feat_RAS
                then
                  Processor := ArmV80A;
             { These are mandatory for ArmV8.1 }
              If Feat_RDM or Feat_CRC32
                then
                  Processor := ArmV81A;
             {$IfDef Arm64}
              If Feat_LSE
                then
                  Processor := ArmV81A;
             {$EndIf}
             { These are optional for ArmV8.2 }
              If Has_DotProd or Feat_RASv1p1
                then
                  Processor := ArmV82A;
             {$IfDef Arm64}
              If Feat_BF16 or Feat_FlagM or Feat_LrCPC2
                then
                  Processor := ArmV82A;
             {$EndIf}
             { These are mandatory for ArmV8.3 }
              If Feat_FCMA or Feat_JSCVT
                then
                  Processor := ArmV83A;
             {$IfDef Arm64}
              If Feat_LRCPC or Feat_PAuth
                then
                  Processor := ArmV83A;
             {$EndIf}
             { These are optional for ArmV8.3 }
             {$IfDef Arm64}
              If Feat_EPac or Feat_PacQarma5 or Feat_PacImp or
                 Feat_PAuth2 or Feat_FPac or Feat_FPACCombine or
                 Feat_PacQarma3
                then
                  Processor := ArmV83A;
             {$EndIf}
             { These are mandatory for ArmV8.4 }
              If Feat_DIT
                then
                  Processor := ArmV84A;
             {$IfDef Arm64}
              If Feat_TLBIOS or Feat_TLBiRange
                then
                  Processor := ArmV84A;
             {$EndIf}
             { These are optional for ArmV8.5 }
             {$IfDef Arm64}
              If Feat_FlagM2 or Feat_FrIntTS or Feat_RNG
                then
                  Processor := ArmV85A;
             {$EndIf}
             { These are mandatory for ArmV8.6 }
              If  Feat_ECV
                then
                  Processor := ArmV86A;
             { These are optional for Armv8.6 }
              If Feat_AMUv1p1
                then
                  Processor := ArmV86A;
             { These are mandatory of ArmV8.7 }
             {$IfDef Arm64}
              If Feat_RPreS or Feat_LS64 or Feat_LS64_V or Feat_LS64_AccData or
                 Feat_WFxT or Feat_XS
                then
                  Processor := ArmV87A;
             {$EndIf}
             { These are mandatory to ArmV8.8 }
             {$IfDef Arm64}
              If Feat_MOPS or Feat_HBC
                then
                  Processor := ArmV88A;
             {$EndIf}
             { These are optional to ArmV9 }
             {$IfDef Arm64}
              If ( Has_SVE > 1 ) or Feat_TME
                then
                  Processor := ArmV90A;
             {$EndIf}
             {$IfDef Arm64}
              If Feat_EBF16
                then
                  Processor := ArmV92A;
             {$EndIf}
            End;
       { Set division indicator }
        Has_IDiv := Feat_Divide > 1;
       { Set the MOps indicator }
        Has_MOps := Feat_MOps;
       {$IfDef Arm64}
       { Get the length of the SVE registers }
        If Has_SVE > 0
          then
            Begin
              My_Result := 0;
              Try
               { Let's attempt to poll for the SVE vector length }
{Untested alpha code}
                Asm
                  EOr X0, X0, X0
                  .Long 0x04BF5020 (* RdVL X0, #1 - Get the vector length is bytes *)
                  StR W0, My_Result
                End [ 'X0' ];
              Except
                My_Result := 0;
              End; {try}
             { Store the results }
              SVE_Length := My_Result;
            End;
       {$Else}
        SVE_Length := 0; { Documentation says SVE isn't supported in Arm32 mode }
       {$EndIf} {Arm64}
       { Set the return value }
        Internal_Test_ProcessorArm := Processor;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Read CPU 86 Info.

    This procedure uses the x86's
    special CPU opcode to retreive
    information about the CPU.

***************************************)

    Procedure ReadCPU86Info( Var EAxValue, EBxValue, ECxValue, EDxValue: LongInt );
      Var
        TempEAx,
        TempEBx,
        TempECx,
        TempEDx: LongInt;
      Begin
       {$IfDef AMD64}
        Asm
          Mov RAx, EAxValue
          Mov RBx, EBxValue
          Mov RCx, ECxValue
          Mov RDx, EDxValue
          Mov EAx, [ RAx ]
          Mov EBx, [ RBx ]
          Mov ECx, [ RCx ]
          Mov EDx, [ RDx ]
          CPUId
          Mov TempEAx, EAx
          Mov TempEBx, EBx
          Mov TempECx, ECx
          Mov TempEDx, EDx
        End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          PushAD
          Mov EAx, EAxValue
          Mov EBx, EBxValue
          Mov ECx, ECxValue
          Mov EDx, EDxValue
          Mov EAx, [ EAx ]
          Mov EBx, [ EBx ]
          Mov ECx, [ ECx ]
          Mov EDx, [ EDx ]
          Dw $A20F {CPUId}
          Mov TempEAx, EAx
          Mov TempEBx, EBx
          Mov TempECx, ECx
          Mov TempEDx, EDx
          PopAD
        End;
       {$Else}
       {$IfDef Intel16}
        TempEAx := EAxValue;
        TempEBx := EBxValue;
        TempECx := ECxValue;
        TempEDx := EDxValue;
        Asm
         Db $66; Mov Ax, word ptr TempEAx
         Db $66; Mov Bx, word ptr TempEBx
         Db $66; Mov Cx, word ptr TempECx
         Db $66; Mov Dx, word ptr TempEDx
         Dw $A20F {CPUId}
         Db $66; Mov word ptr TempEAx, Ax
         Db $66; Mov word ptr TempEBx, Bx
         Db $66; Mov word ptr TempECx, Cx
         Db $66; Mov word ptr TempEDx, Dx
        End;
       {$Else}
        TempEAx := 0;
        TempEBx := 0;
        TempECx := 0;
        TempEDx := 0;
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        EAxValue := TempEAx;
        EBxValue := TempEBx;
        ECxValue := TempECx;
        EDxValue := TempEDx;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get CPU information.

    This function gets more information
    from the CPU identification
    function.

***************************************)

   Procedure Get_CPU_Information( Var CPUModel, CPUFamily, CPUStepping, CPUType: LongInt );
     Var
       TempEAx,
       TempEBx,
       TempECx,
       TempEDx: LongInt;
     Begin
      {$IfDef Arm}
{Unfinished}
       CPUModel := 0;
       CPUFamily := 0;
       CPUStepping := 0;
       CPUType := 0;
      {$Else}
       TempEAx := 1;
       TempEBx := 0;
       TempECx := 0;
       TempEDx := 0;
       ReadCPU86Info( TempEAx, TempEBx, TempECx, TempEDx );
       CPUStepping := TempEAx and $F;
       CPUModel := ( TempEAx shr 4 ) and $F;
       CPUFamily := ( TempEAx shr 8 ) and $F;
       CPUType := ( TempEAx shr 12 ) and 3;
      {$EndIf}
     End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get CPU number.

    This function returnes the number of
    CPUs in the system.

***************************************)

    Function Get_CPU_Number: Word;
      Var
        Model,
        Family,
        My_Type,
        HoldEAx,
        HoldEBx,
        HoldECx,
        HoldEDx,
        Stepping: LongInt;
      Begin
       { set default return value }
        Get_CPU_Number := 1;
       {$IfDef Arm}
        If UniProcessor
          then
            Exit;
        Get_CPU_Number := My_CPU_Number;
       {$Else}
       { Check for cpu type }
        If My_CPU_Type > 486 { while some 486 based SMP machines were built, I don't know how to identify them }
          then
            Begin
              Get_CPU_Information( Model, Family, Stepping, My_Type );
              If My_Type = 2 { Old method, works with dual pentium systems }
                then
                  Get_CPU_Number := 2 { or more }
                else
                  Begin
                   { Check for hyper threading }
                    HoldEAx := 1;
                    HoldEBx := 0;
                    HoldECx := 0;
                    HoldEDx := 0;
                    ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
                    HyperThreading := ( HoldEDx and $10000000 ) <> 0;
                    If HyperThreading
                      then
                        Begin
                         { This is the logical processor count }
                          Get_CPU_Number := ( HoldEBx shr 16 ) and $FF;
                         { quit, we got our number }
                          Exit;
                        End;
                   { Get the ApicIDSize }
                    If MaxE < CPU_Read2
                      then
                        Exit;
                    HoldEAx := CPU_Read2;
                    HoldEBx := 0;
                    HoldECx := 0;
                    HoldEDx := 0;
                    ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
                   { EAx low byte holds number of physical address bits }
                   { EAx high byte holds number of linear address bits }
                   { ECx low byte holds number of physical cores minus 1 }
                    Get_CPU_Number := Succ( HoldECX and $FF );
                   { This from the AMD64 Technology manual section E.5 }
                    If ( HoldECx and $F000 ) = 0
                      then
                        Begin
                         { Get CmpLegacy }
                          HoldEAX := CPU_Read1;
                          HoldEBx := 0;
                          HoldECx := 0;
                          HoldEDx := 0;
                          ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
                          If ( HoldECx and $2 ) = 0
                            then
                              Get_CPU_Number := 1;
                          Exit;
                        End;
                  End;
            End;
       {$EndIf} {Arm}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Test processor.

    This function tests the processor
    and returns a number depending on
    what it finds.

***************************************)

    Function Test_Processor: Word;
      Var
        Hold,
        HoldEAx,
        HoldEBx,
        HoldECx,
        HoldEDx: LongInt;
      Begin
       {$IfDef Arm}
       { Check processor }
        Hold := Internal_Test_ProcessorArm;
       { Set return code }
        Test_Processor := Hold;

       { Test for a floating point register }
       {$IfDef Arm32}
        Try
          Hold := 0;
         { Read FPU status register }
          Asm
            EOr R0, R0, R0
            .Long 0xEE300110  (* RFS R0 *) (* this value hasn't yet been verified *)
            StR R0, Hold
          End [ 'R0' ];
        Except
          Hold := 0;
        End;
        Has_FPU := ( ( Hold shr 31 ) and $1 ) <> 0;
       {$Else}
       {$IfDef Arm64}
        Has_FPU := True;
       {$Else}
        Unfinished.
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}

       {$Else}
        HyperThreading := False;
       {$IfDef Intel16}
        Hold := Internal_Test_Processor86;
       {$EndIf} {Intel16}
       {$IfDef Intel32}
        Hold := Internal_Test_Processor86;
       {$EndIf} {Intel32}
       {$IfDef AMD64}
        Hold := Internal_Test_Processor86;
       {$EndIf} {AMD64}
       {$IfDef AMD64}
       { If running 64 bit code, it must be a 64 bit processor }
        Hold := Hold + 1000;
       {$Else}
       { Otherwise we have to test it }
        If Hold > i80486
          then
            Begin
             { Test for a 64bit processor }

             { I haven't figured this out yet }
            End;
       {$EndIf} {AMD64}
       { Set return code }
        Test_Processor := Hold;
       { Intialize these values }
        Has_MMX := ( Hold = i80686mx ) or ( Hold = Pentium2 ) or
                   ( Hold = 1686 ) or ( Hold = X86w3DNow );
        Has_3DNow := ( Hold = X86w3DNow ) or ( Hold = X86x64MMX3DNow );
        If Hold > i80486
          then
            Begin
             { We're going to do independent testing for these features now }
             { Find out the largest function number }
              Max := 0;
              HoldEBx := 0;
              HoldECx := 0;
              HoldEDx := 0;
              ReadCPU86Info( Max, HoldEBx, HoldECx, HoldEDx );
             { Determine the processor manufacturer }
              My_CPU_Make[ 1 ] := HoldEBx;
              My_CPU_Make[ 2 ] := HoldEDx;
              My_CPU_Make[ 3 ] := HoldECx;
              If Max < 1
                then
                  Begin
                   { No further pages possible }
                    Exit;
                  End;
             { Read in the processor features }
              HoldEAx := 1;
              HoldEBx := 0;
              HoldECx := 0;
              HoldEDx := 0;
              ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
             { Test for x87 FPU on chip }
              Has_87 := ( HoldEDx and 1 ) <> 0;
             { Test for MMX extensions - bit 23 }
              Has_MMX := ( HoldEDx and $800000 ) <> 0;
             { Test for SSE extensions - bit 25 }
              If ( HoldEDx and $2000000 ) <> 0
                then
                  Has_SSE := SSE_Level1;
             { Test for SSE2 extensions - bit 26 }
              If ( HoldEDx and $4000000 ) <> 0
                then
                  Has_SSE := SSE_Level2;
             { Test for SSE3 extensions - bit 1 }
              If ( HoldECx and 1 ) <> 0
                then
                  Has_SSE := SSE_Level3;
             { Test for SSE4_1 extensions - bit 19 }
              If ( HoldECx and $80000 ) <> 0
                then
                  Has_SSE := SSE_Level4_1;
             { Test for SSE4_2 extensions - bit 20 }
              If ( HoldECx and $100000 ) <> 0
                then
                  Has_SSE := SSE_Level4_2;
             { Test for AVX extensions - bit 28 }
              If ( HoldECx and $10000000 ) <> 0
                then
                  Has_AVX := AVX_Level1;
             { Test for FMA extensions - bit 12 }
              If ( HoldECx and $1000 ) <> 0
                then
                  Has_FMA := 1;
             { Attempt to read in extended features }
              If Max < 7
                then
                  Begin
                   { No further pages possible }
                    Exit;
                  End;
              HoldEAx := 7;
              HoldEBx := 0;
              HoldECx := 0;
              HoldEDX := 0;
              ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
             { Test for AVX2 extensions - bit 5 }
              If ( HoldEBx and $20 ) <> 0
                then
                  Has_AVX := AVX_Level2;
             { Test for AVX512F - bit 16 }
              If ( ( HoldEBX shr 16 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_F;
             { Test for AVX512DQ - bit 17 }
              If ( ( HoldEBX shr 17 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_DQ;
             { Test for AVX512PF - bit 26 }
              If ( ( HoldEBX shr 26 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_PF;
             { Test for AVX512ER - bit 27 }
              If ( ( HoldEBX shr 27 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_ER;
             { Test for AVX512CD - bit 28 }
              If ( ( HoldEBX shr 27 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_CD;
             { Test for AVX512BW - bit 30 }
              If ( ( HoldEBX shr 30 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_BW;
             { Test for AVX512VL - bit 31 }
              If ( ( HoldEBX shr 31 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VL;
             { Test for AVX512_VBMI - bit 1 }
              If ( ( HoldECX shr 1 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VBMI;
             { Test for AVX512_VBMI2 - bit 6 }
              If ( ( HoldECX shr 6 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VBMI2;
             { Test for AVX512_VNNI - bit 11 }
              If ( ( HoldECX shr 11 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VNNI;
             { Test for AVX512_BitALG - bit 12 }
              If ( ( HoldECX shr 12 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_BitALG;
             { Test for AVX512_VPopCntDQ - bit 14 }
              If ( ( HoldECX shr 14 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VPopCntDQ;
             { Test for AVX512_4VNNIW - Bit 2 }
              If ( ( HoldEDX shr 2 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_4VNNIW;
             { Test for AVX512_4FMaps - bit 3 }
              If ( ( HoldEDX shr 3 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_4FMaps;
             { Test for AVX512_VP2Intersect - bit 8 }
              If ( ( HoldEDX shr 8 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_VP2Intersect;
              HoldEAx := 7;
              HoldEBx := 0;
              HoldECx := 1;
              HoldEDX := 0;
              ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
             { Test for AVX512_bf16 - bit 5 }
              If ( ( HoldEAx shr 5 ) and 1 ) <> 0
                then
                  Has_AVX512 := Has_AVX512 and AVX512_Bf16;
             { Get hightest extended processor number }
              MaxE := $80000000;
              HoldEBx := 0;
              HoldECx := 0;
              HoldEDx := 0;
              ReadCPU86Info( MaxE, HoldEBx, HoldECx, HoldEDx );
             { Attempt to read in expanded processor features }
              If MaxE < CPU_Read1
                then
                  Begin
                   { CPU_Read1 not supported! }
                    Exit;
                  End;
              HoldEAx := CPU_Read1;
              HoldEBx := 0;
              HoldECx := 0;
              HoldEDx := 0;
              ReadCPU86Info( HoldEAx, HoldEBx, HoldECx, HoldEDx );
             { Test for 3Dnow instructions - bit 31 }
              Has_3DNow := ( HoldEDX and $80000000 ) <> 0;
             { Test for extended 3Dnot instructions - bit 30 }
              Has_3dNowExt := ( HoldEDX and $40000000 ) <> 0;
             { Test for extended MMX instructions - bit 22 }
              Has_MMXExt := ( HoldEDx and $400000 ) <> 0;
             { Test for XOP instructions - bit 11 }
              Has_XOP := ( HoldECx and $800 ) <> 0;
             { Test for 4 operands fused multiply-add instructions-  bit 16 }
              If ( HoldECx and $10000 ) <> 0
                then
                  Has_FMA := 4;
             { Test for SSE level 4A instructions - bit 6 }
              If ( HoldECx and $40 ) <> 0
                then
                  Has_SSE := SSE_Level4A;
            End;
       {$EndIf} {Arm}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get number CPUs.

    As previously defined.

***************************************)

    Function Get_Number_CPUs: Word;
      Begin
        Get_Number_CPUs := My_CPU_Number;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get CPU type.

    As previously defined.

***************************************)

    Function Get_CPU_Type: Word;
      Begin
        Get_CPU_Type := My_CPU_Type;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Real Memory.

    As previously defined.

***************************************)

    Function Get_Real_Memory: Comp;
      Begin
        Get_Real_Memory := My_Memory_Amount;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Operating System.

    As previously defined.

***************************************)

    Function Get_Operating_System: LongInt;
     {$IfDef BeOS}
      Var
        My_Result: LongInt;
        Data: System_Info;
     {$EndIf}
      Begin
        Get_Operating_System := MSDOS;
       {$IfDef OS2}
        Get_Operating_System := OS2;
       {$EndIf} {OS/2}
       {$IfDef BeOS}
        Get_Operating_System := BeOS;
        My_Result := Get_System_Info( Data );
        If My_Result = 0
          then
            Begin
             { This method will work until Haiku escapes beta }
              Case Data.Kernel_Version of
                0:
                  Get_Operating_System := Haiku64;
                1:
                  Get_Operating_System := Haiku32;
              End; {case}
            End;
       {$EndIf} {BeOS}
       {$IfDef Linux}
       {$IfDef Linux32}
        Get_Operating_System := Linux32;
       {$Else}
       {$IfDef Linux64}
        Get_Operating_System := Linux64;
       {$Else}
        Get_Operating_System := LinuxXX;
       {$EndIf} {Lnx64}
       {$EndIf} {Lnx32}
       {$EndIf} {Lnx}
       {$IfDef WindowsAll}
       {$IfDef Windows32}
        Get_Operating_System := Windows32;
       {$Else}
       {$IfDef Windows64}
        Get_Operating_System := Windows64;
       {$Else}
       {$IfDef WindowsCE}
        Get_Operating_System := WindowsCE;
       {$EndIf} {WinCE}
       {$EndIf} {Win64}
       {$EndIf} {Win32}
       {$EndIf} {Win}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get System information.

    This function gets some information
    from the system.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Get_System_Information( Var Data: Data_Array_Type ): LongInt;
      Var
        Indexer,
        My_Result: LongInt;
      Begin
        For Indexer := 1 to Max_Array do
          Data[ Indexer ] := 0;
       {$IfDef OS2}
        Indexer := Max_Array;
        Repeat
          My_Result := DosQuerySysInfo( 1, Indexer, Data, SizeOf( Data ) );
          Dec( Indexer );
        Until ( My_Result = 0 ) or ( Indexer < 1 );
       {$Else}
        My_Result := Not_Supported;
       {$EndIf}
       { Set the return code }
        Get_System_Information := My_Result;
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Get Operating System Version.

    As previously defined.

*************************************************)

    Procedure Get_OS_Version( Var Major, Minor, Revision: LongInt );
      Var
       {$IfDef BeOS}
        Data: System_Info;
       {$EndIf}
       {$IfDef OS2}
        Data: Data_Array_Type;
       {$EndIf}
        My_Result: LongInt;
        Hold: Word;
      Begin
        Major := 0;
        Minor := 0;
        Revision := 0;
       {$IfDef BeOS}
        My_Result := Get_System_Info( Data );
        If My_Result = 0
          then
            Begin
              Major := Data.Kernel_Version;
            End;
       {$Else}
       {$IfDef OS2}
        My_Result := Get_System_Information( Data );
        If My_Result = 0
          then
            Begin
              Major := Data[ QSV_Version_Major ];
              Minor := Data[ QSV_Version_Minor ];
              Revision := Data[ QSV_Version_Revision ];
            End;
       {$Else}
       {$IfDef WindowsAll}

       {$IfDef SpeedPascal}
        My_Result := DOSVersion;
       {$Else}
        My_Result := GetVersion;
       {$EndIf} {SP}
        Major := My_Result and $FF;
        Minor := ( My_Result and $FF00 ) shr 8;
        Revision := ( My_Result and $FFFF0000 ) shr 16;
       { Unmask the lie/cheat }
        Case Major of
          6:
            Case Minor of
              1:
                Begin
                 { Version 6.1 is Windows 7 }
                  Major := 7;
                  Minor := 0;
                 { If Revision is 7600, it's 7 }
                 { If Revision is 7601, it's 7 with service pack 1 }
                End;
              2:
                Begin
                 { Version 6.2 is Windows 8..11 }
                  Major := 8;
                  Minor := 0;
                 { Haven't yet figured this part out yet. }
                End;
            End; {case}
        End; {case}
       {$Else}
        Hold := DOSVersion;
        Major := Lo( Hold );
        Minor := Hi( Hold );
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {BeOS}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Read Comp.

    Tyis function converts a string into
    a comp (Int64) variable.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Read_Comp( Data: String; Var Value: Comp ): LongInt;
      Var
        Indexer,
        String_Length: Word;
      Begin
       { Initialize value }
        Value := 0;
       { Get the string length }
        String_Length := Length( Data );
       { Move to the beginning of the value }
        Indexer := 1;
        While ( Indexer < String_Length ) and not ( Data[ Indexer ] in  [ '0'..'9' ] ) do
          Inc( Indexer );
       { Check for error }
        If Indexer = String_Length
          then
            Begin
              Read_Comp := Invalid_Numeric_Format;
              Exit;
            End;
       { Convert the numeric value }
        While ( Indexer < String_Length ) and ( Data[ Indexer ] in [ '0'..'9' ] ) do
          Begin
            Value := ( Ord( Data[ Indexer ] ) - Ord( '0' ) ) + ( Value * 10 );
            Inc( Indexer );
          End;
       { Set return code }
        Read_Comp := 0;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get System Memory.

    Tyis procedure attempts to get the
    system memory from the operating
    system.

***************************************)

    Function Get_System_Memory: Comp;
      Const
        File_Name = '/proc/meminfo';
        Look_Label = 'MemTotal:';
      Var
       {$IfDef BeOS}
        Data: System_Info;
       {$EndIf}
       {$IfDef Linux}
        Hold: Comp;
        Position: LongInt;
        InFile: Text;
        Data: String;
       {$EndIf}
       {$IfDef MSDOS}
        LowMem,
        HighMem: Word;
        TotalLowMem,
        TotalHighMem: LongInt;
       {$EndIf}
       {$IfDef OS2}
        Data: Data_Array_Type;
       {$EndIf}
       {$IfDef WindowsAll}
        Data: TMemoryStatus;
       {$EndIf}
        My_Result: LongInt;
      Begin
       { Set default return value }
        Get_System_Memory := 0;

       {$IfDef BeOS}
        My_Result := Get_System_Info( Data );
        If My_Result = 0
          then
            Get_System_Memory := Data.Max_Pages * 4096;
       {$EndIf} {BEOS}

       {$IfDef Linux}
        Assign( Infile, File_Name );
       {$I-} { Disable I/O error checking }
        Reset( Infile );
        My_Result := IOResult;
        While ( not EOF( Infile ) ) and ( My_Result = 0 ) do
          Begin
            ReadLn( Infile, Data );
            My_Result := IOResult;
            If My_Result = 0
              then
                Begin
                 { See if we can find the memory total in the file }
                  Position := Pos( Look_Label, Data );
                  If Position <> 0
                    then
                      My_Result := Read_Comp( Data, Hold ); { The value is in kilobytes }
                End;
          End;
        If My_Result = 0
          then
            Get_System_Memory := Hold * 1024; { Convert kilobytes into bytes }
        Close( Infile );
       {$I+} { Enable I/O error checking }
       {$EndIf} {Lnx}

       {$IfDef MSDOS}
        Asm
          Push Ax
         { First we get the normal memory }
          XOr Ax, Ax
          Int $12
          Mov LowMem, Ax
         { Next we get the extended memory }
          Mov Ah, $88
          Int $15
          Mov HighMem, Ax
          Pop Ax
        End;
        TotalLowMem := LowMem;
        TotalHighMem := HighMem;
        Get_System_Memory := ( TotalLowMem + TotalHighMem ) * 1024;
       {$EndIf} {MSDOS}

       {$IfDef OS2}
        My_Result := Get_System_Information( Data );
        If My_Result = 0
          then
            Get_System_Memory := Data[ QSV_TotPhySMem ];
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        My_Result := 0;
        Data.dwLength := SizeOf( Data );
        GlobalMemoryStatus( Data );
       {$IfDef VirtualPascal}
        Asm
          Push EAx
         { Get_System_Memory := Cardinal( Data.dwTotalPhys ) }
          Mov EAx, Data.dwTotalPhys
          Mov dword ptr Result, EAx
          Mov dword ptr Result + 4, 0
          Pop EAx
        End;
       {$Else}
        Get_System_Memory := Data.dwTotalPhys;
       {$EndIf} {VP}
       {$EndIf} {Win}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get Active CPUs.

    As previously defined.

***************************************)

    Function Get_Active_CPUs: LongInt;
      Const
        File_Name = '/proc/stat';
      Var
       {$IfDef BeOS}
        Data: System_Info;
       {$EndIf}
       {$IfDef Linux}
        CPUCount: LongInt;
        InFile: Text;
        Data: ANSIString;
       {$EndIf}
       {$IfDef OS2}
        Data: Data_Array_Type;
        Hold,
       {$EndIf}
       {$IfDef WindowsAll}
        Data: TSystemInfo;
       {$Else}
        My_Result,
       {$EndIf} {Win}
        Active_CPUs: LongInt;
      Begin
       { Set default return value }
        Active_CPUs := 1;

       {$IfDef BeOS}
        My_Result := Get_System_Info( Data );
        If My_Result = 0
          then
            Active_CPUs := Data.CPU_Count;
       {$EndIf} {BeOS}

       {$IfDef Linux}
        CPUCount := 0;
        Assign( Infile, File_Name );
       {$I-} { Disable I/O error checking }
        Reset( Infile );
        My_Result := IOResult;
        While ( not EOF( Infile ) ) and ( My_Result = 0 ) do
          Begin
            ReadLn( Infile, Data );
            My_Result := IOResult;
            If My_Result = 0
              then
                Begin
                  If Pos( 'cpu', Data ) <> 0
                    then
                      Begin
                        Inc( CPUCount );
                        Active_CPUs := Pred( CPUCount );
                      End;
                End;
          End;
        Close( Infile );
       {$I+} { Enable I/O error checking }
       {$EndIf} {Lnx}

       {$IfDef OS2}
        My_Result := Get_System_Information( Data );
        If My_Result = 0
          then
            Begin
              Hold := Data[ QSV_NumProcessors ];
              If Hold > 1
                then
                  Active_CPUs := Hold;
            End;
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        GetSystemInfo( Data );
        Active_CPUs := Data.dwNumberOfProcessors;
       {$EndIf} {Win}

       { Just in case the operating system is lying }
        If Active_CPUs > My_CPU_Number
          then
            Active_CPUs := My_CPU_Number;

       { Set the return value }
        Get_Active_CPUs := Active_CPUs;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get CPU maker.

    As previously defined.

***************************************)

    Procedure Get_CPU_Make( Var Data: Make_Array_Type );
      Begin
        Move( My_CPU_Make, Data, 12 );
      End;

{----------------------------------------------------------------------------}


(***************************************

  Function:  Read CPUID.

    As previously defined.

***************************************)

    Function Read_CPUID( Var R1, R2, R3, R4: Value_Type ): Boolean;
      Begin
       {$IfDef Arm}
        Read_CPUID := False;
       {$Else}
       { Check for CPUID support }
        If ( R1 > MaxE ) or ( My_CPU_Type = 86 ) or ( My_CPU_Type = 286 ) or
           ( My_CPU_Type = 386 ) or ( My_CPU_Type = 486 )
          then
            Begin
             { Set return code }
              Read_CPUID := False;
             { Leave the function }
              Exit;
            End;
       { Attempt the read }
        ReadCPU86Info( LongInt( R1 ), LongInt( R2 ), LongInt( R3 ), LongInt( R4 ) );
       { Set the return code }
        Read_CPUID := True;
       {$EndIf} {Arm}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Test the cpu types and save the
      results.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'CheckCPU starting' );
   {$EndIf}
   { Initialize values }
    Has_87 := False;
    Has_FPU := False;
    Has_MMX := False;
    Has_XOP := False;
   {$IfDef Arm}
    Has_IDiv := False;
    UniProcessor := True;
   {$Else}
    Has_IDiv := True;
   {$EndIf}
    Has_NEON := False;
    Has_F32MM := False;
    Has_F64MM := False;
    Has_3DNow := False;
    Has_MMXExt := False;
    Has_DotProd := False;
    Hardware_FPU := False;
    Has_3DNowExt := False;
    Right_Alignment := True;
    Has_AVX := 0;
    Has_FMA := 0;
    Has_SVE := 0;
    Has_SSE := 0;
    Has_VFP := 0;
    Has_AVX512 := 0;
    Max := 0;
    MaxE := 0;
    SVE_Length := 0;
    My_CPU_Make[ 1 ] := 0;
    My_CPU_Make[ 2 ] := 0;
    My_CPU_Make[ 3 ] := 0;
   { Test the system }
    My_CPU_Type := Test_Processor;
    My_CPU_Number := Get_CPU_Number;
    My_Memory_Amount := Get_System_Memory;
   {$IfDef PTrace}
    WriteOut( 'CheckCPU started' );
   {$EndIf}
  End.


