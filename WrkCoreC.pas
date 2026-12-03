(*****************************************************************************

  Work Core Common
    Unit version 2.12

  This unit holds a base structure for the work object.

  How it works:
    This unit was derived from the Work Core units to consolidate code that
    was common to both units.

  Features:
    Use of Semaphores and various multi-tasking support is included for use
      in concurrent programming situations.

  Limitations:

  Versions
    1.00 - derived from the Work core TrueColor and Work core 8 Units to
           reduce code complexity.
    1.01 - Minor changes to assembler code.
    1.02 - Fixed several memory bugs.
    2.00 - Major rewrite to reduce memory usage with B-Trees.
    2.01 - Small adjustment to assembler code for increased performance.
    2.10 - Added Arm 32-bit/64-bit assembler code.
    2.11 - Revised sorting code to eliminate bug.
    2.12 - Various assembler optimizations.

  Authors:
    Paul Renaud - 2015-2025, 2003-1996, 1992.

  Dedication:
    To my cousin Dawn.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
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

Unit WrkCoreC;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set up unit for overlays }
   {$EndIf}

    Uses
      BaseTree,
      ImgBase,
      Semaphor;

    Const
     { Defines the maximum rows allowed }
      Maximum_Row = 2000;

    Type
     { This holds the total amount of points allowed in the row structure }
      Amount_Range = 0 .. Maximum_Row;

     { Defines the range of data to use for drawing }
      Y_Range = 0 .. Maximum_Height;

     { This structure holds the data of the row values }
      Row_Array = packed Array[ Amount_Range ] of Integer_Type;
      Row_Type = Record
                   Amount: Amount_Range;
                   Values: Row_Array;
                 End;

     { This holds the alternate structure of the integers }
      Filling_Type = packed Array[ Y_Range ] of Integer_Type;

     { This variable holds the various data structures }
      Work_Area_Type = Record
                         Case Byte of
                          0: ( Row: Row_Type );
                          1: ( Filling_List: Filling_Type );
                       End;

      List_Record = Record
                      Y_,
                      Start,
                      Finish: Integer_Type;
                    End;

     { Defined to hold the job information }
      Work_Core_Type = Object( Tree_Type )
                         Work_Area: Work_Area_Type;
                         List_Maximum: Y_Range;
                         Constructor Create( Var My_Result: Integer_Type );
                        {$IfDef FreePascal}
                         Destructor  Destroy;
                        {$Else}
                         Destructor  Destroy( Var My_Result: Integer_Type );
                        {$EndIf}
                         Function  Add_Row( Num1, Num2: Integer_Type ): Boolean;
                         Procedure Clear;
                         Procedure Clear_Y_Coordinate_List;
                         Function  Equal( Var DataA, DataB ): Boolean; virtual;
                         Function  Less_Than( Var DataA, DataB ): Boolean; virtual;
                         Procedure Pixel( X, Y: LongInt );
                       End;

    Const
     { Defines the range for the rows. }
     {$IfDef MSDOS}
      Y_Limit: Y_Range = 1000;
     {$Else}
      Y_Limit: Y_Range = 4900;
     {$EndIf}

