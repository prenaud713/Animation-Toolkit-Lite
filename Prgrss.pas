(*****************************************************************************

  Unit Progress
    version 1.05

  This unit holds a few routines used for updating progress values.

  Versions
    1.00 - Original unit derived from DimLoad?.
    1.01 - Updated code for tracing.
    1.02 - Updated code to increase speed and reduce code size.
    1.03 - Added Arm 32-bit assembler code.
    1.04 - Fixed minor bug.
    1.05 - Added Arm 64-bit assembler code.

  Features:
    None noted.

  Limitations:
    None noted.

  Authors:
    Paul Renaud - 2020-2024, 2016-2018

  Dedication:
    To St. Basil.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64),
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

Unit Prgrss;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+}  { Set up unit for overlaying & Numeric co-processor }
   {$EndIf}

(***************************************

  Procedure:  Update progress.

    This procedure updates the progress
    indicator by the amount sent to it.

***************************************)

    Procedure Update_Progress( Var Progress: Word; Amount: Word );

(*************************************************

  Function:  Calculate progress increment.

    This function calculates the value to add to
    the progress indicator as the structure is
    read in or written out.

*************************************************)

    Function Calculate_Progress_Increment( Progress, Total_Progress: LongInt ): Integer;

(***************************************

  Function:  Calculate progress.

    This function takes two values, the
    current elements and the total
    elements and returns a word value
    that reflects the proportion of the
    progress obtained.

***************************************)

    Function Calculate_Progress( Current_Element, Total_Elements: LongInt ): Word;

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Update progress.

    As previously defined.

***************************************)

    Procedure Update_Progress( Var Progress: Word; Amount: Word );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Update_Progress starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Progress
          Mov Bx, Amount
          Lock
            Add word ptr [ RAx ], Bx
          JNC @Done
          Mov word ptr [ RAx ], $FFFF
          @Done:
        End [ 'RAx', 'RBx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Progress
          Mov Bx, Amount
          Lock
            Add [ EAx ], Bx
          JNC !Done
          Mov word ptr [ EAx ], $FFFF
          !Done:
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Mov EAx, Progress
          Mov Bx, Amount
          Lock
            Add [ EAx ], Bx
          JNC @Done
          Mov word ptr [ EAx ], $FFFF
          @Done:
          Pop EBx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Progress
          LdRH R1, Amount
          LdRH R2, [ R0 ]
          Mov R3, #0xFF
          OrR R3, R3, #0xFF00
          Add R2, R2, R1
          Cmp R2, R3
          MovGE R2, R3
          StRH R2, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Progress
          LdRH W1, Amount
          LdRH W2, [ X0 ]
          Mov W3, #0xFF
          OrR W3, W3, #0xFF00
          Add W2, W2, W1
          Cmp W2, W3
          B.Lt .LOver
          Mov W2, W3
          .LOver:
          StRH W2, [ X0 ]
        End [ 'X0', 'W1', 'W2', 'W3' ];
       {$Else}
        If ( Progress + Amount ) <= $FFFF
          then
            Inc( Progress, Amount );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Update_Progress finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(************************************************

  Function:  Calculate progress increment.

    As previously defined.

************************************************)

    Function Calculate_Progress_Increment( Progress, Total_Progress: LongInt ): Integer;
      Const
        Title = 'Calculate_Progress_Increment';
      Var
        My_Result: Integer;
        Progress_Left: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{$IfDef Old}
        Progress_Left := ( $FFFF - Progress ) div 2;
        If Total_Progress > 0
          then
            My_Result := Trunc( Progress_Left div Total_Progress )
          else
            My_Result := 1;
        If My_Result <= 0
          then
            My_Result := 1;
{$Else}
        If Total_Progress > 0
          then
            Begin
              Progress_Left := word( ( $FFFF - Progress ) div 2 );
              My_Result := Progress_Left div Total_Progress;
              If My_Result <= 0
                then
                  My_Result := 1;
            End
          else
            My_Result := 1;
{$EndIf}

       { Set the return value }
        Calculate_Progress_Increment := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate progress.

    As previously defined.

***************************************)

    Function Calculate_Progress( Current_Element, Total_Elements: LongInt ): Word;
      Var
        Hold: Double;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Progress starting' );
       {$EndIf}
{$IfDef Old}
        Hold := Current_Element;
        If Total_Elements <> 0
          then
            My_Result := Trunc( ( Hold * $FFFF ) / Total_Elements )
          else
            My_Result := 0;
{$Else}
        If Total_Elements > 0
          then
            Begin
              Hold := Current_Element;
              My_Result := Trunc( ( Hold * $FFFF ) / Total_Elements );
            End
          else
            My_Result := 0;
{$EndIf}
       { Set the return value }
        Calculate_Progress := Word( My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Calculate_Progress finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if needed.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'Prgrss.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Prgrss initialized' );
   {$EndIf}
  End.



