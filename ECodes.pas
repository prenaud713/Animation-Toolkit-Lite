(*****************************************************************************

  ECodes
    Unit version 1.3

  This unit contains shared error codes.

  Features:
    Contains shared error codes.

  Versions
    1.00 - Version derived from many units.
    1.10 - Added additional error codes.
    1.11 - Moved MaxAvail here to save space.
    1.20 - Removed MaxAvail and replaced with BlockAvail.
    1.30 - Updated overlay code for Turbo Pascal.

  Authors:
    Paul Renaud - 2021, 2015-2019, 2002-2003, 1999-2000, 1996, 1992.

  Dedication:
    To God our almighty father.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 5+
    Free Pascal versions 1+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful, but
  WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
  or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
  for more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit ECodes;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Const
     { These define common error codes }
      No_Error = 0;
      Invalid_Function = 1;
      File_Not_Found = 2;
      Path_Not_Found = 3;
      Out_Of_File_Handles = 4;
      Too_Many_Open_Files = 4;
      Unavailable = 5;
      Access_Denied = 5;
      Invalid_Handle = 6;
      Arena_Trashed = 7;
      Not_Enough_Memory = 8;
      Invalid_Block = 9;
      Unexpected_EOF = 10;
      Bad_Environment = 10;
      Bad_Format = 11;
      Invalid_Access = 12;
      Invalid_Data = 13;
      Invalid_Drive = 15;
      Current_Directory = 16;
      Not_Same_Devide = 17;
      No_More_Files = 18;
      Write_Protect = 19;
      Bad_Unit = 20;
      Not_Ready = 21;
      Bad_Command = 22;
      Cyclic_Redundancy_Check = 23;
      Bad_Length = 24;
      Seek_Error = 25;
      Not_DOS_Disk = 26;
      Sector_Not_Found = 27;
      Out_Of_Paper = 28;
      Write_Fault = 29;
      Read_Fault = 30;
      Gen_Failure = 31;
      Sharing_Violation = 32;
      Lock_Violation = 33;
      Wrong_Disk = 34;
      FCB_Unavailable = 35;
      Sharing_Buffer_Exceeded = 36;
      Code_Page_Mismatched = 37;
      Handle_EOF = 38;
      Handle_Disk_Full = 39;
      Not_Supported = 50;
      REM_Not_List = 51;
      Dup_Name = 52;
      Bad_NetPath = 53;
      Network_Busy = 54;
      Dev_Not_Exist = 55;
      Too_Many_Cmds = 56;
      ADAP_Hdw_Err = 57;
      Bad_Net_Resp = 58;
      Unexp_Net_Err = 59;
      Bad_REM_Adap = 60;
      PrintQ_Full = 61;
      No_Spool_Space = 62;
      Print_Cancelled = 63;
      NetName_Deleted = 64;
      Network_Access_Denied = 65;
      Bad_Dev_Type = 66;
      Bad_Net_Name = 67;
      Too_Many_Names = 68;
      Too_Many_Sess = 69;
      Sharing_Paused = 70;
      Req_Not_Accep = 71;
      File_Exists = 80;
      Duplicate_FCB = 81;
      Cannot_Make = 82;
      Fail_I24 = 83;
      Out_Of_Structures = 84;
      Already_Assigned = 85;
      Invalid_Password = 86;
      Invalid_Parameter = 87;
      Net_Write_Fault = 88;
      No_Proc_Slots = 89;
      Not_Frozen = 90;
      TST_Overflow = 91;
      TST_Duplicate = 92;
      No_Items = 93;
      Interrupt = 95;
      No_Input = 100;
      Disk_Read_Error = 100;
      Disk_Write_Error = 101;
      File_Not_Assigned = 102;
      File_Not_Open = 103;
      File_Not_Open_For_Input = 104;
      File_Not_Open_For_Output = 105;
      Invalid_Format = 106;
      Invalid_Numeric_Format = 106;
      Disk_Change = 107;
      Drive_Locked = 108;
      Broken_Pipe = 109;
      File_Open_Failed = 110;
      Buffer_Overflow = 111;
      Disk_Full = 112;
      No_More_Search_Handles = 113;
      Invalid_Target_Handle = 114;
      Invalid_Name = 123;
      Invalid_Level = 124;
      Monitors_Not_Supported = 164;
      Division_By_Zero = 200;
      Out_Of_Range = 201;
      Range_Check_Error = 201;
      Stack_Overflow = 202;
      Stack_Overflow_Error = 202;
      Heap_Overflow = 203;
      Heap_Overflow_Error = 203;
      Out_Of_Memory = 203;
      Memory_Allocation_Error = 203;
      Invalid_Pointer = 204;
      Invalid_Pointer_Operation = 204;
      Floating_Point_Overflow = 205;
      Floating_Point_Underflow = 206;
      Invalid_Floating_Point_Operation = 207;
      Inexact_Floating_Point_Result = 208;
      Denormalized_Floating_Point_Operand = 209;
      Object_Uninitialized = 210;
      Object_Not_Initialized = 210;
      Invalid_Structure = 210;
      Arithmetic_Overflow = 215;
      Access_Violation = 216;
      Unhanded_Exception = 217;
      Exception_Occured = 217;
      TimeOut_Error = 220;
      Invalid_Call = 1001;
      Stack_Empty = 1002;

    Type
     { Defines type for returning values }
     {$IfDef CPU64}
      Maximum_Size = Int64;
     {$Else}
      Maximum_Size = LongInt;
     {$EndIf}

     { Extra definitions }
     {$IfDef TurboPascal}
      Word_Type = Word;
      Integer_Type = Integer;
     {$Else}
     {$IfDef VirtualPascal}
      Word_Type = Cardinal;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef FreePascal}
      Word_Type = Cardinal;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef SpeedPascal}
      Word_Type = LongWord;
      Integer_Type = LongInt;
     {$Else}
     {$IfDef Delphi}
      Word_Type = LongWord;
      Integer_Type = LongInt;
     {$Else}
      Word_Type = LongWord;
      Integer_Type := LongIn;
     {$EndIf} {D}
     {$EndIf} {SP}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {TP}