(***************************************

  Procedure:  Sort and eliminate extras.

    This procedure sorts the list then
    eliminates the extra points from the
    row structure.  This is because the
    data doesn't always match the
    drawing.

***************************************)

    Procedure Sort_And_Eliminate_Extras( Var Row: Row_Type );

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternative assembly code for speed }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates faster code }
    {$UnDef Faster}
    {$Define Faster}

   { Generates additional code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { Disable faster code for Delphi }
    {$IfDef Delphi}
     {$UnDef Faster}
    {$EndIf}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      MemLock,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      MiscBase;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Quick Sort.

    This procedure sorts the row
    structure.  This is because the data
    isn't stored in order.

***************************************)


    Procedure QSort( Var Row: Row_Type; My_Low, My_High: Word_Type );
      Var
       {$IfDef Arm}
        Array_Pointer: ^Row_Array;
       {$EndIf}
        New_Low,
        New_High,
        Temporary: Integer_Type;
        Examine: Word_Type;
        Done: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'QSort starting' );
       {$EndIf}
        If My_Low >= My_High
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'QSort exiting' );
             {$EndIf}
              Exit;
            End;
       {$IfNDef Optimize}
       { This is a bubble sort }
        New_Low := My_Low;
        New_High := My_High;
        Repeat
          Done := True;
          For Examine := New_Low to Pred( New_High ) do
            If Row.Values[ Examine ] > Row.Values[ Succ( Examine ) ]
              then
                Begin
                  Temporary := Row.Values[ Examine ];
                  Row.Values[ Examine ] := Row.Values[ Succ( Examine ) ];
                  Row.Values[ Succ( Examine ) ] := Temporary;
                  Done := False;
                End;
          Inc( New_Low );
        Until Done;
       {$Else}
       {$IfDef AMD64}
        Asm
          Mov RAx, Row
         { New_Low := My_Low }
          Mov ESi, My_Low
         { New_High := My_High }
          Mov EDi, My_High
          LEA RBx, [ RAx ].Row_Type.Values
         { Examine := Row.Values[ ( Low + High ) div 2 ] }
          LEA RAx, [ EDi + ESi ]
          LEA RSi, [ ESi ]
          ShR RAx, 1
          LEA RDi, [ EDi ]
          Mov EDx, [ RAx * 4 + RBx ]
         { Repeat }
          @Loop1:
         { While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do }
          Cmp [ RSi * 4 + RBx ], EDx
          JGE @Inner_While2
          Cmp ESi, My_High
          JGE @Inner_While2
         { Inc( New_Low ) }
          Inc RSi
          Jmp @Loop1
         { While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do }
          @Inner_While2:
          Cmp EDx, [ RDi * 4 + RBx ]
          JGE @Out_While2
          Test RDi, RDi
          JLE @Out_While2
         { Dec( New_High ) }
          Dec RDi
          Jmp @Inner_While2
          @Out_While2:
         { If New_Low <= New_High then }
          Cmp RSi, RDi
          JG @Over1
         { Exchange( Row.Values[ New_Low ], Row.Values[ New_High ] ) }
          Mov EAx, [ RSi * 4 + RBx ]
          XChg EAx, [ RDi * 4 + RBx ]
          Mov [ RSi * 4 + RBx ], EAx
         { Inc( New_Low ) }
          Inc RSi
         { Dec( New_High ) }
          Dec RDi
          @Over1:
         { Until New_Low > New_High }
          Cmp RSi, RDi
          JLE @Loop1
         { Adjust indexs back to start array at 1 }
          Mov New_Low, ESi
          Mov New_High, EDi
        End [ 'RAx', 'RBx', 'RDx', 'RSi', 'RDi' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Row
         { New_Low := My_Low }
          Mov ESi, My_Low
         { New_High := My_High }
          Mov EDi, My_High
          LEA EBx, [ EAx ].Row_Type.Values
         { Examine := Row.Values[ ( Low + High ) div 2 ] }
          LEA EAx, [ EDi + ESi ]
          ShR EAx, 1
          Mov EDx, [ EAx * 4 + EBx ]
         { Repeat }
          !Loop1:
         { While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do }
          Cmp [ ESi * 4 + EBx ], EDx
          JGE !Inner_While2
          Cmp ESi, My_High
          JGE !Inner_While2
         { Inc( New_Low ) }
          Inc ESi
          Jmp !Loop1
         { While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do }
          !Inner_While2:
          Cmp EDx, [ EDi * 4 + EBx ]
          JGE !Out_While2
          Cmp EDi, 0
          JLE !Out_While2
         { Dec( New_High ) }
          Dec EDi
          Jmp !Inner_While2
          !Out_While2:
         { If New_Low <= New_High then }
          Cmp ESi, EDi
          JG !Over1
         { Exchange( Row.Values[ New_Low ], Row.Values[ New_High ] ) }
          Mov EAx, [ ESi * 4 + EBx ]
          XChg EAx, [ EDi * 4 + EBx ]
          Mov [ ESi * 4 + EBx ], EAx
         { Inc( New_Low ) }
          Inc ESi
         { Dec( New_High ) }
          Dec EDi
          !Over1:
         { Until New_Low > New_High }
          Cmp ESi, EDi
          JLE !Loop1
          Mov New_Low, ESi
          Mov New_High, EDi
        End;
       {$Else}
        Asm
          PushAD
          Mov EAx, Row
         { New_Low := My_Low }
          Mov ESi, My_Low
         { New_High := My_High }
          Mov EDi, My_High
          LEA EBx, [ EAx ].Row_Type.Values
         { Examine := Row.Values[ ( Low + High ) div 2 ] }
          LEA EAx, [ EDi + ESi ]
          ShR EAx, 1
          Mov EDx, [ EAx * 4 + EBx ]
         { Repeat }
          @Loop1:
         { While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do }
          Cmp [ ESi * 4 + EBx ], EDx
          JGE @Inner_While2
          Cmp ESi, My_High
          JGE @Inner_While2
         { Inc( New_Low ) }
          Inc ESi
          Jmp @Loop1
         { While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do }
          @Inner_While2:
          Cmp EDx, [ EDi * 4 + EBx ]
          JGE @Out_While2
          Test EDi, EDi
          JLE @Out_While2
         { Dec( New_High ) }
          Dec EDi
          Jmp @Inner_While2
          @Out_While2:
         { If New_Low <= New_High then }
          Cmp ESi, EDi
          JG @Over1
         { Exchange( Row.Values[ New_Low ], Row.Values[ New_High ] ) }
          Mov EAx, [ ESi * 4 + EBx ]
          XChg EAx, [ EDi * 4 + EBx ]
          Mov [ ESi * 4 + EBx ], EAx
         { Inc( New_Low ) }
          Inc ESi
         { Dec( New_High ) }
          Dec EDi
          @Over1:
         { Until New_Low > New_High }
          Cmp ESi, EDi
          JLE @Loop1
         { Adjust indexs back to start array at 1 }
          Mov New_Low, ESi
          Mov New_High, EDi
          PopAD
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Arm32}
        Array_Pointer := @Row.Values;
{Untested code}
Write( 'WrkCore-a ' );
        Asm
         (* New_Low := My_Low *)
          LdR R0, My_Low
         (* New_High := My_High *)
          LdR R1, My_High
          Mov R6, R1
         (* Examine := Row.Values[ ( Low + High ) div 2 ] *)
          Add R2, R0, R1
          LdR R3, Array_Pointer
          ASR R2, R2, #1
          LdR R2, [ R3, R2, LSL #2 ]
         (* Repeat *)
          .LRepeat:
         (* While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do *)
          LdR R4, [ R3, R0, LSL #2 ]
          Cmp R0, R6
          BGE .LOut1
          Cmp R4, R2
          BGE .LOut1
         (* Inc( New_Low ) *)
          Add R0, R0, #1
          B .LRepeat
          .LOut1:
         (* While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do *)
          LdR R5, [ R3, R1, LSL #2 ]
          Cmp R1, #0
          BLE .LOut2
          Cmp R2, R5
          BGE .LOut2
         (* Dec( New_High ) *)
          Sub R1, R1, #1
          B .LOut1
          .LOut2:
         (* If New_Low <= New_High then *)
          Cmp R0, R1
          BGt .LOver1
         (* Exchange( Row.Values[ New_Low ], Row.Values[ New_High ] ) *)
          StR R5, [ R3, R0, LSL #2 ]
          StR R4, [ R3, R1, LSL #2 ]
         (* Inc( New_Low ) *)
          Add R0, R0, #1
         (* Dec( New_High ) *)
          Sub R1, R1, #1
          .LOver1:
         (* Until New_Low > New_High *)
          Cmp R0, R1
          BLE .LRepeat
          StR R0, New_Low
          StR R1, New_High
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
       {$Else}
       {$IfDef Arm64}
        Array_Pointer := @Row.Values;
        Asm
         (* New_High := My_High *)
          LdR W1, My_High
         (* New_Low := My_Low *)
          LdR W0, My_Low
          Mov W6, W1
         (* Examine := Row.Values[ ( Low + High ) div 2 ] *)
          Add W2, W0, W1
          LdR X3, Array_Pointer
          ASR W2, W2, #1
          LdR W2, [ X3, X2, LSL #2 ]
         (* Repeat *)
          .LRepeat:
         (* While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do *)
          LdR W4, [ X3, X0, LSL #2 ]
          Cmp W0, W6
          B.GE .LOut1
          Cmp W4, W2
          B.GE .LOut1
         (* Inc( New_Low ) *)
          Add X0, X0, #1
          B .LRepeat
          .LOut1:
         (* While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do *)
          LdR W5, [ X3, X1, LSL #2 ]
          Cmp W1, WZR
          B.LE .LOut2
          Cmp W2, W5
          B.GE .LOut2
         (* Dec( New_High ) *)
          Sub W1, W1, #1
          B .LOut1
          .LOut2:
         (* If New_Low <= New_High then *)
          Cmp W0, W1
          B.Gt .LOver1
         (* Exchange( Row.Values[ New_Low ], Row.Values[ New_High ] ) *)
          StR W5, [ X3, X0, LSL #2 ]
          StR W4, [ X3, X1, LSL #2 ]
         (* Inc( New_Low ) *)
          Add W0, W0, #1
         (* Dec( New_High ) *)
          Sub W1, W1, #1
          .LOver1:
         (* Until New_Low > New_High *)
          Cmp W0, W1
          B.LE .LRepeat
          StR W0, New_Low
          StR W1, New_High
        End [ 'X0', 'X1', 'X2', 'X3', 'W4', 'W5', 'W6' ];
       {$Else}
        New_Low := My_Low;
        New_High := My_High;
        Examine := Row.Values[ ( My_Low + My_High ) div 2 ];
        Repeat
          While ( Row.Values[ New_Low ] < Examine ) and ( New_Low < My_High ) do
            Inc( New_Low );
          While ( Examine < Row.Values[ New_High ] ) and ( New_High > 0 ) do
            Dec( New_High );
          If New_Low <= New_High
            then
              Begin
                Temporary := Row.Values[ New_Low ];
                Row.Values[ New_Low ] := Row.Values[ New_High ];
                Row.Values[ New_High ] := Temporary;
                Inc( New_Low );
                Dec( New_High );
              End;
        Until New_Low > New_High;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$EndIf} {Optimize}
        If My_Low < New_High
          then
            QSort( Row, My_Low, New_High );
        If New_Low < My_High
          then
            QSort( Row, New_Low, My_High );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'QSort finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove extra.

    This sub-procedure removes an extra
    value from the list.

***************************************)

    Procedure Remove_Extra( Var Row: Row_Type; Where: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Remove_Extra';
     {$IfNDef Faster}
      Var
        Indexer: Word_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Faster}
        For Indexer := Where to Pred( Row.Amount ) do
          Row.Values[ Indexer ] := Row.Values[ Succ( Indexer ) ];
       {$Else}
        If Where < Row.Amount
          then
            Move( Row.Values[ Succ( Where ) ], Row.Values[ Where ], ( Row.Amount - Where ) * SizeOf( Row.Values[ 1 ] ) );
       {$EndIf} {Faster}
        Row.Values[ Row.Amount ] := -1;
        Dec( Row.Amount );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Sort and eliminate extras.

    As previously defined.

***************************************)

    Procedure Sort_And_Eliminate_Extras( Var Row: Row_Type );
      Const
        Title = 'Sort_And_Eliminate_Extras';
      Var
       {$IfDef StupidCompiler}
        Hold: Integer_Type;
       {$EndIf}
        Look_Low,
        Look_High: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the points list }
        QSort( Row, 1, Row.Amount );
       { The last odd point never gets printed }
        If Odd( Row.Amount )
          then
            Dec( Row.Amount );
       { Combine two or more points together. }
        If Row.Amount > 2
          then
            Begin
              Look_Low := 2;
              Look_High := 3;
              While Look_High <= Row.Amount do
                Begin
                 {$IfNDef StupidCompiler}
                  If ( Row.Values[ Look_Low ] = Row.Values[ Look_High ] ) or
                     ( Row.Values[ Look_Low ] = Pred( Row.Values[ Look_High ] ) )
                    then
                      Begin
                        Remove_Extra( Row, Look_High );
                        Remove_Extra( Row, Look_Low );
                      End
                    else
                      Begin
                        Inc( Look_Low, 2 );
                        Inc( Look_High, 2 );
                      End;
                 {$Else}
                  Hold := Row.Values[ Look_Low ];
                  If ( Hold = Row.Values[ Look_High ] ) or ( Hold = Pred( Row.Values[ Look_High ] ) )
                    then
                      Begin
                        Remove_Extra( Row, Look_High );
                        Remove_Extra( Row, Look_Low );
                      End
                    else
                      Begin
                        Inc( Look_Low, 2 );
                        Inc( Look_High, 2 );
                      End;
                 {$EndIf}
                End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Constructor:  Work core type - Create.

    This method sets up the object for use.

***********************************************************)

    Constructor Work_Core_Type.Create( Var My_Result: Integer_Type );
      Const
        Title = 'Work_Core_Type.Create';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Tree_Type.Create( SizeOf( List_Record ), 0, 4, My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Destructor:  Work core type - Destroy.

    This method returns the structure's memory and returns
    resources to the operating system.

***********************************************************)

    Destructor Work_Core_Type.Destroy;
      Const
        Title = 'Work_Core_Type.Destroy';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef FreePascal}
        Tree_Type.Destroy;
       {$Else}
        Tree_Type.Destroy( My_Result );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Work core type - Equal.

    This method returns true if the two element's keys are
    equal, otherwise false.

***********************************************************)

    Function Work_Core_Type.Equal( Var DataA, DataB ): Boolean;
      Const
        Title = 'Work_Core_Type.Equal';
      Var
        Data1: List_Record absolute DataA;
        Data2: List_Record absolute DataB;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Equal := Data1.Y_ = Data2.Y_;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Work core type - Less than.

    This method returns true if the first element's keys are
    less than the second, otherwise false.

***********************************************************)

    Function Work_Core_Type.Less_Than( Var DataA, DataB ): Boolean;
      Const
        Title = 'Work_Core_Type.Less_Than';
      Var
        Data1: List_Record absolute DataA;
        Data2: List_Record absolute DataB;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Less_Than := ( Data1.Y_ < Data2.Y_ ) or
                     ( ( Data1.Y_ = Data2.Y_ ) and ( Data1.Start < Data2.Start ) ) or
                     ( ( Data1.Y_ = Data2.Y_ ) and ( Data1.Start = Data2.Start ) and ( Data1.Finish < Data2.Finish ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Work core type - Clear y coordinate list.

    This procedure clears the y coordinate list for use.

***********************************************************)

    Procedure Work_Core_Type.Clear_Y_Coordinate_List;
      Const
        Title = 'Work_Core_Type.Clear_Y_Coordinate_List';
      Var
        My_Result: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WrkCoreC.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       If Y_Limit > Maximum_Height
         then
           List_Maximum := Maximum_Height
         else
           List_Maximum := Y_Limit;
       { Clear the list }
        With Work_Area do
          Begin
           {$IfDef Faster}
            Filling_List[ 0 ] := -1;
            Fast_Duplicate( Filling_List[ 0 ], Filling_List[ 1 ], Pred( List_Maximum ) * SizeOf( Filling_List[ 0 ] ) );
           {$Else}
            For Indexer := 0 to List_Maximum do
              Filling_List[ Indexer ] := -1;
           {$EndIf}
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
              Error_Dialog( 'WrkCoreC.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work core type - Clear.

    This procedure clears the work
    structure for drawing a new image.

***************************************)

    Procedure Work_Core_Type.Clear;
      Const
        Title = 'Work_Core_Type.Clear';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Clear_Y_Coordinate_List;
       { Clear the list }
        My_Result := Prune_Tree;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work core type - Pixel.

    This procedure puts a single pixel
    in the filling list.

***************************************)

    Procedure Work_Core_Type.Pixel( X, Y: LongInt );
      Const
        Title = 'Work_Core_Type.Pixel';
      Var
        New_Data: List_Record;
        My_Result: Integer_Type;
        Add: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Add := False;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'WrkCoreC.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Put the pixel }
        If X < 0
          then
            X := 0;
        With Work_Area do
          If ( 0 <= Y ) and ( Y <= Y_Limit )
            then
              If Filling_List[ Y ] = -1
                then
                  Filling_List[ Y ] := X
                else
                  Begin
                    New_Data.Y_ := Y;
                    New_Data.Start := Filling_List[ Y ];
                    New_Data.Finish := X;
                    Add := True;
                    Filling_List[ Y ] := -1;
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
              Error_Dialog( 'WrkCoreC.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
        If Add
          then
            Begin
             { Add the element to the tree }
              My_Result := Insert_In_Tree( New_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ': Insert_In_Tree error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'WrkCoreC.' + Title + ': Insert_In_Tree error', My_Result );
                   {$EndIf}
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Procedure:  Work core type - Add row.

    This procedure adds the two given
    values to the row structure.

***************************************)

    Function Work_Core_Type.Add_Row( Num1, Num2: Integer_Type ): Boolean;
      Const
        Title = 'Work_Core_Type.Add_Row';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Work_Area.Row.Amount < Pred( Maximum_Row )
          then
            With Work_Area.Row do
              Begin
                Inc( Amount );
                Values[ Amount ] := Num1;
                Inc( Amount );
                Values[ Amount ] := Num2;
                Add_Row := True;
              End
          else
            Add_Row := False;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'WrkCoreC.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'WrkCoreC initialized' );
   {$EndIf}
  End.


