(*****************************************************************************

  Be Kernel
    Unit version 1.11

  This unit provides an interface to the Be & Kaiku Operating systems.

  How it works.
    Defines the external routines for the linker to use.

  Features:
    A port of the many of the kernel files from BeOS

  Limitations:
    Not every routine has been tested properly.

  Warnings:
    Not completely tested.
    Integer size not yet determined, assuming 16 bits.

  Versions:
    1.0  - Original version - translated from the BeOS headers.
    1.1  - Updated code for Heiku & FreePascal versions 3+
    1.11 - Changes for Heiku-64

  Copyright 1993-2000, all rights reserved
    BeOS Inc. { Note that Be Inc no longer exists.  RIP }

  Compilers:
    Free Pascal versions 2+

  Systems:
    BeOS (Intel32 only)
    Heiku (Intel32 & AMD64).

*****************************************************************************)

Unit BeKernel;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef FreePascal}  {For debugging purposes only}
   {$IfNDef BeOS}
    This unit is not for this platform.
   {$EndIf} {BeOS}
   {$EndIf} {FP}

   { Note: I haven't tested the other platforms yet }
   {$Define Intel}   { This instructs the compiler to use the Intel code }
   {$UnDef PowerPC}  { This instructs the compiler to not use the PowerPC code }

{----------------}
{ My definitions }
{----------------}

    Type
     {$IfDef SpeedPascal}
      PString = ^CString;
      Int64 = Comp;      { 64 bit }
      UInt64 = Comp;     { 64 bit }
     {$EndIf} {SP}
     {$IfDef FreePascal}
      PString = PChar;
      LongWord = Cardinal;
     {$EndIf} {FP}
     {$IfDef VirtualPascal}
      LongWord = LongInt;
      Int64 = Comp;
      UInt64 = Comp;
     {$EndIf} {VP}
      Int = LongInt;

{---------}
{ float.h } { From posix\float.h }
{---------}

   {$IfDef Intel}
    Const
      Flt_Radix = 2;
      Flt_Mant_Dig = 24;
      Flt_Dig = 6;
      Flt_Rounds = 1;
      Flt_Epsilon = 1.19209290e-07;
      Flt_Min_Exp = -125;
      Flt_Min = 1.17549435e-38;
      Flt_Min_10_Exp = -37;
      Flt_Max_Exp = 128;
      Flt_Max = 3.40282347e38;
      Flt_Max_10_Exp = 38;
      Dbl_Mant_Dig = 53;
      Dbl_Dig = 15;
      Dbl_Epsilon = 2.2204460492503131e-16;
      Dbl_Min_Exp = -1021;
      Dbl_Min = 2.2250738585072014e-308;
      Dbl_Min_10_Exp = -307;
      Dbl_Max = 1.7976931348623157e308;
      Dbl_Max_10_Exp = 308;
      LDbl_Mant_Dig = 53;
      LDbl_Dig = 15;
      LDbl_Espilon = 2.2204460492503131e-16;
      LDbl_Min_Exp = -1021;
      LDbl_Min = 2.2250738585072014e-308;
      LDbl_Min_10_Exp = -307;
      LDbl_Max_Exp = 1024;
      LDbl_Max = 1.7976931348623157e308;
      LDbl_Max_10_Exp = 308;
   {$Else}
    Type
      __Flt_Max = external;
      __Flt_Min = external;
      __Flt_Epsilon = external;
      __Fcu_T = external;
      __Dcu_T = external;
      __Double_Min = external;
      __Double_Max = external;
      __Double_Epsilon = external;
      __Ecu_T = external;
      __Extended_Min = external;
      __Extended_Max = external;
      __Extended_Epsilon = external;

    Const
      Flt_Rounds = 1;
      Flt_Radix = 2;
      Flt_Mant_Dig = 24;
      Flt_Dig = 6;
      Flt_Min_Exp = -125;
      Flt_Min_10_Exp = -37;
      Flt_MaX_Exp = 128;
      Flt_Max_10_Exp = 38;
      Flt_Max = __Float_Max.f;
      Flt_Epsilon = __Float_Epsilon.f;
      Flt_Min = __Float_Min.F;
      Dbl_Mant_Dig = 53;
      Dbl_Dig = 15
      Dbl_Min_Exp = -1021;
      Dbl_Min_10_Exp = -308;
      Dbl_Max_Exp = 1024;
      Dbl_Max_10_Exp = 308;
      LDbl_Mant_Dig = Dbl_Mant_Dig;
      LDbl_Dig = Dbl_Dig;
      LDbl_Min_Exp = Dbl_Min_Exp;
      LDbl_Min_10_Exp = Dbl_Min_10_Exp;
      LDbl_Max_Exp = Dbl_Max_Exp;
      LDbl_Max_10_Exp = Dbl_Max_10_Exp;
      Dbl_Max = __Double_Max.D;
      Dbl_Epsilon = __Double_Epsilon.D;
      Dbl_Min = __Double_Min.D;
      LDbl_Max = __Extended_Max.E;
      LDbl_Epsilon = __Extended_Epsilon.E;
      LDbl_Min = __Extended_Min.E;

    Type
      __Fcu_T = packed Record
                         Case Boolean of
                           True:
                             ( C: packed array [ 1 .. 4 ] of Byte );
                           False:
                             ( F: Single );
                       End;
      __Dcu_t = packed Record
                         Case Boolean of
                           True:
                             ( C: packed array [ 1 .. 8 ] of Byte );
                           False:
                             ( D: Double );
                       End;
      __Ecu_T = packed Record
                         Case Boolean of
                           True:
                             ( C: packed array [ 1 .. 8 ] of Byte );
                           False:
                             ( E: Double );
                       End;
     {$EndIf} {Intel}

{-------------------------------------------------}
{ limits.h - copyright 1993-1998, Be Incorporated }
{-------------------------------------------------}

    Const
      Char_Bit = 8;
      MB_Len_Max = 1;
      SChar_Min = -127-1;
      SChar_Max = 127;
      UCharMax = 255;
     {$IfDef Char_Unsigned}
      Char_Min = 0;
      Char_Max = 255;
     {$Else}
      Char_Min = SChar_Min;
      Char_Max = SChar_Max;
     {$EndIf} {Char_Unsigned}
      Shrt_Min = -32767-1;
      Shrt_Max = 32767;
      UShrt_Max = 65535;
     {$IfDef VirtualPascal}
      Int_Max = 2147483647;
      Int_Min = -2147483647;
      UInt_Max = $FFFFFFFF;
     {$Else}
      Int_Max = 2148493648;
      Int_Min = -Int_Max-1;
      UInt_Max = 4294967295;
     {$EndIf} {VP}
     {$IfDef Alpha}
      Long_Max = 9223372036854775807;
     {$Else}
     {$IfDef Sparc64}
      Long_Max = 9223372036854775807;
     {$Else}
      Long_Max = 2147483647;
     {$EndIf} {Sparc64}
     {$EndIf} {Alpha}
      Long_Min = -Long_Max-1;
     {$IfDef VirtualPascal}
      ULong_Max = UInt_Max;
     {$Else}
      ULong_Max = ( Long_Max * 2 ) + 1;
      Long_Long_Max = 9223372036854775807;
      Long_Long_Min = -Long_Long_Max-1;
      ULong_Long_Max = ( Long_Long_Max * 2 ) + 1;
     {$EndIf}
     { Various BeOS implementation limits }
      Arg_Max = 32758;
      AtExit_Max = 32;
      Child_Max = 1024;
      Iov_Max = 256;
      FileSizeBits = 64;
      Link_Max = 1;
      Login_Name_Max = 32;
      Max_Canon = 255;
      Max_Input = 255;
      Name_Max = 256;
      NGroups_Max = 32;
      Open_Max = 128;
      Path_Max = 1024;
      Pipe_Max = 512;
      SSize_Max = 2147483647;
      Tty_Name_Max = 256;
      TzName_Max = 32;
      SymLinks_Max = 16;
      _Posix_Arg_Max = 32768;
      _Posix_Child_Max = 1024;
      _Posix_Link_Max = 1;
      _Posix_Login_Max_Name = 9;
      _Posix_Max_Canon = 255;
      _Posix_Max_Input = 255;
      _Posix_Name_Max = 255;
      _Posix_NGroups_Max = 0;
      _Posix_Open_Max = 128;
      _Posix_Path_Max = 1024;
      _Posix_Pipe_Buf = 512;
      _Posix_SSize_Max = 2147483647;
      _Posix_Stream_Max = 8;
      _Posix_TTy_Name_Max = 256;
      _Posix_TzName_Max = 3;

{-------------------------------------------------}
{ Errors.H - copyright 1993-1998, Be Incorporated }
{-------------------------------------------------}

    Const
     { error baselines codes }
      B_General_Error_Base = $80000000;
      B_Os_Error_Base = B_General_Error_Base + $1000;
      B_App_Error_Base = B_General_Error_Base + $2000;
      B_Interface_Error_Base = B_General_Error_Base + $3000;
      B_Media_Error_Base = B_General_Error_Base + $4000;
      B_Translation_Error_Base = B_General_Error_Base + $4800;
      B_Midi_Error_Base = B_General_Error_Base + $5000;
      B_Storage_Error_Base = B_General_Error_Base + $6000;
      B_Posix_Error_Base = B_General_Error_Base + $7000;
      B_Mail_Error_Base = B_General_Error_Base + $8000;
      B_Print_Error_Base = B_General_Error_Base + $9000;
      B_Device_Error_Base = B_General_Error_Base + $A000;
     { developer defined errors start at B_Errors_End + 1 }
      B_Errors_End = B_General_Error_Base + $FFFF;
     { General errors }
      B_No_Memory = B_General_Error_Base;
      B_IO_Error = B_General_Error_Base + 1;
      B_Permission_Denied = B_General_Error_Base + 2;
      B_Bad_Index = B_General_Error_Base + 3;
      B_Bad_Type = B_General_Error_Base + 4;
      B_Bad_Value = B_General_Error_Base + 5;
      B_MisMatched_Value = B_General_Error_Base + 6;
      B_Name_Not_Found = B_General_Error_Base + 7;
      B_Name_In_Use = B_General_Error_Base + 8;
      B_Timed_Out = B_General_Error_Base + 9;
      B_Interrupted = B_General_Error_Base + 10;
      B_Would_Block = B_General_Error_Base + 11;
      B_Canceled = B_General_Error_Base + 12;
      B_No_Init = B_General_Error_Base + 13;
      B_Busy = B_General_Error_Base + 14;
      B_Not_Allowed = B_General_Error_Base + 15;
      B_Error = -1;
      B_Ok = 0;
      B_No_Error = 0;
      B_Okay = 0;
     { Kernal kit errors }
      B_Bad_Sem_Id = B_Os_Error_Base;
      B_No_More_Sems = B_Os_Error_Base + 1;
      B_Bad_Thread_Id = B_Os_Error_Base + $100;
      B_No_More_Threads = B_Os_Error_Base + $101;
      B_Bad_Thread_State = B_Os_Error_Base + $102;
      B_Bad_Team_Id = B_Os_Error_Base + $103;
      B_No_More_Teams = B_Os_Error_Base + $104;
      B_Bad_Port_Id = B_Os_Error_Base + $200;
      B_No_More_Ports = B_Os_Error_Base + $201;
      B_Bad_Image_Id = B_Os_Error_Base + $300;
      B_Bad_Address = B_Os_Error_Base + $301;
      B_Not_An_Executable = B_Os_Error_Base + $302;
      B_Missing_Library = B_Os_Error_Base + $303;
      B_Missing_Symbol = B_Os_Error_Base + $304;
      B_Debugger_Already_Installed = B_Os_Error_Base + $400;
     { Application kit errors }
      B_Bad_Reply = B_App_Error_Base;
      B_Duplicate_Reply = B_App_Error_Base + 1;
      B_Message_To_Self = B_App_Error_Base + 2;
      B_Bad_Handler = B_App_Error_Base + 3;
      B_Already_Running = B_App_Error_Base + 4;
      B_Launch_Failed = B_App_Error_Base + 5;
      B_Ambiguous_App_Launch = B_App_Error_Base + 6;
      B_Unknown_Mime_Type = B_App_Error_Base + 7;
      B_Bad_Script_Syntax = B_App_Error_Base + 8;
      B_Launch_Failed_No_Resolve_Link = B_App_Error_Base + 9;
      B_Launch_Failed_Executable = B_App_Error_Base + 10;
      B_Launch_Failed_App_Not_Found = B_App_Error_Base + 11;
      B_Launch_Failed_App_In_Trash = B_App_Error_Base + 12;
      B_Launch_Failed_No_Preferred_App = B_App_Error_Base + 13;
      B_Launch_Failed_Files_App_Not_Found = B_App_Error_Base + 14;
      B_Bad_Mime_Sniffer_Rule = B_App_Error_Base + 15;
     { Storage kit/File system errors }
      B_File_Error = B_Storage_Error_Base;
      B_File_Not_Found = B_Storage_Error_Base + 1; { Discountinued: Use B_Entry_Not_Found in new code }
      B_File_Exists = B_Storage_Error_Base + 2;
      B_Entry_Not_Found = B_Storage_Error_Base + 3;
      B_Name_Too_Long = B_Storage_Error_Base + 4;
      B_Not_A_Directory = B_Storage_Error_Base + 5;
      B_Directory_Not_Empty = B_Storage_Error_Base + 6;
      B_Device_Full = B_Storage_Error_Base + 7;
      B_Read_Only_Device = B_Storage_Error_Base + 8;
      B_Is_a_Directory = B_Storage_Error_Base + 9;
      B_No_More_FDS = B_Storage_Error_Base + 10;
      B_Cross_Device_Link = B_Storage_Error_Base + 11;
      B_Link_Limit = B_Storage_Error_Base + 12;
      B_Busted_Pipe = B_Storage_Error_Base + 13;
      B_Unsupported = B_Storage_Error_Base + 14;
      B_Partition_Too_Small = B_Storage_Error_Base + 15;
     { Posix errors }
      E2Big = B_Posix_Error_Base + 1;
      EChild = B_Posix_Error_Base + 2;
      EDeadLk = B_Posix_Error_Base + 3;
      EFBig = B_Posix_Error_Base + 4;
      EMLink = B_Posix_Error_Base + 5;
      ENFile = B_Posix_Error_Base + 6;
      ENoDev = B_Posix_Error_Base + 7;
      ENoLck = B_Posix_Error_Base + 8;
      ENoSys = B_Posix_Error_Base + 9;
      ENoTty = B_Posix_Error_Base + 10;
      ENxIO = B_Posix_Error_Base + 11;
      EsPipe = B_Posix_Error_Base + 12;
      ESrch = B_Posix_Error_Base + 13;
      EFPos = B_Posix_Error_Base + 14;
      ESigParm = B_Posix_Error_Base + 15;
      EDom = B_Posix_Error_Base + 16;
      ERange = B_Posix_Error_Base + 17;
      EProtoType = B_Posix_Error_Base + 18;
      EProtoNoSupport = B_Posix_Error_Base + 19;
      EPFNoSupport = B_Posix_Error_Base + 20;
      EAFNoSupport = B_Posix_Error_Base + 21;
      EAddrInUse = B_Posix_Error_Base + 22;
      EAddrNotAvail = B_Posix_Error_Base + 23;
      ENetDown = B_Posix_Error_Base + 24;
      ENetUnreach = B_Posix_Error_Base + 25;
      ENetReset = B_Posix_Error_Base + 26;
      EConnAborted = B_Posix_Error_Base + 27;
      EConnReset = B_Posix_Error_Base + 28;
      EIsConn = B_Posix_Error_Base + 29;
      ENotConn = B_Posix_Error_Base + 30;
      EShutDown = B_Posix_Error_Base + 31;
      EConnRefused = B_Posix_Error_Base + 32;
      EHostUnreach = B_Posix_Error_Base + 33;
      ENoProtoOpt = B_Posix_Error_Base + 34;
      ENoBufs = B_Posix_Error_Base + 35;
      EInProgress = B_Posix_Error_Base + 36;
      EAlready = B_Posix_Error_Base + 37;
      EilSeq = B_Posix_Error_Base + 38;
      ENoMsg = B_Posix_Error_Base + 39;
      EStale = B_Posix_Error_Base + 40;
      EOverFlow = B_Posix_Error_Base + 41;
      EMsgSize = B_Posix_Error_Base + 42;
      EOpNotSupp = B_Posix_Error_Base + 43;
      ENotSock = B_Posix_Error_Base + 44;
      ENoMem = B_No_Memory;
      EAcces = B_Permission_Denied;
      EIntr = B_Interrupted;
      EIO = B_IO_Error;
      EBusy = B_Busy;
      EFault = B_Bad_Address;
      ETimedOut = B_Timed_Out;
      EAgain = B_Would_Block; { SysV compatibility }
      EWouldBlock = B_Would_Block; { BSD compatibility }
      EBadF = B_File_Error;
      EExist = B_File_Exists;
      EInval = B_Bad_Value;
      ENameTooLong = B_Name_Too_Long;
      ENoEnt = B_Entry_Not_Found;
      EPerm = B_Not_Allowed;
      ENotDir = B_Not_A_Directory;
      EIsDir = B_Is_A_Directory;
      ENotEmpty = B_Directory_Not_Empty;
      ENoSpc = B_Device_Full;
      ERoFS = B_Read_Only_Device;
      EMFile = B_No_More_FDS;
      ExDev = B_Cross_Device_Link;
      ELoop = B_Link_Limit;
      ENoExec = B_Not_An_Executable;
      EPipe = B_Busted_Pipe;
     { Media kit errors }
      B_Stream_Not_Found = B_Media_Error_Base;
      B_Server_Not_Found = B_Media_Error_Base + 1;
      B_Resource_Not_Found = B_Media_Error_Base + 2;
      B_Resource_Unavailable = B_Media_Error_Base + 3;
      B_Bad_Subscriber = B_Media_Error_Base + 4;
      B_Subscriber_Not_Entered = B_Media_Error_Base + 5;
      B_Buffer_Not_Available = B_Media_Error_Base + 6;
      B_Last_Buffer_Error = B_Media_Error_Base + 7;
     { Mail kit errors }
      B_Mail_No_Daemon = B_Mail_Error_Base;
      B_Mail_Unknown_User = B_Mail_Error_Base + 1;
      B_Mail_Wrong_Password = B_Mail_Error_Base + 3;
      B_Mail_Unknown_Host = B_Mail_Error_Base + 4;
      B_Mail_Access_Error = B_Mail_Error_Base + 5;
      B_Mail_Unknown_Field = B_Mail_Error_Base + 6;
      B_Mail_No_Recipient = B_Mail_Error_Base + 7;
      B_Mail_Invalid_Mail = B_Mail_Error_Base + 8;
     { Printing errors }
      B_No_Print_Server = B_Print_Error_Base;
     { Device kit errors }
      B_Dev_Invalid_IoCtl = B_Device_Error_Base;
      B_Dev_No_Memory = B_Device_Error_Base + 1;
      B_Dev_Bad_Drive_Num = B_Device_Error_Base + 2;
      B_Dev_No_Media = B_Device_Error_Base + 3;
      B_Dev_Unreadable = B_Device_Error_Base + 4;
      B_Dev_Format_Error = B_Device_Error_Base + 5;
      B_Dev_Timeout = B_Device_Error_Base + 6;
      B_Dev_Recalibrate_Error = B_Device_Error_Base + 7;
      B_Dev_Seek_Error = B_Device_Error_Base + 8;
      B_Dev_Id_Error = B_Device_Error_Base + 9;
      B_Dev_Read_Error = B_Device_Error_Base + 10;
      B_Dev_Write_Error = B_Device_Error_Base + 11;
      B_Dev_Not_Ready = B_Device_Error_Base + 12;
      B_Dev_Media_Changed = B_Device_Error_Base + 13;
      B_Dev_Media_Change_Requested = B_Device_Error_Base + 14;
      B_Dev_Resource_Conflict = B_Device_Error_Base + 15;
      B_Dev_Configuration_Error = B_Device_Error_Base + 16;
      B_Dev_Disabled_By_User = B_Device_Error_Base + 17;
      B_Dev_Door_Open = B_Device_Error_Base + 18;

{-------------------------------------------------------}
{ TranslationErrors.h - copyright 1998, Be Incorporated }
{-------------------------------------------------------}

    Const
      B_Translation_Base_Error = B_Translation_Error_Base;
      B_No_Translator = B_Translation_Base_Error;
      B_Illegal_Datak = B_Translation_Base_Error + 1;
      B_Not_Initialized = B_No_Init;

{--------------------------------------------------}
{ BeBuild.h - copyright 1993-1998, Be Incorporated }
{--------------------------------------------------}

    Const
      B_BeOS_Version_4 = $400;
      B_BeOS_Version_4_5 = $450;
      B_BeOs_Version_5 = $500;
      B_BeOs_Version = B_BeOs_Version_5;
      B_BeOs_Version_Maui = B_BeOs_Version_5;
     {$IfDef PowerC}
      PR2_Compatible = 1;
      PR3_Compatible = 1;
      R4_Compatible = 1;
      R4_5_Compatible = 1;
     {$Else}
     {$IfDef __PowerC}
      PR2_Compatible = 1;
      PR3_Compatible = 1;
      R4_Compatible = 1;
      R4_5_Compatible = 1;
     {$Else}
      PR2_Compatible = 0;
      PR3_Compatible = 0;
      R4_Compatible = 1;
      R4_5_Compatible = 1;
     {$EndIf} {__PowerC}
     {$EndIf} {PowerC}

{--------}
{ null.h }
{--------}

    Const
      Null = 0;

{----------}
{ size_t.h }
{----------}

    Type
      Size_T = LongWord;
      SSize_T = LongInt;

{--------}
{ time.h }
{--------}

    Const
      Clocks_Per_Sec = 1000;
      Clk_Tck = Clocks_Per_Sec;
      Max_TimeStr = 70;

    Type
      Clock_T = LongInt;
      Time_T = LongInt;
      Tm = packed Record
                    Tm_Sec,
                    Tm_Min,
                    Tm_Hour,
                    Tm_MDay,
                    Tm_Mon,
                    Tm_Year,
                    Tm_WDay,
                    Tm_YDay,
                    Tm_IsDST,
                    Tm_GmtOff: Int;
                    Tm_Zone: PChar;
                  End;

    Function Clock: Clock_T; CDecl;

    Function DiffTime( Time1, Time2: Time_T ): Double; CDecl;

    Function MkTime( Var TimePtr: Tm ): Time_T; CDecl;

    Function Time( Var Timer: Time_T ): Time_T; CDecl;

    Function ASCTime( Var TimePtr: Tm ): PString; CDecl;

    Function ASCTime_R( Var TimePtr: Tm; Buf: PString ): PString; CDecl;

    Function CTime( Var Timer: Time_T ): PString; CDecl;

    Function CTime_R( Var Timer: Time_T; Buf: PString ): PString; CDecl;

    Function GMTime( Var Timer: Time_T ): Tm; CDecl;

    Function GMTime_R( Var Timer: Time_T; Var T: Tm ): Int; CDecl;

    Function LocalTime( Var Timer: Time_T ): Tm; CDecl;

    Function LocalTime_R( Var Timer: Time_T; Var T: Tm ): Tm; CDecl;

    Function StrfTime( Var S: Char; MaxSize: Time_T; Format: PString; Var TimePtr: Tm ): Size_T; CDecl;

   {$IfDef PowerPC}

    Function __Get_Clock: Clock_T; CDecl;

    Function __Get_Time: Time_T; CDecl;

   {$EndIf}

    Procedure TZSet; CDecl;

    Function STime( Var T: Time_T ): Int; CDecl;

    Var
     {$IfDef FreePascal}
      TZName: packed array[ 1..2 ] of Char; external name 'tzname';
      Day_Light: Int; external name 'daylight';
      Time_Zone: LongInt; external name 'timezone';
     {$Else}
      TZName: packed array[ 1..2 ] of Char;
      Day_Light: Int;
      Time_Zone: LongInt;
     {$EndIf} {FP}

{------------}
{ sys_time.h }
{------------}

    Type
      TimeVal = packed Record
                         TV_Sec,
                         TV_USec: LongInt;
                       End;

      TimeZone = packed Record
                          TZ_MinutesWest,
                          TX_DSTTime: Int;
                        End;

    Function GetTimeOfDay( Var TV: TimeVal; Var Tz: TimeZone ): Int; CDecl;

    Function UTimes( Name: PString; Var Times: TimeVal ): Int; CDecl;

    Procedure TimeClear( Var TV: TimeVal );

    Function TimerIsSet( Var TV: TimeVal ): Boolean;

{-------------}
{ sys_types.h }
{-------------}

    Type
      BlkCnt_T = Int64;
      BlkSize_T = Int;
      FsblkCnt_T = Int64;
      FsFilCnt_t = Int64;
      Ino_T = Int64;
      Cnt_T = Int;
      Mode_T = Cardinal;
      NLink_T = Int;
      Dev_T = LongInt;
      Off_T = Int64;
      Pid_T = LongInt;
      UId_T = Cardinal;
      GId_T = Cardinal;
      UMode_T = Cardinal;
      Daddr_T = Int;
     {BSD}
      U_Char = Char;
      U_Short = Byte;
      U_Int = Cardinal;
      U_Long = LongWord;
     {Sysv}
      UnChar = Char;
      UShort = Byte;
      UInt = LongWord;
      ULong = LongWord;
      CAddr_T = ^Char;

{------------------------------------------------------}
{ SupportDefs.h - copyright 1993-1998, Be Incorporated }
{------------------------------------------------------}

    Type
     { shorthand type formats }
      Int8 = ShortInt;  { 8 bits }
      UInt8 = Byte;     { 8 bits }
      VInt8 = ^ShortInt; { 32 bit pointer }
      VUInt8 = ^Byte;    { 32 bit pointer }
      Int16 = Integer;   { 16 bits }
      UInt16 = Word;     { 16 bits }
      VInt16 = ^Integer; { 32 bit pointer }
      VUInt16 = ^Word;   { 32 bit pointer }
      Int32 = LongInt;     { 32 bits }
      UInt32 = LongWord;   { 32 bits }
      VInt32 = ^LongInt;   { 32 bit pointer }
      VUInt32 = ^LongWord; { 32 bit pointer }
     { descriptive formats }
      Status_T = LongInt;
      BigTime_T = Int64;
      Type_Code = LongWord;
      Perform_Code = LongWord;

     { Min_c( a, b ) := smallest in a, largest in b }
     { Max_c( a, b ) := largest in a, smallest in b }

     { definition of bool, and assignment of true = 1, false = 0 }

    Function Atomic_Add( Var Value: Int32; AddValue: Int32 ): Int32; CDecl;

    Function Atomic_And( Var value: Int32; AndValue: Int32 ): Int32; CDecl;

    Function Atomic_Or( Var Value: Int32; OrValue: Int32 ): Int32; CDecl;

{------------------------------------------------------}
{ be_setup.h - copyright 1993-1998, Be Incorporated }
{------------------------------------------------------}

   {$Define __extern_c_start = 'C' }
   {$Define __extern_c_end}
    Const
     {$IfDef PowerPC}
     { _Std }
     { __Std( ref ) ref }
     { __global() }
      __Be_OS = 2;
      __dest_os = __Be_OS;
      __MSL__ = $4011;
     {$Else}
     { __Concat( X, Y ) := X + Y }
      __GliBc__ = -2;
      __GliBx_Minor_ = 1;
     {$EndIf} {PowerPC}

{---------------------------------------------------}
{ sys_stat.h - copyright 1993-1998, Be Incorporated }
{---------------------------------------------------}

    Const
      S_Attr_Dir = $1000000000;
      S_Attr = $2000000000;
      S_Index_Dir = $4000000000;
      S_Str_Index = $100000000;
      S_Int_Index = $200000000;
      S_UInt_Index = $400000000;
      S_Long_Long_Index = $10000000;
      S_ULong_Long_Index = $20000000;
      S_Float_Index = $40000000;
      S_Double_Index = $1000000;
      S_Allow_Dups = $2000000;
      S_IfMt = $170000; { type of file }
      S_IfLnk = $120000; { symbolic link }
      S_IfReg = $100000; { regular }
      S_IfBlk = $60000; { bock special }
      S_IfDir = $40000; { directory }
      S_IfChr = $20000; { character special }
      S_Ififo = $10000; { fifo }
     { S_IsReg( m ) := ( m and S_IfMt ) = S_IfReg }
     { S_IsLnk( m ) := ( m and S_IfMt ) = S_IfLnk }
     { S_IsBlk( m ) := ( m and S_IfMt ) = S_IfBlk }
     { S_IsDir( m ) := ( m and S_IfMt ) = S_IfDir }
     { S_IsChr( m ) := ( m and S_IfMt ) = S_IfChr }
     { S_IsFifo( m ) := ( m and S_IfMt ) = S_Ififo }
     { S_IsIndex( m ) := ( m and S_Index_Dir ) = S_Index_Dir }
      S_IuMsk = $7777;
      S_IsUID = $4000;
      S_IsGID = $2000;
      S_IsVtx = $1000;
      S_IrWxu = $700;
      S_IrUsr = $400;
      S_IwUsr = $200;
      S_IxUsr = $100;
      S_IrWxg = $70;
      S_IrGrp = $40;
      S_IwGrp = $20;
      S_IxGrp = $10;
      S_Irwxo = $7;
      S_Iroth = $4;
      S_Iwoth = $2;
      S_iXoth = $1;

    Type
     { Stat structure }
      Stat = packed record
                      St_Dev: Dev_T; { device where the file resides }
                      St_Ino: Ino_T; { the file In/Out number - unique per device }
                      St_Mode: Mode_T; { Mode bits }
                      St_NLink: NLink_T; { number of hard links to the file }
                      St_UId: UId_T; { owner's user id of the file }
                      St_GId: GId_T; { owner's group id of the file }
                      St_Size: Off_T; { size in bytes of this file }
                      St_RDev: Dev_T; { device type }
                      St_BlkSize: Size_T; { preferred block size for In/Out }
                      St_aTime, { last acess time }
                      St_mTime, { last modification time }
                      St_cTime, { last change time }
                      St_CrTime: Time_T; { creation time }
                    End;

    Function ChMod( Path: PString; Mode: Mode_T ): Int; CDecl;

    Function FStat( Fd: Int; Var Buf: Stat ): Int; CDecl;

    Function LStat( Path: PString; Var St: Stat ): Int; CDecl;

    Function MkDir( Path: PString; Mode: Mode_T ): Int; CDecl;

    Function MkFifo( Path: PString; Var Buf: Stat ): Int; CDecl;

    Function Stat_( Path: PString; Var Buf: Stat ): Int; CDecl;

{------------------------------------------------}
{ fcntl.h - copyright 1993-1998, Be Incorporated }
{------------------------------------------------}

    Const
      F_DupFd = 1;
      F_getFd = 2;
      F_SetFd = 4;
      F_GetFl = 8;
      F_SetFl = $10;
      F_GetLk = $20;
      F_RdLck = $40;
      F_SetLk = $80;
      F_SetLkW = $100;
      F_UnLck = $200;
      F_WrLck = $400;
     {$IfDef Intel}
      Fd_CloExec = 1;
     {$Else}
      Fd_CloExec = $800;
     {$EndIf} {Intel}
      O_RdOnly = 0;
      O_WrOnly = 1;
      O_RdWr = 2;
      O_RWMask = 3;
      O_CloExec = $40;
      O_NonBlock = $80;
      O_Excl = $100;
      O_Creat = $200;
      O_Trunc = $400;
      O_Append = $800;
      O_NoCtty = $1000;
      O_NoTraverse = $2000;
      O_AccMode = 3;
      O_Text = $4000;
      O_Binary = $8000;
      S_IRead = $100;
      S_IWrite = $80;

    Type
      FLock = Record
                Type1,
                Whence1: Byte;
                Start1,
                Len1: Off_T;
                Pid1: Pid_T;
              End;

    Function Creat( Path: PString; Mode: Mode_T ): Int; CDecl;

    Function Open( PathName: PString; OFlags: Int; Var Extra ): Int; CDecl;

    Function FCntL( Fd, Op: Int; Var Extra ): Int; CDecl;

{-------------}
{ sys_param.h }
{-------------}

    Const
      MaxPathLen = Path_Max;
      NoFile = Open_Max;

{------------------------------------------------------}
{ StorageDefs.h - copyright 1993-1998, Be Incorporated }
{------------------------------------------------------}

    Const
      B_File_Name_Length = Name_Max;
      B_Path_Name_Length = MaxPathLen;
      B_Attr_Name_Length = B_File_Name_Length - 1;
      B_Mime_Type_Length = B_File_Name_Length - 15;
      B_Max_SymLinks = SymLinks_Max; { might be SymLink_Max, but can't find it }
      B_Read_Only = O_RdOnly;
      B_Write_Only = O_WrOnly;
      B_Read_Write = O_RdWr;
      B_Fail_If_Exists = O_Excl;
      B_Create_File = O_Creat;
      B_Erase_File = O_Trunc;
      B_Open_at_End = O_Append;
      B_File_Node = 1;
      B_SymLink_Node = 2;
      B_Directory_Node = 4;
      B_Any_Node = 7;
      Node_Flavor = ( B_Any_Node );

{---------------------------------------------}
{ OS.h - copyright 1993-1998, Be Incorporated }
{---------------------------------------------}

    Const
     { system wide constants }
      B_Os_Name_Length = 32;
      B_Page_Size = 4096;
     {$IfNDef VirtualPascal}
      B_Infinate_TimeOut = 9223372036854775807;
     {$EndIf}
     { Areas }
      B_No_Lock = 0;
      B_Lazy_Lock = 1;
      B_Full_Lock = 2;
      B_Contiguous = 3;
      B_LoMem = 4;
      B_Any_Address = 0;
      B_Exact_Address = 1;
      B_Base_Address = 2;
      B_Clone_Address = 3;
      B_Any_Kernal_Address = 4;
      B_Read_Area = 1;
      B_Write_Area = 2;
     { Semaphore control flags }
      B_Can_Interrupt = 1;
      B_Do_Not_Reschedule = 2;
      B_Check_Permission = 4;
      B_TimeOut = 8;
      B_Relative_TimeOut = 8;
      B_Absolute_TimeOut = 16;
     { alarms }
      B_One_Shot_Absolute_Alarm = 1;
      B_One_Shot_Relative_Alarm = 2;
      B_Periodic_Alarm = 3;
     { Threads }
      B_Thread_Running = 1;
      B_Thread_Ready = 2;
      B_Thread_Receiving = 3;
      B_Thread_Asleep = 4;
      B_Thread_Suspended = 5;
      B_Thread_Waiting = 6;
      B_Low_Priority = 5;
      B_Normal_Priority = 10;
      B_Display_Priority = 15;
      B_Urgent_Display_Priority = 20;
      B_Real_Time_Display_Priority = 100;
      B_Urgent_Priority = 110;
      B_Real_Time_Priority = 120;
     { Teams }
      B_System_Team = 2;
     { System information }
     {$IfDef Intel}
      B_Max_CPU_Count = 8;
     {$EndIf}
     {$IfDef PowerPC}
      B_Max_CPU_Count = 8;
     {$EndIf}
     {$IfDef AMD64}
      B_CPU_Unknown = 0;
      B_CPU_x86 = 1;
      B_CPU_x86_64 = 2;
      B_CPU_PPC = 3;
      B_CPU_PPC_64 = 4;
      B_CPU_M68K = 5;
      B_CPU_ARM = 6;
      B_CPU_Arm_64 = 7;
      B_CPU_Alpha = 8;
      B_CPU_MIPS = 9;
      B_CPU_SH = 10;
      B_CPU_Sparc = 11;
      B_CPU_Risc_V = 12;
     {$Else}
      B_CPU_PPC_601 = 1;
      B_CPU_PPC_603 = 2;
      B_CPU_PPC_603e = 3;
      B_CPU_PPC_604 = 4;
      B_CPU_PPC_604e = 5;
      B_CPU_PPC_750 = 6;
      B_CPU_PPC_686 = 13;
      B_CPU_AMD_29k = 14;
      B_CPU_X86 = 15;  { obsolete }
      B_CPU_MC6502 = 16;
      B_CPU_Z80 = 17;
      B_CPU_Alpha = 18;
      B_CPU_MIPS = 19;
      B_CPU_HPPA = 20;
      B_CPU_M68K = 21;
      B_CPU_Arm = 22;
      B_CPU_Sh = 23;
      B_CPU_Sparc = 24;
      B_CPU_Intel_X86 = $1000;
      B_CPU_Intel_Pentium = $1051;
      B_CPU_Intel_Pentium75 = $1052;
      B_CPU_Intel_Pentium_486_OverDrive = $1053;
      B_CPU_Intel_Pentium_MMX = $1054;
      B_CPU_Intel_Pentium_MMX_Model_4 = B_CPU_Intel_Pentium_MMX;
      B_CPU_Intel_Pentium_MMX_Model_8 = $1058;
      B_CPU_Intel_Pentium75_486_Overdrive = $1059;
      B_CPU_Intel_Pentium_Pro = $1061;
      B_CPU_Intel_Pentium_II = $1063;
      B_CPU_Intel_Pentium_II_Model_3 = $1063;
      B_CPU_Intel_Pentium_II_Model_5 = $1065;
      B_CPU_Intel_Celeron = $1066;
      B_CPU_Intel_Pentium_III = $1067;
      B_CPU_Intel_Pentium_III_Model_8 = $1068;
      B_CPU_AMD_X86 = $1100;
      B_CPU_AMD_K5_Model0 = $1150;
      B_CPU_AMD_K5_Model1 = $1151;
      B_CPU_AMD_K5_Model2 = $1152;
      B_CPU_AMD_K5_Model3 = $1153;
      B_CPU_AMD_K6_Model6 = $1156;
      B_CPU_AMD_K6_Model7 = $1157;
      B_CPU_AMD_K6_Model8 = $1158;
      B_CPU_AMD_K6_2 = $1158;
      B_CPU_AMD_K6_Model9 = $1159;
      B_CPU_AMD_K6_III = $1159;
      B_CPU_AMD_Athlon_Model1 = $1161;
      B_CPU_Cyrix_X86 = $1200;
      B_CPU_Cyrix_Gxm = $1254;
      B_CPU_Cyrix_6x86MX = $1260;
      B_CPU_IDT_X86 = $1300;
      B_CPU_IDT_WinChip_C6 = $1354;
      B_CPU_IDT_WinChip_2 = $1358;
      B_CPU_Rise_X86 = $1400;
      B_CPU_Rise_mP6 = $1450;
      B_CPU_X86_Vendor_Mask = $1F00;
     {$EndIf} {AMD64}
     { Enum Platform_type }
      B_BeBox_Platform = 0;
      B_Max_Platform = 1;
      B_AT_Clone_Platform = 2;
      B_Eniac_Platform = 3;
      B_Apple_II_Platform = 4;
      B_Cray_Platform = 5;
      B_Lisa_Platform = 6;
      B_TI_994A_Platform = 7;
      B_Timex_Sinclair_Platform = 8;
      B_Opac_1_Platform = 9;
      B_Hal_Platform = 10;
      B_Besm_6_Platform = 11;
      B_Me_61_Platform = 12;
      B_Nintendo_64_Platform = 13;
     {$IfDef AMD64}
      B_CPU_Vender_Unknown = 0;
      B_CPU_Vender_AMD = 1;
      B_CPU_Vender_Cyrix = 2;
      B_CPU_Vender_IDT = 3;
      B_CPU_Vender_Intel = 4;
      B_CPU_Vender_National_SemiConductor = 5;
      B_CPU_Vender_Rise = 6;
      B_CPU_Vender_Transmeta = 7;
      B_CPU_Vender_VIA = 8;
      B_CPU_Vender_IBM = 9;
      B_CPU_Vender_Motorola = 10;
      B_CPU_Vender_NEC = 11;
      B_CPU_Vender_Hygon = 12;
      B_CPU_Vender_Sun = 13;
      B_CPU_Vender_Fujitsu = 14;
     {$EndIf} {AMD64}

    Type
      Area_Id = LongInt;
      Port_Id = LongInt;
      Sem_Id = LongInt;
      Thread_Id = LongInt;
      Team_Id = LongInt;
      Area_Info = packed Record
                           Area: Area_Id;
                           Name: packed array [ 1 .. B_OS_Name_Length ] of Char;
                           Size: Size_T;
                           Lock,
                           Protection: LongWord;
                           Team: Team_Id;
                           Ram_Size,
                           Copy_Count,
                           In_Count,
                           Out_Count: LongWord;
                           Address: Pointer;
                         End;
     { Ports }
      Port_Info = packed Record
                           Port: Port_Id;
                           Team: Team_Id;
                           Name: packed array [ 1 .. B_Os_Name_Length ] of Char;
                           Capacity, { queue depth }
                           Queue_Count, { messages waiting to be read }
                           Total_Count: LongInt; { total number of messages read so far }
                         End;
     { Semaphores }
      Sem_Info = packed Record
                          Sem: Sem_Id;
                          Team: Team_Id;
                          Name: packed array [ 1 .. B_Os_Name_Length ] of Char;
                          Count: LongInt;
                          Latest_Holder: Thread_Id;
                        End;
      Thread_State = LongInt;
      Thread_Info = packed Record
                             Thread: Thread_Id;
                             Team: Team_Id;
                             Name: packed array [ 1 .. B_Os_Name_Length ] of Char;
                             State: Thread_State;
                             Priority: LongInt;
                             Sem: Sem_Id;
                             User_Time,
                             Kernal_Time: BigTime_T;
                             Stack_Base,
                             Stack_End: Pointer;
                           End;
      Team_Usage_Info = packed Record
                                 User_Time,
                                 Kernal_Time: BigTime_T;
                               End;
     {$IfDef VirtualPascal}
      {&Cdecl+}
      Thread_Func = Function( Arg: Pointer ): LongInt;
      {&Cdecl-}
     {$Else}
      Thread_Func = Function( Arg: Pointer ): LongInt; Cdecl;
     {$EndIf} {VP}
      Thread_Entry = Thread_Func;
      Team_Info = packed Record
                           Team: Team_Id;
                           Image_Count,
                           Thread_Count,
                           Area_Count: LongInt;
                           Debugger_nub_thread: Thread_Id;
                           Debugger_nub_port: Port_Id;
                           Argc: LongInt;
                           Args: packed array [ 1 .. 64 ] of Char;
                           UId: UId_T;
                           GId: GId_T;
                         End;
      CPU_Types = LongInt;
     {$IfDef Intel}
      EAx_0_Type = packed Record
                            Max_EAx: LongWord;
                            Vendor_Id: packed array [ 1 .. 12 ] of Char;
                          End;
      EAx_1_Type = packed Record
                            Stepping_Model: Byte; { Stepping: 4; Model:4 }
                            Family_Type: Byte; { Family: 4; Type: 2 }
                            Reserved_0: Word;
                            Reserved_1,
                            Features,
                            Reserved_2: LongWord;
                          End;
       EAx_2_Type = packed Record
                             Call_Num: Byte;
                             Cache_Discriptors: packed array[ 1 .. 15 ] of Byte;
                           End;
       EAx_3_Type = Packed Record
                             Reserved: packed array [ 1 .. 2 ]  of LongWord;
                             Serial_Number_High,
                             Serial_Number_Low: LongWord;
                           End;
       Regs_Type = Packed Record
                            EAx,
                            EBx,
                            EDx,
                            ECx: LongWord;
                          End;
       CPUID_Info = packed Record
                             Case Byte of
                               0:( EAx_0: EAx_0_Type );
                               1:( EAx_1: EAx_1_Type );
                               2:( EAx_2: EAx_2_Type );
                               3:( EAx_3: EAx_3_Type );
                               4:( As_Chars: packed array[ 1..16 ] of char );
                               5:( Regs: Regs_Type );
                           End;
     {$EndIf} {Intel}
      Platform_Types = LongInt;
      CPU_Info = packed Record
                          Active_Time: BigTime_T;
                         {$IfDef AMD64}
                          Enabled: LongBool; { or Boolean, WordBool}
                          Current_Frequency: UInt64;
                         {$EndIf}
                        End;
      Machine_Id = packed array [ 1 .. 2 ] of LongInt;
      System_Info = packed Record
                            {$IfDef Intel32}
                             Id: Machine_Id;
                             Boot_Time: BigTime_T;  { starting 1/1/70 }
                             CPU_Count: LongInt;
                             CPU_Type: CPU_Types;
                             CPU_Revision: LongInt;
                             CPU_Infos: packed array [ 1.. B_Max_CPU_Count ] of CPU_Info;
                             CPU_Clock_Speed, { hz }
                             Bus_Clock_Speed: Int64; { hz }
                             Platform_Type: Platform_Types;
                             Max_Pages,
                             Used_Pages,
                             Page_Faults,
                             Max_Sems,
                             Used_Sems,
                             Max_Ports,
                             Used_Ports,
                             Max_Threads,
                             Used_Threads,
                             Max_Teams,
                             Used_Teams: LongInt;
                             Kernal_Name: packed array [ 1 .. B_File_Name_Length ] of Char;
                             Kernal_Build_Date,
                             Kernel_Build_Time: packed array [ 1 .. B_OS_Name_Length ] of Char;
                             Kernel_Version: Int64;
                             _Busy_Wait_Time: BigTime_T; { reserved }
                             Pad: packed array [ 1 .. 4 ] of LongInt;
                            {$EndIf} {Intel32}
                            {$IfDef AMD64}
                             Boot_Time: BigTime_T;
                             CPU_Count: LongInt;
                             Max_Pages,
                             Used_Pages,
                             Cached_Pages,
                             Block_Cache_Pages,
                             Ignored_Pages,
                             Needed_Memory,
                             Free_Memory,
                             Max_Swap_Pages,
                             Free_Swap_Pages: UInt64;
                             Page_Faults,
                             Max_Sems,
                             Used_Sems,
                             Max_Ports,
                             Used_Ports,
                             Max_Threads,
                             Used_Threads,
                             Max_Teams,
                             Used_Teams: UInt32;
                             Kernel_Name: packed array [ 1 .. B_File_Name_Length ] of Char;
                             Kernel_Build_Date,
                             Kernel_Build_Time: packed array [ 1 .. B_OS_Name_Length ] of Char;
                             Kernel_Version: Int64;
                             ABI: LongInt;
                            {$EndIf} {AMD64}
                           End;

    Function Create_Area( Name: PString; Var Start_Addr: Pointer; Addr_Spec: LongWord; Size: Size_T; Lock, Protection: LongWord ): Area_Id; CDecl;

    Function Clone_Area( Name: PString; Var Dest_Addr: Pointer; Addr_Spec, Protection: LongWord; Source: Area_Id ): Area_Id; CDecl;

    Function Find_Area( Name: PString ): Area_Id; CDecl;

    Function Area_For( Var Addr ): Area_Id; CDecl;

    Function Delete_Area( Id: Area_Id ): Status_T; CDecl;

    Function Resize_Area( Id: Area_Id; New_Size: Size_T ): Status_T; CDecl;

    Function Set_Area_Protection( Id: Area_Id; New_Protection: LongWord ): Status_T; CDecl;

    Function _Get_Area_Info( Id: Area_Id; Var AInfo: Area_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Area_Info( Id: Area_Id; Var AInfo: Area_Info ): Status_T;

    Function _Get_Next_Area_Info( Team: Team_Id; Var Cookie: LongWord; Var AInfo: Area_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Next_Area_Info( Team: Team_Id; Var Cookie: LongWord; Var AInfo: Area_Info ): Status_T;

    Function Create_Port( Capacity: LongInt; Name: PString ): Port_Id; CDecl;

    Function Find_Port( Name: PString ): Port_Id; CDecl;

    Function Write_Port( Port: Port_Id; Code: LongInt; Var Buffer; Buf_Size: Size_T ): Status_T; CDecl;

    Function Read_Port( Port: Port_Id; Var Code: LongInt; Var Buffer; Buf_Size: Size_T ): Status_T; CDecl;

    Function Write_Port_Etc( Port: Port_Id; Code: LongInt; Var Buffer; Buf_Size: Size_T; Flags: LongWord; TimeOut: BigTime_T ): Status_T; CDecl;

    Function Read_Port_Etc( Port: Port_Id; Var Code: LongInt; Var Buffer; Buf_Size: Size_T; Flags: LongWord; TimeOut: BigTime_T ): Status_T; CDecl;

    Function Port_Buffer_Size( Port: Port_Id ): SSize_T; CDecl;

    Function Port_Buffer_Size_Etc( Port: Port_Id; Flags: LongWord; TimeOut: BigTime_T ): SSize_T; CDecl;

    Function Port_Count( Port: Port_Id ): SSize_T; CDecl;

    Function Set_Port_Owner( Port: Port_Id; Team: Team_Id ): Status_T; CDecl;

    Function Close_Port( Port: Port_Id ): Status_T; CDecl;

    Function Delete_Port( Port: Port_Id ): Status_T; CDecl;

    Function _Get_Port_Info( Port: Port_Id; Var Info: Port_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Port_Info( Port: Port_Id; Var Info: Port_Info ): Status_T;

    Function _Get_Next_Port_Info( Team: Team_Id; Var Cookie: LongInt; Var Info: Port_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Next_Port_Info( Team: Team_Id; Var Cookie: LongInt; Var Info: Port_Info ): Status_T;

    Function Create_Sem( Count: LongInt; Name: PString ): Sem_Id; CDecl;

    Function Delete_Sem( Sem: Sem_Id ): Status_T; CDecl;

    Function Acquire_Sem( Sem: Sem_Id ): Status_T; CDecl;

    Function Acquire_Sem_Etc( Sem: Sem_Id; Count: LongInt; Flags: LongWord; MicroSecond_TimeOut: BigTime_T ): Status_T; CDecl;

    Function Release_Sem( Sem: Sem_Id ): Status_T; CDecl;

    Function Release_Sem_Etc( Sem: Sem_Id; Count: LongInt; Flags: LongWord ): Status_T; CDecl;

    Function Get_Sem_Count( Sem: Sem_Id; Var Thread_Count: LongInt ): Status_T; CDecl;

    Function Set_Sem_Owner( Sem: Sem_Id; Team: Team_Id ): Status_T; CDecl;

    Function _Get_Sem_Info( Sem: Sem_Id; Var Info: Sem_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Sem_Info( Sem: Sem_Id; Var Info: Sem_Info ): Status_T;

    Function _Get_Next_Sem_Info( Team: Team_Id; Var Cookie: LongWord; Var Info: Sem_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Next_Sem_Info( Team: Team_Id; Var Cookie: LongWord ; Var Info: Sem_Info ): Status_T;

    Function Set_Alarm( When: BigTime_T; Flags: LongWord ): BigTime_T; Cdecl;

    Function Spawn_Thread( Function_Name: Thread_Func; Thread_Name: PString; Priority: LongInt; Arg: Pointer ): Thread_Id; CDecl;

    Function Kill_Thread( Thread: Thread_Id ): Status_T; CDecl;

    Function Resume_Thread( Thread: Thread_Id ): Status_T; CDecl;

    Function Suspend_Thread( Thread: Thread_Id ): Status_T; CDecl;

    Function Rename_Thread( Thread: Thread_Id; Name: PString ): Status_T; CDecl;

    Function Set_Thread_Priority( Thread: Thread_Id; New_Priority: LongInt ): Status_T; CDecl;

    Procedure Exit_Thread( Status: Status_T ); CDecl;

    Function Wait_For_Thread( Thread: Thread_Id; Var Thread_Return_Value: Status_T ): Status_T; CDecl;

    Function On_Exit_Thread( Callback: Pointer; Var Stuff; Var Data ): Status_T; CDecl;

    Function _Get_Thread_Info( Thread: Thread_Id; Var Info: Thread_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Thread_Info( Thread: Thread_Id; Var Info: Thread_Info ): Status_T;

    Function _Get_Next_Thread_Info( TmId: Team_Id; Var Cookie: LongInt; Var Info: Thread_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Next_Thread_Info( TmId: Team_Id; Var Cookie: LongInt; Var Info: Thread_Info ): Status_T;

    Function _Get_Team_Usage_Info( TmId: Team_Id; Who: LongInt; Var TI: Team_Usage_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Team_Usage_Info( TmId: Team_Id; Who: LongInt; Var Info: Team_Usage_Info ): Status_T;

   {$IfDef Intel}
   {$IfDef Kernal_Mode }

    Function _kFind_Thread( Name: PString ): Status_T; CDecl;

    Function Find_Thread( Name: PString ): Thread_Id;

   {$Else}

    Function Find_Thread( Name: PString ): Thread_Id; CDecl;

   {$EndIf} {Kernal_Mode}
   {$Else}

    Function Find_Thread( Name: PString ): Thread_Id; CDecl;

   {$EndIf} {Intel}

    Function Send_Data( Thread: Thread_Id; Code: LongInt; Var Buffer; Buffer_Size: Size_T ): Status_T; CDecl;

    Function Receive_Data( Var Sender: Thread_Id; Var Buffer; Buffer_Size: Size_T ): Status_T; CDecl;

    Function Has_Data( Thread: Thread_Id ): Boolean; CDecl;

    Function Snooze( MicroSeconds: BigTime_T ): Status_T; CDecl;

    Function Snooze_Until( Time: BigTime_T; TimeBase: Int ): Status_T; CDecl;

    Function Kill_Team( Team: Team_Id ): Status_T; CDecl;

    Function _Get_Team_Info( Team: Team_Id; Var Info: Team_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Team_Info( Team: Team_Id; Var Info: Team_Info ): Status_T;

    Function _Get_Next_Team_Info( Var Cookie: LongInt; Var Info: Team_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_Next_Team_Info( Var Cookie: LongInt; Var Info: Team_Info ): Status_T;

   {$IfDef Intel}

    Function Get_CPUID( Var Info: CPUID_Info; EAx_Register, CPU_Num: LongWord ): Status_T; CDecl;

   {$EndIf}

    Function _Get_System_Info( Var Returned_Info: System_Info; Size: Size_T ): Status_T; CDecl;

    Function Get_System_Info( Var Info: System_Info ): Status_T; CDecl;

    Function Is_Computer_On: LongInt; CDecl; { 1 if on, undefined if not }

    Function Is_Computer_On_Fire: Double; CDecl; { returns the temperature of the motherboard if on fire }

   { Time functions }
     { time is represented as the number of seconds since 0:00:00 on Jan 1, 1970
       coordinated universal time }
     { time zone is kept as an offset in seconds from the system time }

    Function Real_Time_Clock: LongWord; CDecl;

    Procedure Set_Real_Time_Clock( Secs_Since_Jan1_1970: LongInt ); CDecl;

    Function Real_Time_Clock_USecs: BigTime_T; CDecl;

    Function Set_TimeZone( Str: PString ): Status_T; CDecl;

    Function System_Time: BigTime_T; CDecl; { time since booting in microseconds }

   { Debugging calls }

    Procedure Debugger( Message: PString ); CDecl;

    Function Disable_Debugger( State: Int ): Int; CDecl;

{---------------------------------------}
{ scheduler.h - copyright 1998, Be Inc. }
{---------------------------------------}

    Const
      B_Default_Media_Priority = 0;
      B_Offline_Processing = 1;
      B_Status_Rendering = 2;
      B_User_Input_Handling = 4;
      B_Live_Video_Minipulation = 8;
      B_Video_Playback = 16;
      B_Video_Recording = 32;
      B_Live_Audio_Minipulation = 64;
      B_Audio_PlayBack = 128;
      B_Audio_Recording = 256;
      B_Live_3d_Rendering = 512;
      B_Number_Crunching = 1024;
      B_MIDI_Processing = 2048;

    Type
      Be_Task_Flags = LongInt; {temp}

    Function Suggest_Thread_Priority( What: LongWord; Period: LongInt; Jitter, Length: BigTime_T ): LongInt; CDecl;

    Function Estimate_Max_Scheduling_Latency( Th: Thread_Id ): BigTime_T; CDecl;

{--------------------------------------}
{ image.h - copyright 1993-98, Be Inc. }
{--------------------------------------}

    Const
      B_Init_Before_Function_Name = 'initialize_before';
      B_Init_After_Function_Name = 'initialize_after';
      B_Term_Before_Function_Name = 'terminate_before';
      B_Term_After_Function_Name = 'terminate_after';
     { enum Image_type }
      B_App_Image = 1;
      B_Library_Image = 2;
      B_Add_On_Image = 3;
      B_System_Image = 4;
      B_Symbol_Type_Data = $1;
      B_Symbol_Type_Text = $2;
      B_Symbol_Type_Any = $5;
      B_Flush_DCache = $1; { data cache }
      B_Flush_ICache = $4; { instruction cache }
      B_Invalidate_DCache = $2;
      B_Invalidate_ICache = $8;

    Type
      Image_Id = Int32;
      Image_Type = LongInt;
      Image_Info = packed Record
                            Id: Image_Id;
                            IType: Image_Type;
                            Sequence,
                            Init_Order: Int32;
                            Init_Routine: Procedure;
                            Term_Routine: Procedure;
                            Device: Dev_T;
                            Node: Ino_T;
                            Name: packed array [ 1 .. MaxPathLen ] of Char;
                            Text,
                            Data: Pointer;
                            Text_Size,
                            Data_Size: Int32;
                          End;

    Function Load_Image( ArgC: Int32; Var ArgV, EnvP: PString ): Thread_ID; Cdecl;

    Function Load_Add_On( Path: PString ): Image_Id; Cdecl;

    Function Unload_Add_On( ImId: Image_Id ): Status_T; Cdecl;

    Function _Get_Image_Info( Image: Image_Id; Var Info: Image_Info; Size: Size_T ): Status_T; Cdecl;

    Function _Get_Next_Image_Info( Team: Team_Id; Var Cookie: Int32; Var Info: Image_Info; Size: Size_T ): Status_T; Cdecl;

    Function Get_Image_Info( Image: Image_Id; Var Info: Image_Info ): Status_T;

    Function Get_Next_Image_Info( Team: Team_Id; Var Cookie: Int32; Var Info: Image_Info ): Status_T;

    Function Get_Image_Symbol( ImId: Image_Id; Name: PString; SClass: Int32; Var Ptr: Pointer ): Status_T; Cdecl;

    Function Get_Nth_Image_Symbol( ImId: Image_Id; Index: Int32; Buf: PString; Var BufSize, SClass: Int32; Var Ptr: Pointer ): Status_T; Cdecl;

    Procedure Clear_Caches( Var Add; Len: Size_T; Flags: UInt32 ); Cdecl;

{-----------------------------------------------------------------------------}

  Implementation

    Const
      LinkLib = 'root.so';

{-----------------------------------------------------------------------------}

{--------}
{ time.h }
{--------}

    Function Clock: Clock_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'clock';

    Function DiffTime( Time1, Time2: Time_T ): Double;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'difftime';

    Function MkTime( Var TimePtr: Tm ): Time_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'mktime';

    Function Time( Var Timer: Time_T ): Time_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'time';

    Function ASCTime( Var TimePtr: Tm ): PString;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'asctime';

    Function ASCTime_R( Var TimePtr: Tm; Buf: PString ): PString;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'asctime_r';

    Function CTime( Var Timer: Time_T ): PString;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'ctime';

    Function CTime_R( Var Timer: Time_T; Buf: PString ): PString;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'ctime_r';

    Function GMTime( Var Timer: Time_T ): Tm;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'gmtime';

    Function GMTime_R( Var Timer: Time_T; Var T: Tm ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'gmtime_r';

    Function LocalTime( Var Timer: Time_T ): Tm;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'localtime';

    Function LocalTime_R( Var Timer: Time_T; Var T: Tm ): Tm;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'localtime_r';

    Function StrfTime( Var S: Char; MaxSize: Time_T; Format: PString; Var TimePtr: Tm ): Size_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'strftime';

   {$IfDef PowerPC}

    Function __Get_Clock: Clock_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '__get_clock';

    Function __Get_Time: Time_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '__get_time';

   {$EndIf}

    Procedure TZSet;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'tzset';

    Function STime( Var T: Time_T ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'stime';

{------------}
{ sys_time.h }
{------------}

    Function GetTimeOfDay( Var TV: TimeVal; Var Tz: TimeZone ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'gettimeofday';

    Function UTimes( Name: PString; Var Times: TimeVal ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'utimes';

    Procedure TimeClear( Var TV: TimeVal );
      Begin
        TV.TV_Sec := 0;
        TV.TV_USec := 0;
      End;

    Function TimerIsSet( Var TV: TimeVal ): Boolean;
      Begin
        TimerIsSet := ( TV.TV_Sec or TV.TV_USec ) <> 0;
      End;

{---------------}
{ SupportDefs.h }
{---------------}

    Function Atomic_Add( Var Value: Int32; AddValue: Int32 ): Int32;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'atomic_add';

    Function Atomic_And( Var value: Int32; AndValue: Int32 ): Int32;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'atomic_and';

    Function Atomic_Or( Var Value: Int32; OrValue: Int32 ): Int32;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'atomic_or';

{------------}
{ sys_stat.h }
{------------}

    Function ChMod( Path: PString; Mode: Mode_T ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'chmod';

    Function FStat( Fd: Int; Var Buf: Stat ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'fstat';

    Function LStat( Path: PString; Var St: Stat ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'lstat';

    Function MkDir( Path: PString; Mode: Mode_T ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'mkdir';

    Function MkFifo( Path: PString; Var Buf: Stat ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'mkfifo';

   Function Stat_( Path: PString; Var Buf: Stat ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'stat';

{---------}
{ fcntl.h }
{---------}

    Function Creat( Path: PString; Mode: Mode_T ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'creat';

    Function Open( PathName: PString; OFlags: Int; Var Extra ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'open';

    Function FCntL( Fd, Op: Int; Var Extra ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'fcntl';

{------}
{ OS.h }
{------}

    Function Create_Area( Name: PString; Var Start_Addr: Pointer; Addr_Spec: LongWord; Size: Size_T; Lock, Protection: LongWord ): Area_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'create_area';

    Function Clone_Area( Name: PString; Var Dest_Addr: Pointer; Addr_Spec, Protection: LongWord; Source: Area_Id ): Area_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'clone_area';

    Function Find_Area( Name: PString ): Area_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'find_area';

    Function Area_For( Var Addr ): Area_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'area_for';

    Function Delete_Area( Id: Area_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'delete_area';

    Function Resize_Area( Id: Area_Id; New_Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'resize_area';

    Function Set_Area_Protection( Id: Area_Id; New_Protection: LongWord ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_area_protection';

    Function _Get_Area_Info( Id: Area_Id; Var AInfo: Area_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_area_info';

    Function Get_Area_Info( Id: Area_Id; Var AInfo: Area_Info ): Status_T;
      Begin
        Get_Area_Info := _Get_Area_Info( Id, AInfo, SizeOf( AInfo ) );
      End;

    Function _Get_Next_Area_Info( Team: Team_Id; Var Cookie: LongWord; Var AInfo: Area_Info; Size: Size_T ): Status_T;
      {$IfDef FreePascal} CDecl; {$EndIf}
       external LinkLib name '_get_next_area_info';

    Function Get_Next_Area_Info( Team: Team_Id; Var Cookie: LongWord; Var AInfo: Area_Info ): Status_T;
      Begin
        Get_Next_Area_Info := _Get_Next_Area_Info( Team, Cookie, AInfo, SizeOf( AInfo ) );
      End;

    Function Create_Port( Capacity: LongInt; Name: PString ): Port_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'create_port';

    Function Find_Port( Name: PString ): Port_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'find_port';

    Function Write_Port( Port: Port_Id; Code: LongInt; Var Buffer; Buf_Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'write_port';

    Function Read_Port( Port: Port_Id; Var Code: LongInt; Var Buffer; Buf_Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'read_port';

    Function Write_Port_Etc( Port: Port_Id; Code: LongInt; Var Buffer; Buf_Size: Size_T; Flags: LongWord; TimeOut: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'write_port_etc';

    Function Read_Port_Etc( Port: Port_Id; Var Code: LongInt; Var Buffer; Buf_Size: Size_T; Flags: LongWord; TimeOut: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'read_port_etc';

    Function Port_Buffer_Size( Port: Port_Id ): SSize_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'port_buffer_size';

    Function Port_Buffer_Size_Etc( Port: Port_Id; Flags: LongWord; TimeOut: BigTime_T ): SSize_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'port_buffer_size_etc';

    Function Port_Count( Port: Port_Id ): SSize_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'port_count';

    Function Set_Port_Owner( Port: Port_Id; Team: Team_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_port_owner';

    Function Close_Port( Port: Port_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'close_port';

    Function Delete_Port( Port: Port_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'delete_port';

    Function _Get_Port_Info( Port: Port_Id; Var Info: Port_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_port_info';

    Function Get_Port_Info( Port: Port_Id; Var Info: Port_Info ): Status_T;
      Begin
        Get_Port_Info := _Get_Port_Info( Port, Info, SizeOf( Info ) );
      End;

    Function _Get_Next_Port_Info( Team: Team_Id; Var Cookie: LongInt; Var Info: Port_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_next_port_info';

    Function Get_Next_Port_Info( Team: Team_Id; Var Cookie: LongInt; Var Info: Port_Info ): Status_T;
      Begin
        Get_Next_Port_Info := _Get_Next_Port_Info( Team, Cookie, Info, SizeOf( Info ) );
      End;

    Function Create_Sem( Count: LongInt; Name: PString ): Sem_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'create_sem';

    Function Delete_Sem( Sem: Sem_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'delete_sem';

    Function Acquire_Sem( Sem: Sem_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'acquire_sem';

    Function Acquire_Sem_Etc( Sem: Sem_Id; Count: LongInt; Flags: LongWord; MicroSecond_TimeOut: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'acquire_sem_etc';

    Function Release_Sem( Sem: Sem_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'release_sem';

    Function Release_Sem_Etc( Sem: Sem_Id; Count: LongInt; Flags: LongWord ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'release_sem_etc';

    Function Get_Sem_Count( Sem: Sem_Id; Var Thread_Count: LongInt ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_sem_count'; { be careful }

    Function Set_Sem_Owner( Sem: Sem_Id; Team: Team_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_sem_owner';

    Function _Get_Sem_Info( Sem: Sem_Id; Var Info: Sem_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_sem_info';

    Function Get_Sem_Info( Sem: Sem_Id; Var Info: Sem_Info ): Status_T;
      Begin
        Get_Sem_Info := _Get_Sem_Info( Sem, Info, SizeOf( Info ) );
      End;

    Function _Get_Next_Sem_Info( Team: Team_Id; Var Cookie: LongWord; Var Info: Sem_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_next_sem_info';

    Function Get_Next_Sem_Info( Team: Team_Id; Var Cookie: LongWord ; Var Info: Sem_Info ): Status_T;
      Begin
        Get_Next_Sem_Info := _Get_Next_Sem_Info( Team, Cookie, Info, SizeOf( Info ) );
      End;

    Function Set_Alarm( When: BigTime_T; Flags: LongWord ): BigTime_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_alarm';

    Function Spawn_Thread( Function_Name: Thread_Func; Thread_Name: PString; Priority: LongInt; Arg: Pointer ): Thread_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'spawn_thread';

    Function Kill_Thread( Thread: Thread_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'kill_thread';

    Function Resume_Thread( Thread: Thread_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'resume_thread';

    Function Suspend_Thread( Thread: Thread_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'suspend_thread';

    Function Rename_Thread( Thread: Thread_Id; Name: PString ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'rename_thread';

    Function Set_Thread_Priority( Thread: Thread_Id; New_Priority: LongInt ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_thread_priority';

    Procedure Exit_Thread( Status: Status_T );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'exit_thread';

    Function Wait_For_Thread( Thread: Thread_Id; Var Thread_Return_Value: Status_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'wait_for_thread';

    Function On_Exit_Thread( Callback: Pointer; Var Stuff; Var Data ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'on_exit_thread';

    Function _Get_Thread_Info( Thread: Thread_Id; Var Info: Thread_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_thread_info';

    Function Get_Thread_Info( Thread: Thread_Id; Var Info: Thread_Info ): Status_T;
      Begin
        Get_Thread_Info := _Get_Thread_Info( Thread, Info, SizeOf( Info ) );
      End;

    Function _Get_Next_Thread_Info( TmId: Team_Id; Var Cookie: LongInt; Var Info: Thread_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_next_thread_info';

    Function Get_Next_Thread_Info( TmId: Team_Id; Var Cookie: LongInt; Var Info: Thread_Info ): Status_T;
      Begin
        Get_Next_Thread_Info := _Get_Next_Thread_Info( TmId, Cookie, Info, SizeOf( Info ) );
      End;

    Function _Get_Team_Usage_Info( TmId: Team_Id; Who: LongInt; Var TI: Team_Usage_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_team_usage_info';

    Function Get_Team_Usage_Info( TmId: Team_Id; Who: LongInt; Var Info: Team_Usage_Info ): Status_T;
      Begin
        Get_Team_Usage_Info := _Get_Team_Usage_Info( TmId, Who, Info, SizeOf( Info ) );
      End;

   {$IfDef Intel}
   {$IfDef Kernal_Mode }

    Function _kFind_Thread( Name: PString ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_kfind_thread';

    Function Find_Thread( Name: PString ): Thread_Id;
      Var
        Return: Thread_Id;
      Begin
        If Name <> Nil
          then
            Asm
              Mov EAx, 4; {movl %%fs:4,%%eax \n\t}
              Mov Return, EAx {=a}
            End
          else
            Return := _kFind_Thread( Name );
        Find_Thread := Return
      End;

   {$Else}

    Function Find_Thread( Name: PString ): Thread_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'find_thread';

   {$EndIf} {Kernal_Mode}
   {$Else}

    Function Find_Thread( Name: PString ): Thread_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'find_thread';

   {$EndIf} {Intel}

    Function Send_Data( Thread: Thread_Id; Code: LongInt; Var Buffer; Buffer_Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'send_data';

    Function Receive_Data( Var Sender: Thread_Id; Var Buffer; Buffer_Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'receive_data';

    Function Has_Data( Thread: Thread_Id ): Boolean;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'has_data';

    Function Snooze( MicroSeconds: BigTime_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'snooze';

    Function Snooze_Until( Time: BigTime_T; TimeBase: Int ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'snooze_until';

    Function Kill_Team( Team: Team_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'kill_team';

    Function _Get_Team_Info( Team: Team_Id; Var Info: Team_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_team_info';

    Function Get_Team_Info( Team: Team_Id; Var Info: Team_Info ): Status_T;
      Begin
        Get_Team_Info := _Get_Team_Info( Team, Info, SizeOf( Info ) );
      End;

    Function _Get_Next_Team_Info( Var Cookie: LongInt; Var Info: Team_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_next_team_info';

    Function Get_Next_Team_Info( Var Cookie: LongInt; Var Info: Team_Info ): Status_T;
      Begin
        Get_Next_Team_Info := _Get_Next_Team_Info( Cookie, Info, SizeOf( Info ) );
      End;

   {$IfDef Intel}

    Function Get_CPUID( Var Info: CPUID_Info; EAx_Register, CPU_Num: LongWord ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_cpuid';

   {$EndIf}

    Function _Get_System_Info( Var Returned_Info: System_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
     {$IfDef AMD64}
       Begin
         _Get_System_Info := 0;
       End;
     {$Else}
      external LinkLib name '_get_system_info';
     {$EndIf}

    Function Get_System_Info( Var Info: System_Info ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
     {$IfDef AMD64}
      external LinkLib name 'get_system_info';
     {$Else}
      Begin
        Get_System_Info := _Get_System_Info( Info, SizeOf( Info ) );
      End;
     {$EndIf} {AMD64}

    Function Is_Computer_On: LongInt; { 1 if on, undefined if not }
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'is_computer_on';

    Function Is_Computer_On_Fire: Double; { returns the temperature of the motherboard if on fire }
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'is_computer_on_fire';

    Function Real_Time_Clock: LongWord;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'real_time_clock';

    Procedure Set_Real_Time_Clock( Secs_Since_Jan1_1970: LongInt );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'set_real_time_clock';

    Function Real_Time_Clock_USecs: BigTime_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'real_time_clock_usecs';

    Function Set_TimeZone( Str: PString ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
     {$IfDef AMD64}
      Begin
       {$Warning Haiku-64 doesn't appear to support this function }
        Set_TimeZone := 0;
      End;
     {$Else}
      external LinkLib name 'set_timezone';
     {$EndIf}

    Function System_Time: BigTime_T; { time since booting in microseconds }
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'system_time';

    Procedure Debugger( Message: PString );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'debugger';

    Function Disable_Debugger( State: Int ): Int;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'disable_debugger';

{-------------}
{ scheduler.h }
{-------------}

    Function Suggest_Thread_Priority( What: LongWord; Period: LongInt; Jitter, Length: BigTime_T ): LongInt;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'suggest_thread_priority';

    Function Estimate_Max_Scheduling_Latency( Th: Thread_Id ): BigTime_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'estimate_max_scheduling_latency';

{---------}
{ image.h }
{---------}

    Function Load_Image( ArgC: Int32; Var ArgV, EnvP: PString ): Thread_ID;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'load_image';

    Function Load_Add_On( Path: PString ): Image_Id;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'load_add_on';

    Function Unload_Add_On( ImId: Image_Id ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'unload_add_on';

    Function _Get_Image_Info( Image: Image_Id; Var Info: Image_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_image_info';

    Function _Get_Next_Image_Info( Team: Team_Id; Var Cookie: Int32; Var Info: Image_Info; Size: Size_T ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name '_get_next_image_info';

    Function Get_Image_Info( Image: Image_Id; Var Info: Image_Info ): Status_T;
      Begin
        Get_Image_Info := _Get_Image_Info( Image, Info, SizeOf( Info ) );
      End;

    Function Get_Next_Image_Info( Team: Team_Id; Var Cookie: Int32; Var Info: Image_Info ): Status_T;
      Begin
        Get_Next_Image_Info := _Get_Next_Image_Info( Team, Cookie, Info, SizeOf( Info ) );
      End;

    Function Get_Image_Symbol( ImId: Image_Id; Name: PString; SClass: Int32; Var Ptr: Pointer ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_image_symbol';

    Function Get_Nth_Image_Symbol( ImId: Image_Id; Index: Int32; Buf: PString; Var BufSize, SClass: Int32; Var Ptr: Pointer ): Status_T;
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'get_nth_image_symbol';

    Procedure Clear_Caches( Var Add; Len: Size_T; Flags: UInt32 );
     {$IfDef FreePascal} CDecl; {$EndIf}
      external LinkLib name 'clear_caches';

{-----------------------------------------------------------------------------}

  End.