(***************************************

  Function:  Block Available.

    This function returns the maximum
    size block that can be allocated at
    the time it is called.

***************************************)

    Function BlockAvail: Maximum_Size;

(***************************************

  Procedure:  Write out.

    This procedure is used to write to a
    special tracing file if activated.
    It's intended for entry and exit
    routines only.  This procedure is
    not thread safe.

***************************************)

   {$IfDef PTrace}
    Procedure WriteOut( Data: String );
   {$EndIf}

(***************************************

  Procedure:  Write out Integer.

    This procedure is used to write to a
    special tracing file if activated.
    It's intended for entry and exit
    routines only.  This procedure is
    not thread safe.

***************************************)

   {$IfDef PTrace}
    Procedure WriteOutInt( Data: String; Value: LongInt );
   {$EndIf}

{----------------------------------------------------------------------------}

  Implementation

   {$IfDef PTrace}
    Const
     { Defines the name of the trace file }
      File_Name = 'ECodes.Txt';

    Var
     { This holds the file structure }
      Trace_File: Text;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Block Available.

    As previously defined.

***************************************)

    Function BlockAvail: Maximum_Size;
      Var
        Hold: Maximum_Size;
      Begin
       {$IfDef FreePascal}
       {$IfDef CPU64}
        BlockAvail := $0FFFFFFFFFFFFFF;
       {$Else}
        BlockAvail := $0FFFFFFF;
       {$EndIf} {CPU64}
       {$Else}
       {$IfDef Delphi}
        BlockAvail := $FFFFFFF;
       {$Else}
       { Get the available memory }
        Hold := MaxAvail;
       {$IfDef MSDOS}
        If Hold > $FFFF
          then
            Hold := $FFFF;
       {$EndIf} {DOS}
        BlockAvail := Hold;
       {$EndIf} {D}
       {$EndIf} {FP}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write out.

    As previously defined.

***************************************)

    Procedure WriteOut( Data: String );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef PTrace}
        {$I-} { Disable I/O error checking }
       { Attempt to append to the file }
        Append( Trace_File );
        My_Result := IOResult;
        If My_Result = 0
          then
            Begin
             { Write the data to the file }
              WriteLn( Trace_File, Data );
              My_Result := IOResult;
            End;
        If My_Result = 0
          then
            Begin
             { Close the file to save data }
              Close( Trace_File );
              My_Result := IOResult;
            End;
        {$I+} { Enable I/O error checking }
       {$EndIf} {PTrace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write out Integer.

    As previously defined.

***************************************)

    Procedure WriteOutInt( Data: String; Value: LongInt );
      Var
        My_Result: LongInt;
      Begin
       {$IfDef PTrace}
        {$I-} { Disable I/O error checking }
       { Attempt to append to the file }
        Append( Trace_File );
        My_Result := IOResult;
        If My_Result = 0
          then
            Begin
             { Write the data to the file }
              WriteLn( Trace_File, Data, ' ', Value );
              My_Result := IOResult;
            End;
        If My_Result = 0
          then
            Begin
             { Close the file to save data }
              Close( Trace_File );
              My_Result := IOResult;
            End;
        {$I+} { Enable I/O error checking }
       {$EndIf} {PTrace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the trace
    file.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef PTrace}
       {$I-} { Diable I/O error checking }
       { Assign the file name }
        Assign( Trace_File, File_Name );
       { Clear the file }
        ReWrite( Trace_File );
       { Check the result }
        My_Result := IOResult;
        If My_Result <> 0
          then
            RunError( My_Result );
        WriteLn( Trace_File, 'ECodes initialized' );
        My_Result := IOResult;
        If My_Result = 0
          then
            Close( Trace_File )
          else
            RunError( My_Result );
       {$I+} { Enable I/O error checking }
       {$EndIf} {PTrace}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Initialize the unit.

***************************************)

  Begin
   {$IfDef PTrace}
    Initialize;
   {$EndIf}
  End.



