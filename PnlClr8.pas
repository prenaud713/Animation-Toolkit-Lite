(******************************************************************************

  Panel Color 8
    Unit version 1.50

  This unit holds special routines designed to rapidly colored 3-d panels on
    Z_buffered image planes.

  Purpose:
    3-D graphics require very fast rendering routines to quickly produce images.
    This unit attempts to render the given 3-d panels as quickly as possible
    while still maintaining accuracy and versitility.

  How it works:
    This unit draws panels on the given image plane by rendering them from top
    to bottom.  The panels are produced as quickly as possible to avoid any
    unnecessary delay caused by having to re-draw points already rendered.
    To increase speed, the routines are as completely self contained as
    possible.

  Features:
    As normal, image locking and unlocking is supported for multi-threading.
    Uses preinitialized variables to increase speed.
    Makes use of floating point variables and fixed point variables for the
      best compromise of speed and accuracy.
    Depth shading and light-source shading supported.

  Versions:
    1.00 - original version derived from Panels8
    1.10 - Updated code to support Free Pascal compiler.
    1.20 - Updated code to correct Z-Depth rendering errors.
           Now the code must reject panels with Z-depths less or equal to zero.
    1.21 - Updated code to use Trace unit and new Semaphore routines.
    1.30 - Updated code for Delphi and Windows64.
    1.31 - Modified code for compiling with Free Pascal versions 3+
    1.32 - Updated code for Linux 64.
    1.40 - Rewrote/simplified assembler code to fix problems.
    1.41 - Updated code for tracing.
    1.42 - Code changed for improved performance.
    1.43 - Various alterations for faster performance.
    1.44 - Fixed minor bug in 16-bit code.
    1.45 - Added Arm 32-bit assembler code and various fixes.
    1.46 - Minor tweaks to AMD 64 bit code.
    1.47 - Added Arm 64-bit assembler code.
    1.48 - Optimized Arm 64-bit assembler code.
    1.49 - Minor optimizations for AMD-64 bit assembler code.
    1.50 - More optimizations

  Authors:
    Paul Renaud - 2015-2025, 1999-2003.

  Dedication:
    To St. Vincent.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64-untested), Intel(32/64)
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

******************************************************************************)

Unit PnlClr8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef MSDOS}
    {$O+,F+,N+}  { Set up unit for overlays & Numeric co-processor }
    {$R-,S-}     { Turn off range checking & stack checking }
   {$EndIf}

    Uses
      ImgBase8,
      ImgCore8,
      PnlSort;

    Type
     { This defines the color panel object type }
      Color_Panel_Type = Object( Image_Type )
                           Procedure Internal_Draw_Color_OutLine( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                  Points: Word; Color: LongInt );
                           Procedure Internal_Draw_Color_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                Points: Word; Color: LongInt );
                           Procedure Internal_Draw_Color_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                      Points: Word; Color: LongInt );
                           Procedure Internal_Draw_Gouraud_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                  Var S_Array: Pass_Byte_Type; Points: Word; Color: LongInt );
                           Procedure Internal_Draw_Gouraud_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                        Var S_Array: Pass_Byte_Type;
                                                                        Points: Word; Color: LongInt );
                           Procedure Internal_Draw_Gouraud_Color_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                        Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                        Points: Word );
                           Procedure Internal_Draw_Gouraud_Color_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                              Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                              Points: Word );
                         End;

{----------------------------------------------------------------------------}

  Implementation

    { This switch generates alternative assembler code }
     {$UnDef Optimize}
     {$Define Optimize}

    { This switch generates additional code for speedier processing }
     {$UnDef Faster}
     {$Define Faster}

    { This switch generates alternative faster code for 64bit processor }
     {$UnDef Vector}
     {$Define Vector }

    { This switch adds code for tracing }
     {$UnDef Trace}
     {$Define noTrace}

    { This switch generates additional code for debugging }
     {$UnDef Debug}
     {$Define noDebug}

   { This switch generates additional prefetching code for 64 bit assembler }
    {$Define PreFetch}

    { This switch generates additional debugging code }
     {$Define ErrorDialog}

   { Bug in verions 3+ of free Pascal will not compile AMD64 assembler properly }
    {$UnDef ErrorOverride}
    {$IfDef FreePascal}
     {$IfDef AMD64}
      {$IfDef Ver3}
       {$Define ErrorOverride}
      {$EndIf}
     {$EndIf} {AMD64}
    {$EndIf} {FP}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Images8,
      ImgSprt8,
      MiscBase,
      PnlCore,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      Shades8;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Don't change any of these values without re-writing the 16 bit assembler code }
      Shift_Control: LongInt = $10000;
      Shift_Value = 16;
      My_Max_Intensity: LongInt = Max_Intensity;
      My_Change: LongInt = 256;
      Shade_Level_Size = SizeOf( Shade_Level_Type );

     { Used for checking values }
      Million = 1000000;

    Type
     { This defines a word array used in various methods - DO NOT CHANGE! }
      Word_Array = packed Array[ 1 .. Max_Points ] of Word;

   {$IfDef Trace}
    Var
     { Holds the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Color panel type - Internal draw color outline.

    This procedure draws a panel outline on the image
    surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Color_Outline( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                            Points: Word; Color: LongInt );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Color_Outline';
      Var
        Start_Pointer,
        Finish_Pointer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Start_Pointer := Pred( Points );
          For Finish_Pointer := 0 to Pred( Points ) do
            Begin
              Internal_Draw_3D_Line( X_Array[ Start_Pointer ], Y_Array[ Start_Pointer ],
                                     Z_Array[ Start_Pointer ], X_Array[ Finish_Pointer ],
                                     Y_Array[ Finish_Pointer ], Z_Array[ Finish_Pointer ], Color );
              Start_Pointer := Finish_Pointer;
            End;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
        End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal draw color panel.

    This procedure draws a perspective corrected color panel
    on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Color_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                          Points: Word; Color: LongInt );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Color_Panel';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
       {$IfDef AMD64}
        Hold1,
       {$EndIf}
       {$IfDef Arm}
        Hold1,
       {$EndIf}
        Where_V,
        Delta_V,
        My_V_Left,
        My_V_Right,
        TemporaryD,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        MOffset,
        Amount,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Y_Left,
        My_X_Left,
        TemporaryL,
        My_Y_Right,
        My_X_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Left_Points,
        Right_Points: Word_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_Right := Top_Left;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        Where_V := My_V_Left;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Area_Pointer^[ MOffset ] := Color;
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        Where_V := My_V_Left;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          MovSXD RDi, MOffset
                          Mov ECx, Where_X
                          Dec RDi
                          MovSD Xmm7, Where_V
                          MovSXD R8, Amount
                          MovSD Xmm6, Hold1
                          Mov R9, Area_Pointer
                          MovSD Xmm8, Delta_V
                          Mov RBx, ZBuffer_Pointer
                          Mov R10d, Color
                          Mov R11d, Image_Width
                         {$IfDef Prefetch}
                          Prefetch [ RDi * 2 + RBx ]
                          PrefetchW [ RDi + R9 ]
                         {$EndIf}
                          @Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width) then }
                          Test ECx, ECx
                          JLE @Skip1
                          Cmp ECx, R11d
                          JG @Skip1
                         { Check_Z := Trunc( Hold1 / Where_V ) }
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          VDivSD Xmm0, Xmm6, Xmm7
                          MovSX RAx, word ptr [ RDi * 2 + RBx ]
                         {$IfDef Prefetch}
                          PrefetchW [ RDi + R9 ]
                         {$EndIf}
                          CvtSD2SI RDx, Xmm0
                          Cmp RAx, RDx
                         { JBE @Skip1 }
                          JBE @Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RDi * 2 + RBx ], Dx
                         { Area_Pointer^[ MOffset ] := Color }
                          Mov [ RDi + R9 ], R10b
                          @Skip1:
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm8
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc RDi
                         { Dec( Amount ) }
                          Dec R8d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Skip2
                          Cmp ECx, R11d
                          JLE @Inner_Loop
                          @Skip2:
                        End [ 'RAx', 'RBx', 'ECx', 'RDx', 'RSi', 'RDi', 'R8',
                              'R9', 'R10', 'R11', 'Xmm0', 'Xmm6', 'Xmm7', 'Xmm8' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Asm
                          FInit
                         { Repeat }
                          Mov EDi, MOffset
                          Mov ECx, Where_X
                          Dec EDi
                          FLd Where_V
                          !Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then }
                          Cmp ECx, 0
                          JLE !Skip1
                          Cmp ECx, Image_Width
                          JG !Skip1
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          Mov EBx, ZBuffer_Pointer
                          MovSX EAx, word ptr [ EDi * 2 + EBx ]
                          FIStP Check_Z
                          FWait
                          Mov EDx, Check_Z
                          Cmp EAx, EDx
                          JBE !Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ EDi * 2 + EBx ], Dx
                         { Area_Pointer^[ MOffset ] := Color }
                          Mov EBx, Area_Pointer
                          Mov EAx, Color
                          Mov [ EDi + EBx ], Al
                          !Skip1:
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc EDi
                         { Dec( Amount ) }
                          Dec dword ptr Amount
                         { Where_V := Where_V + Delta_V }
                          FLd Delta_V
                          FAdd
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE !Skip2
                          Cmp ECx, Image_Width
                          JLE !Inner_Loop
                          !Skip2:
                          FStP Where_V
                        End;
                       {$Else}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EDi, MOffset
                          Mov ECx, Where_X
                          Dec EDi
                          FLd Where_V
                          @Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then }
                          Test ECx, ECx
                          JLE @Skip1
                          Cmp ECx, Image_Width
                          JG @Skip1
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          Mov EBx, ZBuffer_Pointer
                          MovSX EAx, word ptr [ EDi * 2 + EBx ]
                          FIStP Check_Z
                          FWait
                          Mov EDx, Check_Z
                          Cmp EAx, EDx
                          JBE @Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ EDi * 2 + EBx ], Dx
                         { Area_Pointer^[ MOffset ] := Color }
                          Mov EBx, Area_Pointer
                          Mov EAx, Color
                          Mov [ EDi + EBx ], Al
                          @Skip1:
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc EDi
                         { Dec( Amount ) }
                          Dec dword ptr Amount
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Skip2
                          Cmp ECx, Image_Width
                          JLE @Inner_Loop
                          @Skip2:
                          FStP Where_V
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          FInit
                          Push Ds
                          Mov Bx, word ptr MOffset
                          LEs Di, Area_Pointer
                          Dec Bx
                          LDs Si, Zbuffer_Pointer
                          Add Di, Bx
                          Mov Ax, word ptr Color
                          ShL Bx, 1
                          FLd Where_V
                          Add Si, Bx
                         { Repeat }
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp word ptr Where_X + 2, 0
                          JL @Over
                          JG @Over2
                          Cmp word ptr Where_X, 0
                          JBE @Over
                          @Over2:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over
                          Mov Bx, word ptr Check_Z
                          Cmp [ Ds:Si ], Bx
                          JBE @Over
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Ds:Si ], Bx
                         { Area_Pointer^[ MOffset ] := Color }
                          Mov [ Es:Di ], Al
                          @Over:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          AdC word ptr Where_X + 2, 0
                         { Inc( MOffset ) }
                          Inc Di
                          Add Si, 2
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Mov Dx, word ptr Where_X
                          Cmp Dx, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                          FStP Where_V
                          Pop Ds
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, Color
                          LdR R5, Amount
                          LdR R6, MOffset
                          LdR R3, Where_X
                          LdR R7, Image_Width
                          LdR R8, Area_Pointer
                          LdR R9, ZBuffer_Pointer
                          Sub R6, R6, #1
                          FLdD D1, Hold1
                          FLdD D2, Where_V
                          FLdD D3, Delta_V
                          .LInnerLoop:
                         (* If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then *)
                          Cmp R3, #0
                          BLE .LSkip1
                          Cmp R3, R7
                          BGt .LSkip1
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDivD D0, D1, D2
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LSL R0, R6, #1
                          FToSID S0, D0
                          LdRSH R1, [ R9, R0 ]
                          FMRS R4, S0
                          Cmp R1, R4
                          BLE .LSkip1
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R4, [ R9, R0 ]
                         (* Area_Pointer^[ MOffset ] := Color *)
                          StRB R2, [ R8, R6 ]
                          .LSkip1:
                         (* Inc( Where_X ) *)
                          Add R3, R3, #1
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D3
                         (* Dec( Amount ) *)
                          SubS R5, R5, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LOut
                          Cmp R3, R7
                          BLE .LInnerLoop
                          .LOut:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6',
                              'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( Where_X <= Image_Width )
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Area_Pointer^[ MOffset ] := Color;
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                         (* Repeat *)
                          LdR W2, Color
                          LdR W5, Amount
                          LdRSW X6, MOffset
                          LdR W3, Where_X
                          LdR W7, Image_Width
                          LdR X8, Area_Pointer
                          LdR X9, ZBuffer_Pointer
                          Sub X6, X6, #1
                          LdR D1, Hold1
                          LdR D2, Where_V
                          LdR D3, Delta_V
                          .LInnerLoop:
                         (* If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then *)
                          Cmp W3, WZR
                          B.LE .LSkip1
                          Cmp W3, W7
                          B.Gt .LSkip1
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDiv D0, D1, D2
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LSL X0, X6, #1
                          FCvTZS W4, D0
                          LdRSH W1, [ X9, X0 ]
                          Cmp W1, W4
                          B.LE .LSkip1
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W4, [ X9, X0 ]
                         (* Area_Pointer^[ MOffset ] := Color *)
                          StRB W2, [ X8, X6 ]
                          .LSkip1:
                         (* Inc( Where_X ) *)
                          Add W3, W3, #1
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D3
                         (* Dec( Amount ) *)
                          SubS W5, W5, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LOut
                          Cmp W3, W7
                          B.LE .LInnerLoop
                          .LOut:
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6',
                              'X7', 'X8', 'X9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( Where_X <= Image_Width )
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Area_Pointer^[ MOffset ] := Color;
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
             {$EndIf} (*neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
            End [ 'Q0', 'Q1', 'Q2', 'Q3' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal draw color panel depth.

    This procedure draws a perspective corrected  color
    panel with depth on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Color_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                Points: Word; Color: LongInt );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Color_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
        Where_V,
        Delta_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Bottom_Left_V,
        Bottom_Right_V: Double;
       {$IfDef Optimize}
       {$IfDef AMD64}
        Hold1: Double;
       {$EndIf}
       {$IfDef Arm}
        Hold1: Double;
       {$EndIf}
        Color_Level_Pointer: Pointer;
       {$EndIf} {Optimize}
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_X_Left,
        My_Y_Left,
        My_X_Right,
        My_Y_Right,
        TemporaryL,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        My_Result: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Shade: Word;
        Left_Points,
        Right_Points: Word_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_Right := Top_Left;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IFDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
          Color_Level := Color_Table[ Color ];
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        Where_V := My_V_Left;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                        Repeat
                          If ( Where_X > 0 ) and ( Where_X <= Image_Width )
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Level[ Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
         {$EndIf}
          Color_Level_Pointer := @Color_Level;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                      End;
                  Where_X := My_X_Left;
                  If ( Where_X <= Image_Width ) and ( My_X_Right >= 0 ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Amount := Succ( My_X_Right - My_X_Left );
                        MOffset := My_Index + My_X_Left;
                        Where_V := My_V_Left;
                        Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                       {$IfDef Faster}
                        If Where_X < 0
                          then
                            Begin
                              Dec( MOffset, Where_X );
                              Inc( Amount, Where_X );
                              Where_V := Where_V - ( Delta_V * Where_X );
                              Where_X := 0;
                            End;
                       {$EndIf} {Faster}
                       {$IfDef AMD64}
                        Asm
                         { Repeat }
                          MovSD Xmm7, Where_V
                          MovSXD RDi, MOffset
                          Mov ECx, Where_X
                          Mov R8d, Image_Width
                          Mov R9d, Amount
                          Mov R10, ZBuffer_Pointer
                          Mov RBx, Area_Pointer
                          Mov RSi, Color_Level_Pointer
                          Dec RDi
                          MovSD Xmm8, Delta_V
                          MovSD Xmm10, Hold1
                          Mov R11, Max_Depth
                         {$IfDef Prefetch}
                          Prefetch [ RDi * 2 + R10 ]
                          PrefetchW [ RDi + RBx ]
                         {$EndIf}
                          @Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width) then }
                          Test ECx, ECx
                          JLE @Skip1
                          Cmp ECx, R8d
                          JG @Skip1
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          VDivSD Xmm0, Xmm10, Xmm7
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX RAx, word ptr [ RDi * 2 + R10 ]
                         {$IfDef Prefetch}
                          PrefetchW [ RDi + RBx ]
                         {$EndIf}
                          CvtSD2SI RDx, Xmm0
                          Cmp RAx, RDx
                          JBE @Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RDi * 2 + R10 ], Dx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR RDx, Shift_Amount
                          And RDx, R11
                         { Area_Pointer^[ MOffset ] := Color_Level[ Shade ] }
                          Mov Al, [ RSi + RDx ]
                          Mov [ RDi + RBx ], Al
                          @Skip1:
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm7, Xmm8
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc RDi
                         { Dec( Amount ) }
                          Dec R9d
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Skip2
                          Cmp ECx, R8d
                          JLE @Inner_Loop
                          @Skip2:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9',
                              'R10', 'R11', 'Xmm0', 'Xmm7', 'Xmm8', 'Xmm10' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EDi, MOffset
                          Mov ECx, Where_X
                          Dec EDi
                          FLd Where_V
                          !Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then }
                          Cmp ECx, 0
                          JLE !Skip1
                          Cmp ECx, Image_Width
                          JG !Skip1
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          Mov EBx, ZBuffer_Pointer
                          MovSx EAx, word ptr [ EDi * 2 + EBx ]
                          FIStP Check_Z
                          FWait
                          Mov EDx, Check_Z
                          Cmp EAx, EDx
                          JBE !Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ EDi * 2 + EBx ], Dx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR EDx, Shift_Amount
                          And EDx, Max_Depth
                         { Area_Pointer^[ MOffset ] := Color_Level[ Shade ] }
                          Mov Al, Color_Level[ EDx ]
                          Mov EBx, Area_Pointer
                          Mov [ EDi + EBx ], Al
                          !Skip1:
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc EDi
                         { Dec( Amount ) }
                          Dec dword ptr Amount
                         { Where_V := Where_V + Delta_V }
                          FLd Delta_V
                          FAdd
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE !Skip2
                          Cmp ECx, Image_Width
                          JLE !Inner_Loop
                          !Skip2:
                          FStP Where_V
                          PopAD
                        End;
                       {$Else}
                        Asm
                          PushAD
                          FInit
                         { Repeat }
                          Mov EDi, MOffset
                          Mov ECx, Where_X
                          Dec EDi
                          FLd Where_V
                          @Inner_Loop:
                         { If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then }
                          Test ECx, ECx
                          JLE @Skip1
                          Cmp ECx, Image_Width
                          JG @Skip1
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          Mov EBx, ZBuffer_Pointer
                          MovSx EAx, word ptr [ EDi * 2 + EBx ]
                          FIStP Check_Z
                          FWait
                          Mov EDx, Check_Z
                          Cmp EAx, EDx
                          JBE @Skip1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ EDi * 2 + EBx ], Dx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          ShR EDx, Shift_Amount
                          And EDx, Max_Depth
                         { Area_Pointer^[ MOffset ] := Color_Level[ Shade ] }
                          Mov Al, byte ptr Color_Level[ EDx ]
                          Mov EBx, Area_Pointer
                          Mov [ EDi + EBx ], Al
                          @Skip1:
                         { Inc( Where_X ) }
                          Inc ECx
                         { Inc( MOffset ) }
                          Inc EDi
                         { Dec( Amount ) }
                          Dec dword ptr Amount
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Skip2
                          Cmp ECx, Image_Width
                          JLE @Inner_Loop
                          @Skip2:
                          FStP Where_V
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          Push Ds
                          FInit
                          Mov Bx, word ptr MOffset
                          LEs Di, Area_Pointer
                          Dec Bx
                          LDs Si, Zbuffer_Pointer
                          Add Di, Bx
                          ShL Bx, 1
                          FLd Where_V
                          Add Si, Bx
                         { Repeat }
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp word ptr Where_X + 2, 0
                          JL @Over
                          JG @Over2
                          Cmp word ptr Where_X, 0
                          JBE @Over
                          @Over2:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          JNE @Over
                          Mov Dx, word ptr Check_Z
                          Cmp [ Ds: Si ], Dx
                          JBE @Over
                         { Begin }
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Ds:Si ], Dx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                         {$IfOpt G+}
                          ShR Dx, Shift_Amount
                         {$Else}
                          Mov Cl, Shift_Amount
                          ShR Dx, Cl
                         {$EndIf} {G+}
                         { Area_Pointer^[ MOffset ] := Color_Level[ Shade ] }
                          Push Es
                          Push Di
                          LEs Di, Color_Level_Pointer
                          And Dx, Max_Depth
                          Add Di, Dx
                          Mov Al, [ Es:Di ]
                          Pop Di
                          Pop Es
                          Mov [ Es:Di ], Al
                         { End }
                          @Over:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          AdC word ptr Where_X + 2, 0
                         { Inc( MOffset ) }
                          Add Si, 2
                          Inc Di
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Mov Dx, word ptr Where_X
                          Cmp Dx, word ptr Image_Width
                          JBE @Inner_Loop
                          @Done:
                          FStP Where_V
                          Pop Ds
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                         (* Repeat *)
                          LdR R2, ZBuffer_Pointer
                          LdR R3, Where_X
                          LdR R6, MOffset
                          LdR R7, Amount
                          LdR R8, Area_Pointer
                          LdR R9, Image_Width
                          Sub R6, R6, #1
                          LdR R5, Color_Level_Pointer
                          FLdD D1, Hold1
                          FLdD D2, Where_V
                          FLdD D3, Delta_V
                          .LInnerLoop:
                         (* If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then *)
                          Cmp R3, #0
                          BLE .LSkip1
                          Cmp R3, R9
                          BGt .LSkip1
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDivD D0, D1, D2
                          FtoSID S0, D0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LSL R0, R6, #1
                          FMRS R4, S0
                          LdRSH R1, [ R2, R0 ]
                          Cmp R1, R4
                          BLE .LSkip1
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R4, [ R2, R0 ]
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          ASR R4, R4, Shift_Amount
                          And R4, R4, Max_Depth
                         (* Area_Pointer^[ MOffset ] := Color_Level[ Shade ] *)
                          LdRB R1, [ R5, R4 ]
                          StRB R1, [ R8, R6 ]
                          .LSkip1:
                         (* Inc( Where_X ) *)
                          Add R3, R3, #1
                         (* Inc( MOffset ) *)
                          Add R6, R6, #1
                         (* Dec( Amount ) *)
                          SubS R7, R7, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D3
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LOut
                          Cmp R3, R9
                          BLE .LInnerLoop
                          .LOut:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6',
                              'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( Where_X <= Image_Width )
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Level[ Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                         (* Repeat *)
                          LdR X2, ZBuffer_Pointer
                          LdR W3, Where_X
                          LdRSW X6, MOffset
                          LdR W7, Amount
                          LdR X8, Area_Pointer
                          LdR W9, Image_Width
                          Sub X6, X6, #1
                          LdR X5, Color_Level_Pointer
                          LdR D1, Hold1
                          LdR D2, Where_V
                          LdR D3, Delta_V
                          .LInnerLoop:
                         (* If ( Where_X > 0 ) and ( Where_X <= Image_Width ) then *)
                          Cmp W3, WZR
                          B.LE .LSkip1
                          Cmp W3, W9
                          B.Gt .LSkip1
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDiv D0, D1, D2
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          LSL X0, X6, #1
                          LdRSH W1, [ X2, X0 ]
                          FCvTZS X4, D0
                          Cmp W1, W4
                          B.LE .LSkip1
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                          ASR X1, X4, Shift_Amount
                          StRH W4, [ X2, X0 ]
                          And X4, X1, Max_Depth
                         (* Area_Pointer^[ MOffset ] := Color_Level[ Shade ] *)
                          LdRB W1, [ X5, X4 ]
                          StRB W1, [ X8, X6 ]
                          .LSkip1:
                         (* Inc( Where_X ) *)
                          Add W3, W3, #1
                         (* Inc( MOffset ) *)
                          Add X6, X6, #1
                         (* Dec( Amount ) *)
                          SubS W7, W7, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D3
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LOut
                          Cmp W3, W9
                          B.LE .LInnerLoop
                          .LOut:
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6',
                              'X7', 'X8', 'X9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If ( Where_X > 0 ) and ( Where_X <= Image_Width )
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Level[ Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
            End [ 'Q0', 'Q1', 'Q2', 'Q3' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal draw gouraud panel.

    This procedure draws a perspective corrected gouraud
    color panel on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Gouraud_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                            Var S_Array: Pass_Byte_Type; Points: Word; Color: LongInt );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Gouraud_Panel';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
        Where_V,
        Delta_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Bottom_Left_V,
        Bottom_Right_V: Double;
       {$IfDef Arm}
        Hold1: Double;
        Shade_Table_Pointer: Pointer;
       {$EndIf}
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
       {$IfDef AMD64}
        Shade_Table_Pointer: Pointer;
        Hold1: Double;
        Local_Change,
        Local_Shift_Control: LongInt;
       {$EndIf}
        Ds_Left,
        Ds_Right,
        My_S_Left,
        My_S_Right,
        Top_Left_S,
        Top_Right_S: Single;
        Amount,
        Calc_S,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Where_S,
        Delta_S,
        Dy_Right,
        My_Index,
        My_Shade,
        My_X_Left,
        My_Y_Left,
        TemporaryL,
        My_X_Right,
        My_Y_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_S,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S,
        Shade_Level_Type_Size: LongInt;
        My_Result: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Left_Points,
        Right_Points: Word_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_Right := Top_Left;
          Top_Left_S := S_Array[ 0 ];
          Top_Right_S := Top_Left_S;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                    Top_Right_S := S_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                        Top_Left_S := S_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Bottom_Left_S := S_Array[ BIndex ];
          Bottom_Right_S := Bottom_Left_S;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Bottom_Left_S := S_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Bottom_Right_S := S_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Shade_Level_Type_Size := Shade_Level_Size;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / 256.0;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / 256.0;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Where_S is a fixed point value }
                  Where_S := Trunc( My_S_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Delta_S is a fixed point value }
                  Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_S := Where_S - ( Delta_S * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
          Local_Change := My_Change;
          Local_Shift_Control := Shift_Control;
          Shade_Table_Pointer := @Shade_Table;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
          Shade_Table_Pointer := @Shade_Table;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / 256.0;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / 256.0;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Where_S is a fixed point value }
                  Where_S := Trunc( My_S_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Delta_S is a fixed point value }
                  Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_S := Where_S - ( Delta_S * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef AMD64}
                        Asm
                          Mov R9d, Where_X
                          Mov R11d, Image_Width
                         { Repeat }
                          Mov R8, Shade_Table_Pointer
                          Mov RSi, ZBuffer_Pointer
                          Mov RDi, Area_Pointer
                          MovSD Xmm2, Where_V
                          Mov ECx, Amount
                          MovSXD R10, MOffset
                          MovSD Xmm1, Hold1
                          MovSD Xmm3, Delta_V
                          Dec R10
                          Mov EBx, Delta_S
                         {$IfDef Prefetch}
                          Prefetch [ RSi + R10 * 2 ]
                          PrefetchW [ RDi + R10 ]
                         {$EndIf}
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R9d, R9d
                          JLE @Over1
                         { Check_Z := Trunc( Hold1 / Where_V ) }
                          VDivSD Xmm0, Xmm1, Xmm2
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX RAx, word ptr [ RSi + R10 * 2 ]
                         {$IfDef Prefetch}
                          PrefetchW [ RDi + R10 ]
                         {$EndIf}
                          CvtSD2SI RDx, Xmm0
                          Cmp RAx, RDx
                          JBE @Over1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RSi + R10 * 2 ], Dx
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity }
                          MovZX RAx, word ptr Where_S + 2
                          And EAx, Max_Intensity
                          Mov Calc_S, EAx
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          MovSXD RDx, Color
                          Add RAx, RDx
                          Mov Al, [ R8 + RAx ]
                          Mov [ RDi + R10 ], Al
                          @Over1:
                         { Inc( Where_X ) }
                          Inc R9d
                         { Inc( Where_S, Delta_S ) }
                          Add Where_S, EBx
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm2, Xmm3
                         { Inc( MOffset ) }
                          Inc R10
                         { Dec( Amount ) }
                          Dec ECx
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Done
                          Cmp R9d, R11d
                          JLE @Inner_Loop
                          @Done:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9',
                              'R10', 'R11', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3'  ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Asm
                          PushAD
                          FInit
                          Mov EDx, Where_X
                          Mov EDi, Area_Pointer
                          Mov EAx, MOffset
                          FLd Where_V
                          Dec EAx
                          Mov ESi, ZBuffer_Pointer
                          Add EDi, EAx
                          ShL EAx, 1
                          Mov ECx, Amount
                          Add ESi, EAx
                         { Repeat }
                          !Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp EDx, 0
                          JLE !Over9
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          MovZX EBx, word ptr [ ESi ]
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Mov EDx, Check_Z
                          Cmp EBx, EDx
                          JBE !Over9
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity }  {16}
                          Mov EAx, Where_S
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Dx
                          SAR EAx, Shift_Value
                          And EAx, Max_Intensity
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          Add EAx, Color
                          Mov Al, Shade_Table[ EAx ]
                          Mov [ EDi ], Al
                         { End}
                          !Over9:
                         { Inc( Where_S, Delta_S ) }
                          Mov EBx, Delta_S
                         { Inc( MOffset ) }
                          Add ESi, 2
                         { Inc( Where_X ) }
                          Inc dword ptr Where_X
                          Inc EDi
                          Add Where_S, EBx
                         { Dec( Amount ) }
                          Dec ECx
                         { Where_V := Where_V + Delta_V }
                          FLd Delta_V
                          FAdd
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE !Done
                          Mov EDx, Where_X
                          Cmp EDx, Image_Width
                          JLE !Inner_Loop
                          !Done:
                          FStP Where_V
                          PopAD
                        End;
                       {$Else}
                        Asm
                          PushAD
                          FInit
                          Mov EDx, Where_X
                          FLd Where_V
                          Mov EAx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EAx - 1 ]
                          Mov ECx, Amount
                          LEA ESi, [ ESi + EAx * 2 - 2 ]
                         { Repeat }
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test EDx, EDx
                          JLE @Over9
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          MovZX EBx, word ptr [ ESi ]
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Mov EDx, Check_Z
                          Cmp EBx, EDx
                          JBE @Over9
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity }  {16}
                          MovZX EAx, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Dx
                          And EAx, Max_Intensity
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          Add EAx, Color
                          Mov Al, byte ptr Shade_Table[ EAx ]
                          Mov [ EDi ], Al
                         { End}
                          @Over9:
                         { Inc( Where_S, Delta_S ) }
                          Mov EBx, Delta_S
                         { Inc( MOffset ) }
                          Add ESi, 2
                         { Inc( Where_X ) }
                          Inc dword ptr Where_X
                          Inc EDi
                          Add Where_S, EBx
                         { Dec( Amount ) }
                          Dec ECx
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Done
                          Mov EDx, Where_X
                          Cmp EDx, Image_Width
                          JLE @Inner_Loop
                          @Done:
                          FStP Where_V
                          PopAD
                        End;
                       {$EndIf} {SP}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          Push Ds
                          FInit
                          Cld
                         { Repeat }
                          Mov Bx, word ptr MOffset
                          LEs Si, ZBuffer_Pointer
                          Dec Bx
                          FLd Where_V
                          ShL Bx, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Si, Bx
                          Mov Ax, word ptr Where_X
                          @Little_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over9
                          JG @Over8
                          Test Ax, Ax
                          JBE @Over9
                          @Over8:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          Mov Cx, word ptr Check_Z
                          JNE @Over9
                          Cmp [ Es:Si ], Cx
                          JBE @Over9
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          Mov Ax, word ptr Where_S + 2
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Si ], Cx
                          And Ax, Max_Intensity;
                          Push Si
                          Push Es
                         { Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] }
                          LEA Si, Shade_Table
                          LEs Di, Area_Pointer
                          Mul word ptr Shade_Level_Type_Size
                          Add Si, word ptr Color
                          Add Di, word ptr MOffset
                          Add Si, Ax
                          Dec Di
                          MovSB
                          Pop Es
                          Pop Si
                          @Over9:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          AdC word ptr Where_X + 2, 0
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                          AdC word ptr MOffset + 2, 0
                          Add Si, 2
                         { Inc( Where_S, Delta_S ) }
                          Mov Ax, word ptr Delta_S
                          Mov Dx, word ptr Delta_S + 2
                          Add word ptr Where_S, Ax
                          AdC word ptr Where_S + 2, Dx
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Mov Ax, word ptr Where_X
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Cmp Ax, word ptr Image_Width
                          JBE @Little_Loop
                          @Done:
                          FStP Where_V
                          Pop Ds
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                          FLdD D1, Hold1
                          FLdD D2, Where_V
                          FLdD D3, Delta_V
                          LdR R1, MOffset
                          LdR R6, Area_Pointer
                          LdR R7, Where_X
                          LdR R8, Where_S
                          LdR R9, Shade_Table_Pointer
                          Sub R1, R1, #1
                          LdR R5, ZBuffer_Pointer
                          Add R6, R6, R1
                          LdR R3, Amount
                          Add R5, R5, R1, LSL #1
                         (* Repeat *)
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDivD D0, D1, D2
                          LdRSH R2, [ R5 ]
                          FToSID S0, D0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          FMRS R4, S0
                          Cmp R2, R4
                          BLE .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR R1, R8, #16
                          And R1, R1, Max_Intensity
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R4, [ R5 ]
                         (* Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] *)
                          LdR R0, Shade_Level_Type_Size
                          Mul R1, R1, R0
                          LdR R2, Color
                          Add R1, R1, R2
                          LdRB R1, [ R9, R1 ]
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Inc( Where_S, Delta_S ) *)
                          LdR R2, Delta_S
                         (* Inc( MOffset ) *)
                          Add R5, R5, #2
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                          Add R6, R6, #1
                          Add R8, R8, R2
                         (* Dec( Amount ) *)
                          SubS R3, R3, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D3
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LDone
                          LdR R0, Image_Width
                          Cmp R7, R0
                          BLE .LInnerLoop
                          .LDone:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdRSW X1, MOffset
                          LdRSW X2, Shade_Level_Type_Size
                          LdR W3, Amount
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          LdR W7, Where_X
                          LdR W8, Where_S
                          LdR X9, Shade_Table_Pointer
                          LdR W10, Delta_S
                          LdR W11, Image_Width
                          LdR W12, Color
                          Sub X1, X1, #1
                          LdR D1, Hold1
                          Add X6, X6, X1
                          LdR D2, Where_V
                          Add X5, X5, X1, LSL #1
                          LdR D3, Delta_V
                         (* Repeat *)
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDiv D0, D1, D2
                          LdRSH W0, [ X5 ]
                          FCvTZS W4, D0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          Cmp W0, W4
                          B.LE .LOver
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W4, [ X5 ]
                          LSR W1, W8, #16
                         (* Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ] *)
                          And X1, X1, Max_Intensity
                          MAdd X1, X1, X2, X12
                          LdRB W1, [ X9, X1 ]
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Inc( Where_S, Delta_S ) *)
                          Add W8, W8, W10
                         (* Inc( MOffset ) *)
                          Add X5, X5, #2
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                          Add X6, X6, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D3
                         (* Dec( Amount ) *)
                          SubS W3, W3, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LDone
                          Cmp W7, W11
                          B.LE .LInnerLoop
                          .LDone:
                        End [ 'W0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'W7', 'W8',
                              'X9', 'W10', 'W11', 'W12', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      Area_Pointer^[ MOffset ] := Shade_Table[ Calc_S, Color ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
            End [ 'Q0', 'Q1', 'Q2', 'Q3' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal Draw Gouraud shaded panel with depth.

    This procedure draws a perspective corrected gouraud
    color panel with depth on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Gouraud_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                  Var S_Array: Pass_Byte_Type; Points: Word; Color: LongInt );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Gouraud_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
        Where_V,
        Delta_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Bottom_Left_V,
        Bottom_Right_V: Double;
       {$IfDef Arm}
        Hold1: Double;
        Color_Table_Pointer,
        Shade_Table_Pointer: Pointer;
       {$EndIf}
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
       {$IfDef AMD64}
        Color_Table_Pointer,
        Shade_Table_Pointer: Pointer;
        Hold1: Double;
        Local_Change,
        Local_Shift_Control,
        Local_Max_Intensity: LongInt;
       {$EndIf}
        Ds_Left,
        Ds_Right,
        My_S_Left,
        My_S_Right,
        Top_Left_S,
        Top_Right_S: Single;
        LIndex,
        RIndex,
        Amount,
        Calc_S,
        MOffset,
        Where_S,
        Delta_S,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Shade,
        My_X_Left,
        My_Y_Left,
        TemporaryL,
        My_X_Right,
        My_Y_Right,
        Top_Left_Y,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_S,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S,
        Shade_Level_Type_Size: LongInt;
        My_Result: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max,
        Where_Left,
        Where_Right: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Shade: Word;
        Left_Points,
        Right_Points: Word_Array;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_Right := Top_Left;
          Top_Left_S := S_Array[ 0 ];
          Top_Right_S := Top_Left_S;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                    Top_Right_S := S_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                        Top_Left_S := S_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Bottom_Left_S := S_Array[ BIndex ];
          Bottom_Right_S := Bottom_Left_S;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Bottom_Left_S := S_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Bottom_Right_S := S_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Reserve error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Shade_Level_Type_Size := Shade_Level_Size;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / 256.0;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / 256.0;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Where_S is a fixed point value }
                  Where_S := Trunc( My_S_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Delta_S is a fixed point value }
                  Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_S := Where_S - ( Delta_S * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      My_Shade := Shade_Table[ Calc_S, Color ];
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1.0;
          Local_Change := My_Change;
          Local_Shift_Control := Shift_Control;
          Local_Max_Intensity := Max_Intensity;
          Shade_Table_Pointer := @Shade_Table;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
         {$IfDef Arm}
          Hold1 := 1.0;
          Shade_Table_Pointer := @Shade_Table;
          Color_Table_Pointer := @Color_Table;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_S_Left := Abs( Top_Left_S * My_Max_Intensity ) / 256.0;
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_S_Right := Abs( Top_Right_S * My_Max_Intensity ) / 256.0;
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_S_Left;
                        My_S_Left := My_S_Right;
                        My_S_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Where_S is a fixed point value }
                  Where_S := Trunc( My_S_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Delta_S is a fixed point value }
                  Delta_S := Trunc( ( ( My_S_Right - My_S_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_S := Where_S - ( Delta_S * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef AMD64}
                        Asm
                          Mov R9d, Where_X
                         { Repeat }
                          Mov R8, Shade_Table_Pointer
                          Mov R10, Color_Table_Pointer
                          Mov RSi, ZBuffer_Pointer
                          Mov RDi, Area_Pointer
                          MovSD Xmm2, Where_V
                          Mov ECx, Amount
                          MovSD Xmm3, Delta_V
                          MovSXD R11, MOffset
                          Mov R13d, Delta_S
                          MovSD Xmm1, Hold1
                          Dec R11
                         {$IfDef Prefetch}
                          Prefetch [ RSi + R11 * 2 ]
                          PrefetchW [ RDi + R11 ]
                         {$EndIf}
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test R9d, R9d
                          JLE @Over1
                         { Check_Z := Trunc( Hold1 / Where_V ) }
                          VDivSD Xmm0, Xmm1, Xmm2
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          MovSX RAx, word ptr [ RSi + R11 * 2 ]
                         {$IfDef Prefetch}
                          PrefetchW [ RDi + R11 ]
                         {$EndIf}
                          CvtSD2SI RDx, Xmm0
                          Cmp RAx, RDx
                          JBE @Over1
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ RSi + R11 * 2 ], Dx
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity }
                          MovZX RAx, word ptr Where_S + 2
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov RBx, RDx
                          And EAx, Max_Intensity
                         { My_Shade := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          ShR RBx, Shift_Amount
                          MovSXD RDx, Color
                          And EBx, Max_Depth
                          Add RAx, RDx
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] }
                          Mov EDx, Max_Depth
                          MovZX RAx, byte ptr [ R8 + RAx ]
                          Inc EDx
                          IMul EDx
                          LEA  RBx, [ EBx + EAx ]
                          Mov Al, byte ptr [ R10 + RBx ]
                          Mov [ RDi + R11 ], Al
                          @Over1:
                         { Inc( Where_X ) }
                          Inc R9d
                         { Inc( Where_S, Delta_S ) }
                          Add Where_S, R13d
                         { Where_V := Where_V + Delta_V }
                          AddSD Xmm2, Xmm3
                         { Inc( MOffset ) }
                          Inc R11
                         { Dec( Amount ) }
                          Dec ECx
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Done
                          Cmp R9d, Image_Width
                          JLE @Inner_Loop
                          @Done:
                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                              'R11', 'R12', 'R13', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                       {$Else}
                       {$IfDef Intel32}
                       {$IfDef SpeedPascal}
                        Asm
                          PushAD
                          FInit
                          Mov EDx, Where_X
                          FLd Where_V
                          Mov EAx, MOffset
                          Mov EDi, Area_Pointer
                          Dec EAx
                          Mov ESi, ZBuffer_Pointer
                          Add EDi, EAx
                          ShL EAx, 1
                          Mov ECx, Amount
                          Add ESi, EAx
                         { Repeat }
                          !Inner_Loop:
                         { If Where_X > 0 then }
                          Cmp EDx, 0
                          JLE !Over9
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          MovZX EBx, word ptr [ ESi ]
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Mov EDx, Check_Z
                          Cmp EBx, EDx
                          JBE !Over9
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Dx
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          Mov EAx, Where_S
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov EBx, Check_Z
                          SAR EAx, Shift_Value
                          And EAx, Max_Intensity
                         { My_Shade := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          ShR EBx, Shift_Amount
                          Mov EDx, Max_Depth
                          Add EAx, Color
                          And EBx, EDx
                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] }
                          Inc EDx
                          IMul EDx
                          Add EBx, EAx
                          Mov Al, Color_Table[ EBx ]
                          Mov [ EDi ], Al
                         { End}
                          !Over9:
                         { Inc( Where_S, Delta_S ) }
                          Mov EBx, Delta_S
                         { Inc( MOffset ) }
                          Add ESi, 2
                         { Inc( Where_X ) }
                          Inc dword ptr Where_X
                          Inc EDi
                          Add Where_S, EBx
                         { Dec( Amount ) }
                          Dec ECx
                         { Where_V := Where_V + Delta_V }
                          FLd Delta_V
                          FAdd
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE !Done
                          Mov EDx, Where_X
                          Cmp EDx, Image_Width
                          JLE !Inner_Loop
                          !Done:
                          FStP Where_V
                          !Over8:
                          PopAD
                        End;
                       {$Else}
                        Asm
                          PushAD
                          FInit
                          Mov EDx, Where_X
                          FLd Where_V
                          Mov EAx, MOffset
                          Mov EDi, Area_Pointer
                          Mov ESi, ZBuffer_Pointer
                          LEA EDi, [ EDi + EAx - 1 ]
                          Mov ECx, Amount
                          LEA ESi, [ ESi + EAx * 2 - 2 ]
                         { Repeat }
                          @Inner_Loop:
                         { If Where_X > 0 then }
                          Test EDx, EDx
                          JLE @Over9
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          MovZX EDx, word ptr [ ESi ]
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Mov EBx, Check_Z
                          Cmp EDx, EBx
                          JBE @Over9
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ ESi ], Bx
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          MovZX EAx, word ptr Where_S + 2
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          And EAx, Max_Intensity
                         { My_Shade := Shade_Table[ Calc_S, Color ] }
                          Mul dword ptr Shade_Level_Type_Size
                          ShR EBx, Shift_Amount
                          Mov EDx, Max_Depth
                          Add EAx, Color
                          And EBx, EDx
                          MovZX EAx, byte ptr Shade_Table[ EAx ]
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] }
                          Inc EDx
                          IMul EDx
                          Add EBx, EAx
                          Mov Al, byte ptr Color_Table[ EBx ]
                          Mov [ EDi ], Al
                         { End}
                          @Over9:
                         { Inc( Where_S, Delta_S ) }
                          Mov EBx, Delta_S
                         { Inc( MOffset ) }
                          Add ESi, 2
                         { Inc( Where_X ) }
                          Inc dword ptr Where_X
                          Inc EDi
                          Add Where_S, EBx
                         { Dec( Amount ) }
                          Dec ECx
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JLE @Done
                          Mov EDx, Where_X
                          Cmp EDx, Image_Width
                          JLE @Inner_Loop
                          @Done:
                          FStP Where_V
                          @Over8:
                          PopAD
                        End;
                       {$EndIf}
                       {$Else}
                       {$IfDef Intel16}
                        Asm
                          Push Ds
                          FInit
                         { Repeat }
                          Mov Ax, word ptr MOffset
                          LEs Di, ZBuffer_Pointer
                          Dec Ax
                          FLd Where_V
                          ShL Ax, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Di, Ax
                          Mov Ax, word ptr Where_X
                          @My_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over9
                          JG @Over8
                          Test Ax, Ax
                          JBE @Over9
                          @Over8:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          Mov Dx, word ptr Check_Z
                          JNE @Over9
                          Cmp [ Es:Di ], Dx
                          JBE @Over9
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Di ], Dx
                         { Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov Cl, Shift_Amount
                         { Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity } {16}
                          Mov Ax, word ptr Where_S + 2
                          ShR Dx, Cl
                          And Ax, Max_Intensity
                          Push Di
                          And Dx, Max_Depth
                          Push Es
                          Mov Shade, Dx
                         { My_Shade := Shade_Table[ Calc_S, Color ] }
                          LEA Si, Shade_Table
                          Mov Bx, word ptr Color
                          Mul word ptr Shade_Level_Type_Size
                          Add Bx, Ax
                          Mov Cl, Max_Depth_Bits
                          Mov Bl, [ Ds:Si + Bx ]
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] }
                          XOr Bh, Bh
                          LEA Si, Color_Table
                          ShL Bx, Cl
                          LEs Di, Area_Pointer
                          Add Bx, Shade
                          Add Di, word ptr MOffset
                          Add Si, Bx
                          Dec Di
                          MovSB
                          Pop Es
                          Pop Di
                          @Over9:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          AdC word ptr Where_X + 2, 0
                         { Inc( Where_S, Delta_S ) }
                          Mov Ax, word ptr Delta_S
                          Mov Dx, word ptr Delta_S + 2
                          Add word ptr Where_S, Ax
                          AdC word ptr Where_S + 2, Dx
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                          AdC Word ptr MOffset + 2, 0
                          Add Di, 2
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Mov Ax, word ptr Where_X
                          Cmp Ax, word ptr Image_Width
                          JBE @My_Loop
                          @Done:
                          FStP Where_V
                          Pop Ds
                        End;
                       {$Else}
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Asm
                          FLdD D1, Hold1
                          FLdD D2, Where_V
                          FLdD D3, Delta_V
                          LdR R1, MOffset
                          LdR R3, Amount
                          LdR R5, ZBuffer_Pointer
                          LdR R6, Area_Pointer
                          LdR R7, Where_X
                          Sub R1, R1, #1
                          LdR R8, Where_S
                          LdR R9, Delta_S
                          Add R6, R6, R1
                          Add R5, R5, R1, LSL #1
                         (* Repeat *)
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp R7, #0
                          BLE .LOver
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDivD D0, D1, D2
                          LdRSH R4, [ R5 ]
                          FToSID S0, D0
                          FMRS R2, S0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          Cmp R4, R2
                          BLE .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH R2, [ R5 ]
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR R1, R8, #16
                          And R1, R1, Max_Intensity
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                         (* My_Shade := Shade_Table[ Calc_S, Color ] *)
                          LdR R4, Shade_Level_Type_Size
                          ASR R2, R2, Shift_Amount
                          Mul R1, R1, R4
                          LdR R0, Color
                          Mov R4, Max_Depth
                          Add R1, R1, R0
                          LdR R0, Shade_Table_Pointer
                          And R2, R2, R4
                          LdRB R1, [ R0, R1 ]
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] *)
                          Add R4, R4, #1
                          MlA R2, R1, R4, R2
                          LdR R0, Color_Table_Pointer
                          LdRB R1, [ R0, R2 ]
                          StRB R1, [ R6 ]
                          .LOver:
                         (* Inc( Where_S, Delta_S ) *)
                          Add R8, R8, R9
                         (* Inc( MOffset ) *)
                          Add R5, R5, #2
                         (* Inc( Where_X ) *)
                          Add R7, R7, #1
                          Add R6, R6, #1
                         (* Dec( Amount ) *)
                          SubS R3, R3, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAddD D2, D2, D3
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          BLE .LDone
                          LdR R0, Image_Width
                          Cmp R7, R0
                          BLE .LInnerLoop
                          .LDone:
                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6',
                              'R7', 'R8', 'R9', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      My_Shade := Shade_Table[ Calc_S, Color ];
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Asm
                          LdRSW X1, MOffset
                          LdR W3, Amount
                          LdR X5, ZBuffer_Pointer
                          LdR X6, Area_Pointer
                          LdR W7, Where_X
                          Sub X1, X1, #1
                          LdR W8, Where_S
                          LdR W9, Delta_S
                          Add X6, X6, X1
                          Add X5, X5, X1, LSL #1
                          LdR D1, Hold1
                          LdR D2, Where_V
                          LdR D3, Delta_V
                          LdR X10, Shade_Table_Pointer
                          LdR X11, Color_Table_Pointer
                          LdR W12, Image_Width
                          LdR W13, Shade_Level_Type_Size
                          LdR W14, Color
                         (* Repeat *)
                          .LInnerLoop:
                         (* If Where_X > 0 then *)
                          Cmp W7, WZR
                          B.LE .LOver
                         (* Check_Z := Trunc( 1.0 / Where_V ) *)
                          FDiv D0, D1, D2
                          LdRSH W0, [ X5 ]
                          FCvTZS W2, D0
                         (* If ZBuffer_Pointer^[ MOffset ] > Check_Z then *)
                          Cmp W0, W2
                          B.LE .LOver
                         (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                          StRH W2, [ X5 ]
                         (* Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity *)
                          LSR W1, W8, #16
                         (* Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                         (* My_Shade := Shade_Table[ Calc_S, Color ] *)
                          And X1, X1, Max_Intensity
                          ASR W2, W2, Shift_Amount
                          Mov W4, Max_Depth
                          MAdd W1, W1, W13, W14
                          And W2, W2, W4
                          LdRB W1, [ X10, X1 ]
                         (* Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ] *)
                          Add X4, X4, #1
                          MAdd X2, X1, X4, X2
                          LdRB W1, [ X11, X2 ]
                          StRB W1, [ X6 ]
                          .LOver:
                         (* Inc( Where_S, Delta_S ) *)
                          Add W8, W8, W9
                         (* Inc( MOffset ) *)
                          Add X5, X5, #2
                         (* Inc( Where_X ) *)
                          Add W7, W7, #1
                          Add X6, X6, #1
                         (* Where_V := Where_V + Delta_V *)
                          FAdd D2, D2, D3
                         (* Dec( Amount ) *)
                          SubS W3, W3, #1
                         (* Until ( Amount <= 0 ) or ( Where_X > Image_Width ) *)
                          B.LE .LDone
                          Cmp W7, W12
                          B.LE .LInnerLoop
                          .LDone:
                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9',
                              'X10', 'X11', 'W12', 'W13', 'W14', 'D0', 'D1', 'D2', 'D3' ];
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_S := ( Where_S shr Shift_Value ) and Max_Intensity;
                                      My_Shade := Shade_Table[ Calc_S, Color ];
                                      Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Shade, Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_S, Delta_S );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                       {$EndIf} {Intel16}
                       {$EndIf} {Intel32}
                       {$EndIf} {AMD64}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef AMD64}
            Asm
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD Xmm2, Xmm3
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
            End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
           {$Else}
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
             {$EndIf} (*Neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
            End [ 'Q0', 'Q1', 'Q2', 'Q3' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
           {$EndIf} {Arm64}
           {$EndIf} {AMD64}
            Top_Left_S := Top_Left_S + Ds_Left;
            Top_Right_S := Top_Right_S + Ds_Right;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_S := S_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              Ds_Left := ( Bottom_Left_S - Top_Left_S ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_S := S_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              Ds_Right := ( Bottom_Right_S - Top_Right_S ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal draw gouraud colored panel.

    This procedure draws a perspective corrected gouraud
    color panel on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Gouraud_Color_Panel( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                  Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                  Points: Word );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Gouraud_Color_Panel';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
       {$IfDef Arm}
        Hold1,
       {$EndIf}
        Where_V,
        Delta_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        My_Red_Left,
        My_Red_Right,
        My_Blue_Left,
        My_Blue_Right,
        My_Green_Left,
        My_Green_Right: Single;
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Color,
        My_Shade,
        Calc_Red,
        Calc_Blue,
        Delta_Red,
        Where_Red,
        My_X_Left,
        My_Y_Left,
        TemporaryL,
        Calc_Green,
        Delta_Blue,
        Where_Blue,
        My_X_Right,
        My_Y_Right,
        Top_Left_Y,
        Delta_Green,
        Where_Green,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_R,
        Bottom_Left_B,
        Bottom_Left_G,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_R,
        Bottom_Right_B,
        Bottom_Right_G: LongInt;
       {$IfDef AMD64}
        Hold1: Double;
        Local_Shift_Control: LongInt;
       {$IfDef Vector}
        Where,
        Delta: Single_Color_Array;
        Calc: Integer_Color_Array;
       {$EndIf} {Vector}
       {$EndIf} {AMD64}
        My_Result: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Where_Left,
        Where_Right: Word;
        Left_Points,
        Right_Points: Word_Array;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_LeftC.Red := R_Array[ 0 ];
          Top_LeftC.Blue := B_Array[ 0 ];
          Top_LeftC.Green := G_Array[ 0 ];
          Top_Right := Top_Left;
          Top_RightC := Top_LeftC;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_RightC.Red := R_Array[ TIndex ];
                    Top_RightC.Blue := B_Array[ TIndex ];
                    Top_RightC.Green := G_Array[ TIndex ];
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_LeftC.Red := R_Array[ TIndex ];
                        Top_LeftC.Blue := B_Array[ TIndex ];
                        Top_LeftC.Green := G_Array[ TIndex ];
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Bottom_Left_R := R_Array[ BIndex ];
          Bottom_Right_R := Bottom_Left_R;
          Bottom_Left_B := B_Array[ BIndex ];
          Bottom_Right_B := Bottom_Left_B;
          Bottom_Left_G := G_Array[ BIndex ];
          Bottom_Right_G := Bottom_Left_G;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_R := R_Array[ MIndex ];
                Bottom_Left_B := B_Array[ MIndex ];
                Bottom_Left_G := G_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_R := R_Array[ MIndex ];
                Bottom_Right_B := B_Array[ MIndex ];
                Bottom_Right_G := G_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
          Area_Pointer := Image_Area;
          ZBuffer_Pointer := ZBuffer;
         { New code to prevent overflow }
          If Top_Left_Y > Million
            then
              My_Index := Million
            else
              If Top_Left_Y < -Million
                then
                  My_Index := -Million
                else
                  My_Index := Pred( Top_Left_Y ) * Image_Width;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_file, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Palette_Reserve;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel32}
          Asm
            FInit
          End;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef SpeedPascal}
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                 {$Else}
                  Asm
                    PushAD
                   { My_X_Left := Trunc( Top_Left.X ) }
                    FLd Top_Left.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_Right.X ) }
                    FLd Top_Right.X
                    FIStP My_X_Right
                   { My_V_Left := Top_Left.V }
                    FLd Top_Left.V
                    FStP My_V_Left
                   { My_V_Right := Top_Right.V }
                    FLd Top_Right.V
                    FStP My_V_Right
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_Red_Left
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_Blue_Left
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_Green_Left
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_Red_Right
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_Blue_Right
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_Green_Right
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    Cmp EAx, EBx
                    JGE @Over1
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EBx
                    FStP My_V_Left
                    FStP My_V_Right
                   { Swap My_Red_Left & My_Red_Right }
                    FLd My_Red_Left
                    FLd My_Red_Right
                   { continue swap }
                    Mov My_X_Left, EAx
                    FStP My_Red_Left
                    FStP My_Red_Right
                   { Swap My_Blue_Left & My_Blue_Right }
                    FLd My_Blue_Left
                    FLd My_Blue_Right
                    FStP My_Blue_Left
                    FStP My_Blue_Right
                   { Swap My_Green_Left & My_Green_Right }
                    FLd My_Green_Left
                    FLd My_Green_Right
                    FStP My_Green_Left
                    FStP My_Green_Right
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    Sub EAx, EBx
                   { Where_X := My_X_Left }
                    Mov Where_X, EBx
                    Inc EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EBx, My_Index
                   { Where_Red := Trunc( My_Red_Left * Shift_Control ) }
                    FLd My_Red_Left
                    FIMul Shift_Control
                    Mov Amount, EAx
                    FIStP Where_Red
                   { Where_Blue := Trunc( My_Blue_Left * Shift_Control ) }
                    FLd My_Blue_Left
                    FIMul Shift_Control
                    Mov MOffset, EBx
                    FIStP Where_Blue
                   { Where_Green := Trunc( My_Green_Left * Shift_Control ) }
                    FLd My_Green_Left
                    FIMul Shift_Control
                    FIStP Where_Green
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    FLd My_V_Right
                    FLd My_V_Left
                   { Where_V := My_V_Left }
                    FSt Where_V
                    FSub
                    FIDiv Amount
                    FStP Delta_V
                   { Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Red_Right
                    FSub My_Red_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Red
                   { Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Blue_Right
                    FSub My_Blue_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Blue
                   { Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Green_Right
                    FSub My_Green_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Green
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Cmp Where_X, 0
                    JGE @Over2
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    FLd Where_V
                    FLd Delta_V
                    FIMul Where_X
                   { Dec( MOffset, Where_X ) }
                    Mov EAx, Where_X
                    FSub
                    Sub MOffset, EAx
                    FStP Where_V
                   { Inc( Amount, Where_X ) }
                    Add Amount, EAx
                   { Where_Red := Where_Red - ( Delta_Red * Where_X ) }
                    Mov EAx, Where_X
                    IMul dword ptr Delta_Red
                    Sub Where_Red, EAx
                   { Where_Blue := Where_Blue - ( Delta_Blue * Where_X ) }
                    Mov EAx, Where_X
                    IMul dword ptr Delta_Blue
                    Sub Where_Blue, EAx
                   { Where_Green := Where_Green - ( Delta_Green * Where_X ) }
                    Mov EAx, Where_X
                    IMul dword ptr Delta_Green
                    Sub Where_Green, EAx
                   { Where_X := 0 }
                    Mov Where_X, 0
                    @Over2:
                   {$EndIf} {Faster}
                    PopAD
                    FWait
                  End;
                 {$EndIf} {SP}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                               {$IfDef SpeedPascal}
                                Asm
                                  PushAD
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  FLd1
                                  FLd Where_V
                                  FDiv
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z }
                                  Mov ESi, ZBuffer_Pointer
                                  FIStP Check_Z
                                  Mov EDx, MOffset
                                  FWait
                                  Mov EAx, Check_Z
                                  Dec EDx
                                  Mov Okay, 0
                                  Cmp [ ESi + EDx * 2 ], Ax
                                  JBE !Skip
                                  Mov Okay, 1
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ ESi + EDx * 2 ], Ax
                                  !Skip:
                                  PopAD
                                End;
                               {$Else}
                                Asm
                                  PushAD
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  FLd1
                                  FDiv Where_V
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov ESi, ZBuffer_Pointer
                                  FIStP Check_Z
                                  Mov EDx, MOffset
                                  FWait
                                  Mov EAx, Check_Z
                                  Mov Okay, False
                                  Cmp [ ESi + EDx * 2 - 2 ], Ax
                                  JBE @Skip
                                  Mov Okay, True
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ ESi + EDx * 2 - 2 ], Ax
                                  @Skip:
                                  PopAD
                                End;
                               {$EndIf} {SP}
                                If Okay
                                  then
                                    Begin
                                     {$IfDef SpeedPascal}
                                      Asm
                                        PushAD
                                        Mov EDx, $FF
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        Mov EAx, Where_Red
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        Mov EBx, Where_Blue
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        Mov ECx, Where_Green
                                        SAR EAx, Shift_Value
                                        SAR EBx, Shift_Value
                                        SAR ECx, Shift_Value
                                        And EAx, EDx
                                        And EBx, EDx
                                        And ECx, EDx
                                        Mov Calc_Red, EAx
                                        Mov Calc_Blue, EBx
                                        Mov Calc_Green, ECx
                                        PopAD
                                      End;
                                     {$Else}
                                      Asm
                                        PushAD
                                        Mov EDx, $FF
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Red + 2
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        MovZX EBx, word ptr Where_Blue + 2
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        MovZX ECx, word ptr Where_Green + 2
                                        And EAx, EDx
                                        And EBx, EDx
                                        And ECx, EDx
                                        Mov Calc_Red, EAx
                                        Mov Calc_Blue, EBx
                                        Mov Calc_Green, ECx
                                        PopAD
                                      End;
                                     {$EndIf} {SP}
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                         {$IfDef SpeedPascal}
                          Asm
                            PushAD
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                           { Inc( Where_Green, Delta_Green ) }
                            Mov ECx, Delta_Green
                            Add Where_Red, EAx
                            Add Where_Blue, EBx
                            Add Where_Green, ECx
                           { Inc( Where_X ) }
                            Inc dword ptr Where_X
                           { Inc( MOffset ) }
                            Inc dword ptr MOffset
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            FLd Delta_V
                            FAdd
                            FStP Where_V
                           { Dec( Amount ) }
                            Dec dword ptr Amount
                            PopAD
                            FWait
                          End;
                         {$Else}
                          Asm
                            PushAD
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                           { Inc( Where_Green, Delta_Green ) }
                            Mov ECx, Delta_Green
                            Add Where_Red, EAx
                            Add Where_Blue, EBx
                            Add Where_Green, ECx
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( MOffset ) }
                            Inc MOffset
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            FAdd Delta_V
                            FStP Where_V
                           { Dec( Amount ) }
                            Dec Amount
                            PopAD
                            FWait
                          End;
                         {$EndIf} {SP}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
           {$IfDef SpeedPascal}
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
           {$Else}
            Asm
              PushAD
             { Top_Left.X := Top_Left.X + D_Left.X }
              FLd Top_Left.X
              FAdd D_Left.X
              FStP Top_Left.X
             { Top_Left.V := Top_Left.V + D_Left.V }
              FLd Top_Left.V
              FAdd D_Left.V
              FStP Top_Left.V
             { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
              FLd Top_LeftC.Red
              FAdd DC_Left.Red
              FStP Top_LeftC.Red
             { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
              FLd Top_LeftC.Blue
              FAdd DC_Left.Blue
              FStP Top_LeftC.Blue
             { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
              FLd Top_LeftC.Green
              FAdd DC_Left.Green
              FStP Top_LeftC.Green
             { Top_Right.X := Top_Right.X + D_Right.X }
              FLd Top_Right.X
              FAdd D_Right.X
              FStP Top_Right.X
             { Top_Right.V := Top_Right.V + D_Right.V }
              FLd Top_Right.V
              FAdd D_Right.V
              FStP Top_Right.V
             { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
              FLd Top_RightC.Red
              FAdd DC_Right.Red
              FStP Top_RightC.Red
             { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
              FLd Top_RightC.Blue
              FAdd DC_Right.Blue
              FStP Top_RightC.Blue
             { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
              FLd Top_RightC.Green
              FAdd DC_Right.Green
              FStP Top_RightC.Green
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
              Add My_Index, EAx
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip2
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip2
             { MIndex := Left_Points[ Where_Left ] }
              MovZX EAx, word ptr Where_Left
              Dec EAx
              ShL EAx, 1
              MovZX EBx, word ptr Left_Points[ EAx ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Left_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Left_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              Mov Bottom_Left_G, EAx
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              ShL EBx, 2
              Mov EAx, [ ESi + EBx ]
             { Bottom_Left_V := 1.0 / Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Left_X, EAx
              LEA EAx, [ ESi + EBx ]
              FLd1
              FIDiv dword ptr [ EAx ]
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              FStP Bottom_Left_V
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip1
             { D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left }
              FILd Bottom_Left_X
              FSub Top_Left.X
              FIDiv Dy_Left
              FStP D_Left.X
             { D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left }
              FLd Bottom_Left_V
              FSub Top_Left.V
              FIDiv Dy_Left
              FStP D_Left.V
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
              FILd Bottom_Left_R
              FSub Top_LeftC.Red
              FIDiv Dy_Left
              FStP DC_Left.Red
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
              FILd Bottom_Left_B
              FSub Top_LeftC.Blue
              FIDiv Dy_Left
              FStP DC_Left.Blue
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
              FILd Bottom_Left_G
              FSub Top_LeftC.Green
              FIDiv Dy_Left
              FStP DC_Left.Green
              @Skip1:
             { Inc( Where_Left ) }
              Inc word ptr Where_Left
              @Skip2:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX EAx, word ptr Where_Right
              Dec EAx
              ShL EAx, 1
              MovZX EBx, word ptr Right_Points[ EAx ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Right_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Right_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              Mov Bottom_Right_G, EAx
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              ShL EBx, 2
              Mov EAx, [ ESi + EBx ]
             { Bottom_Right_V := 1.0 / Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Right_X, EAx
              LEA EAx, [ ESi + EBx ]
              FLd1
              FIDiv dword ptr [ EAx ]
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              FStP Bottom_Right_V
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right }
              FILd Bottom_Right_X
              FSub Top_Right.X
              FIDiv Dy_Right
              FStP D_Right.X
             { D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right }
              FLd Bottom_Right_V
              FSub Top_Right.V
              FIDiv Dy_Right
              FStP D_Right.V
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
              FILd Bottom_Right_R
              FSub Top_RightC.Red
              FIDiv Dy_Right
              FStP DC_Right.Red
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
              FILd Bottom_Right_B
              FSub Top_RightC.Blue
              FIDiv Dy_Right
              FStP DC_Right.Blue
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
              FILd Bottom_Right_G
              FSub Top_RightC.Green
              FIDiv Dy_Right
              FStP DC_Right.Green
              @Skip4:
             { Inc( Where_Right ) }
              Inc word ptr Where_Right
              @Skip3:
              PopAD
              FWait
            End;
           {$EndIf} {SP}
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel16}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Asm
                          Push Ds
                          FInit
                         { Repeat }
                          Mov Ax, word ptr MOffset
                          LEs Di, ZBuffer_Pointer
                          Dec Ax
                          FLd Where_V
                          ShL Ax, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Di, Ax
                          Mov Ax, word ptr Where_X
                          @My_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over9
                          JG @Over8
                          Test Ax, Ax
                          JBE @Over9
                          @Over8:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          Mov Dx, word ptr Check_Z
                          JNE @Over9
                          Cmp [ Es:Di ], Dx
                          JBE @Over9
                         { Save Where_V for later }
                          FStP Where_V
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Di ], Dx
                          Push Es
                          Push Ds
                          Push Si
                          Push Di
                         { Calc_Red := Where_Red shr Shift_Value } {16}
                          Mov Ax, word ptr Where_Red + 2
                         { Calc_Blue := Where_Blue shr Shift_Value } {16}
                          Mov Bx, word ptr Where_Blue + 2
                         { Calc_Green := Where_Green shr Shift_Value } {16}
                          Mov Cx, word ptr Where_Green + 2
                         { Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green ) }
                          Push Ax
                          Push Bx
                          Push Cx
                          Call Images8.Internal_Map_Color
                          LEs Di, Area_Pointer
                          Add Di, word ptr MOffset
                          Dec Di
                          StoSB
                          Pop Di
                          Pop Si
                          Pop Ds
                          Pop Es
                          FLd Where_V
                          @Over9:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                          AdC word ptr Where_X + 2, 0
                         { Inc( Where_Red, Delta_Red ) }
                          Mov Ax, word ptr Delta_Red
                          Mov Dx, word ptr Delta_Red + 2
                          Add word ptr Where_Red, Ax
                          AdC word ptr Where_Red + 2, Dx
                         { Inc( Where_Blue, Delta_Blue ) }
                          Mov Ax, word ptr Delta_Blue
                          Mov Dx, word ptr Delta_Blue + 2
                          Add word ptr Where_Blue, Ax
                          AdC word ptr Where_Blue + 2, Dx
                         { Inc( Where_Green, Delta_Green ) }
                          Mov Ax, word ptr Delta_Green
                          Mov Dx, word ptr Delta_Green + 2
                          Add word ptr Where_Green, Ax
                          AdC word ptr Where_Green + 2, Dx
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                          AdC word ptr MOffset, 0
                          Add Di, 2
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Mov Ax, word ptr Where_X
                          Cmp Ax, word ptr Image_Width
                          JBE @My_Loop
                          @Done:
                          FStP Where_V
                          @Out:
                          Pop Ds
                        End;
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1;
          Local_Shift_Control := Shift_Control;
         {$IfNDef Vector}
          Asm
            FInit
          End;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef Vector}
                  Asm
                   { My_X_Left := Trunc( Top_Left.X ) }
                   { My_X_Right := Trunc( Top_Right.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Left.X
                    LEA R9, Top_Right.X
                    CvtTSD2SI EAx, [ R8 ]
                    CvtTSD2SI EBx, [ R9 ]
                   {$Else}
                    CvtTSD2SI EAx, Top_Left.X
                    CvtTSD2SI EBx, Top_Right.X
                   {$EndIf}
                    Mov My_X_Left, EAx
                    Mov My_X_Right, EBx
                   { My_V_Left := Top_Left.V }
                    MovSD Xmm0, Top_Left.V
                   { My_V_Right := Top_Right.V }
                    MovSD Xmm1, Top_Right.V
                    MovSD My_V_Left, Xmm0
                    MovSD My_V_Right, Xmm1
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    Mov EAx, $7FFFFFFF
                    MovSS Xmm0, Top_LeftC.Red
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    MovSS Xmm1, Top_LeftC.Blue
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    MovSS Xmm2, Top_LeftC.Green
                    MovD Xmm6, EAx
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    MovSS Xmm3, Top_RightC.Red
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    MovSS Xmm4, Top_RightC.Blue
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    MovSS Xmm5, Top_RightC.Green
                    AndPS Xmm0, Xmm6
                    AndPS Xmm1, Xmm6
                    AndPS Xmm2, Xmm6
                    AndPS Xmm3, Xmm6
                    AndPS Xmm4, Xmm6
                    AndPS Xmm5, Xmm6
                    MovSS My_Red_Left, Xmm0
                    MovSS My_Blue_Left, Xmm1
                    MovSS My_Green_Left, Xmm2
                    MovSS My_Red_Right, Xmm3
                    MovSS My_Blue_Right, Xmm4
                    MovSS My_Green_Right, Xmm5
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    Cmp EAx, EBx
                    JGE @Over1
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EBx
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm2, My_V_Left
                    Mov My_X_Left, EAx
                    MovSD Xmm3, My_V_Right
                   { Swap My_Red_Left & My_Red_Right }
                    MovSS Xmm4, My_Red_Left
                    MovSD My_V_Left, Xmm3
                    MovSD My_V_Right, Xmm2
                    MovSS Xmm5, My_Red_Right
                   { Swap My_Blue_Left & My_Blue_Right }
                    MovSS Xmm6, My_Blue_Left
                    MovSS My_Red_Left, Xmm5
                    MovSS My_Red_Right, Xmm4
                    MovSS Xmm7, My_Blue_Right
                   { Swap My_Green_Left & My_Green_Right }
                    MovSS Xmm8, My_Green_Left
                    MovSS My_Blue_Left, Xmm7
                    MovSS My_Blue_Right, Xmm6
                    MovSS Xmm9, My_Green_Right
                    MovSS My_Green_Right, Xmm8
                    MovSS My_Green_Left, Xmm9
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Sub EAx, EBx
                   { Where_X := My_X_Left }
                    Mov Where_X, EBx
                    Inc EAx
                    Mov Amount, EAx
                    CvtSI2SD Xmm3, EAx
                    CvtSI2SS Xmm6, EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EBx, My_Index
                   { Where.Red := My_Red_Left }
                    MovSS Xmm0, My_Red_Left
                    Mov MOffset, EBx
                   { Where.Blue := My_Blue_Left }
                    MovSS Xmm1, My_Blue_Left
                    MovSS Where.Red, Xmm0
                   { Where.Green := My_Green_Left }
                    MovSS Xmm2, My_Green_Left
                    MovSS Where.Blue, Xmm1
                   { Where.Alpha := 0 }
                    XOr RAx, RAx
                    MovSS Where.Green, Xmm2
                    Mov Where.Alpha, EAx
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    MovSD Xmm2, My_V_Left
                    MovSD Xmm1, My_V_Right
                   { Where_V := My_V_Left }
                    MovSD Where_V, Xmm2
                    SubSD Xmm1, Xmm2
                    VDivSD Xmm4, Xmm1, Xmm3
                   { Delta.Red := ( My_Red_Right - My_Red_Left ) / Amount }
                    MovSS Xmm0, My_Red_Right
                   { Delta.Blue := ( My_Blue_Right - My_Blue_Left ) / Amount )  }
                    MovSS Xmm1, My_Blue_Right
                   { Delta.Green := ( My_Green_Right - My_Green_Left ) / Amount }
                    MovSS Xmm2, My_Green_Right
                    MovSD Delta_V, Xmm4
                    SubSS Xmm0, My_Red_Left
                    SubSS Xmm1, My_Blue_Left
                    SubSS Xmm2, My_Green_Left
                    DivSS Xmm0, Xmm6
                    DivSS Xmm1, Xmm6
                    DivSS Xmm2, Xmm6
                   { Delta.Alpha := 0 }
                    Mov Delta.Alpha, EAx
                    MovSS Delta.Red, Xmm0
                    MovSS Delta.Blue, Xmm1
                    MovSS Delta.Green, Xmm2
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Mov EAx, Where_X
                    Test EAx, EAx
                    JGE @Over2
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    CvtSI2SD Xmm1, EAx
                    MovSD Xmm0, Where_V
                    MulSD Xmm1, Delta_V
                   { Dec( MOffset, Where_X ) }
                    SubSD Xmm0, Xmm1
                    Sub MOffset, EAx
                    MovSD Where_V, Xmm0
                   { Inc( Amount, Where_X ) }
                    Add Amount, EAx
                   { Where := Where - ( Delta * Where_X ) }
                    CvtSI2SS Xmm7, EAx
                    MovUPS Xmm0, Where
                    MovUPS Xmm1, Delta
                    ShufPS Xmm7, Xmm7, 0
                    MulPS Xmm1, Xmm7
                    SubPS Xmm0, Xmm1
                   { Where_X := 0 }
                    Mov Where_X, 0
                    MovUPS Where, Xmm0
                    @Over2:
                   {$EndIf} {Faster}
                  End [ 'RAx', 'RBx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3',
                        'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7', 'Xmm8', 'Xmm9' ];
                 {$Else}
                  Asm
                   { My_X_Left := Trunc( Top_Left.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Left.X
                    CvtTSD2SI EAx, [ R8 ]
                   {$Else}
                    CvtTSD2SI EAx, Top_Left.X
                   {$EndIf}
                    Mov My_X_Left, EAx
                   { My_X_Right := Trunc( Top_Right.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Right.X
                    CvtTSD2SI EBx, [ R8 ]
                   {$Else}
                    CvtTSD2SI EBx, Top_Right.X
                   {$EndIf}
                    Mov My_X_Right, EBx
                   { My_V_Left := Top_Left.V }
                    MovSD Xmm0, Top_Left.V
                    MovSD My_V_Left, Xmm0
                   { My_V_Right := Top_Right.V }
                    MovSD Xmm1, Top_Right.V
                    MovSD My_V_Right, Xmm1
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_Red_Left
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_Blue_Left
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_Green_Left
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_Red_Right
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_Blue_Right
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_Green_Right
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    FWait
                    Cmp EAx, EBx
                    JGE @Over1
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm0, My_V_Left
                    MovSD Xmm1, My_V_Right
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EBx
                    MovSD My_V_Left, Xmm1
                    MovSD My_V_Right, Xmm0
                   { Swap My_Red_Left & My_Red_Right }
                    MovSS Xmm2, My_Red_Left
                    MovSS Xmm3, My_Red_Right
                   { continue swap }
                    Mov My_X_Left, EAx
                    MovSS My_Red_Left, Xmm3
                    MovSS My_Red_Right, Xmm2
                   { Swap My_Blue_Left & My_Blue_Right }
                    MovSS Xmm0, My_Blue_Left
                    MovSS Xmm1, My_Blue_Right
                    MovSS My_Blue_Left, Xmm1
                    MovSS My_Blue_Right, Xmm0
                   { Swap My_Green_Left & My_Green_Right }
                    MovSS Xmm2, My_Green_Left
                    MovSS Xmm3, My_Green_Right
                    MovSS My_Green_Left, Xmm3
                    MovSS My_Green_Right, Xmm2
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Sub EAx, EBx
                   { Where_X := My_X_Left }
                    Mov Where_X, EBx
                    Inc EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EBx, My_Index
                   {$IfDef ErrorOverride}
                    Mov R8d, Local_Shift_Control
                    CvtSI2SS Xmm7, R8d
                   {$Else}
                    CvtSI2SS Xmm7, Local_Shift_Control
                   {$EndIf}
                   { Where_Red := Trunc( My_Red_Left * Shift_Control ) }
                    MovSS Xmm0, My_Red_Left
                    MulSS Xmm0, Xmm7
                    Mov Amount, EAx
                    CvtSI2SD Xmm3, EAx
                    CvtTSS2SI EAx, Xmm0
                    Mov Where_Red, EAx
                   { Where_Blue := Trunc( My_Blue_Left * Shift_Control ) }
                    MovSS Xmm1, My_Blue_Left
                    MulSS Xmm1, Xmm7
                    Mov MOffset, EBx
                    CvtTSS2SI EAx, Xmm1
                    Mov Where_Blue, EAx
                   { Where_Green := Trunc( My_Green_Left * Shift_Control ) }
                    MovSS Xmm0, My_Green_Left
                    MulSS Xmm0, Xmm7
                    CvtTSS2SI EAx, Xmm0
                    Mov Where_Green, EAx
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    MovSD Xmm1, My_V_Right
                    MovSD Xmm2, My_V_Left
                   { Where_V := My_V_Left }
                    MovSD Where_V, Xmm2
                    SubSD Xmm1, Xmm2
                    DivSD Xmm1, Xmm3
                    MovSD Delta_V, Xmm1
                   { Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Red_Right
                    FSub My_Red_Left
                    FIDiv Amount
                    FIMul Local_Shift_Control
                    FIStP Delta_Red
                   { Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Blue_Right
                    FSub My_Blue_Left
                    FIDiv Amount
                    FIMul Local_Shift_Control
                    FIStP Delta_Blue
                   { Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Green_Right
                    FSub My_Green_Left
                    FIDiv Amount
                    FIMul Local_Shift_Control
                    FIStP Delta_Green
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Cmp Where_X, 0
                    JGE @Over2
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    Mov EAx, Where_X
                    MovSD Xmm0, Where_V
                    CvtSI2SD Xmm1, EAx
                    MulSD Xmm1, Delta_V
                   { Dec( MOffset, Where_X ) }
                    SubSD Xmm0, Xmm1
                    Sub MOffset, EAx
                    MovSD Where_V, Xmm0
                   { Inc( Amount, Where_X ) }
                    Add Amount, EAx
                   { Where_Red := Where_Red - ( Delta_Red * Where_X ) }
                    FWait
                    IMul Delta_Red
                    Sub Where_Red, EAx
                   { Where_Blue := Where_Blue - ( Delta_Blue * Where_X ) }
                    Mov EAx, Where_X
                    IMul Delta_Blue
                    Sub Where_Blue, EAx
                   { Where_Green := Where_Green - ( Delta_Green * Where_X ) }
                    Mov EAx, Where_X
                    IMul Delta_Green
                    Sub Where_Green, EAx
                   { Where_X := 0 }
                    Mov Where_X, 0
                    @Over2:
                   {$EndIf} {Faster}
                  End [ 'RAx', 'RBx', 'RDx', 'R8', 'St(0)', 'St(1)', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                 {$EndIf} {Vector}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  MovSD Xmm0, Hold1
                                  DivSD Xmm0, Where_V
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov RSi, ZBuffer_Pointer
                                  MovSXD RDx, MOffset
                                  CvtSD2SI EAx, Xmm0
                                  Mov Check_Z, EAx
                                  Cmp [ RSi + RDx * 2 - 2 ], Ax
                                  JBE @Skip
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ RSi + RDx * 2 - 2 ], Ax
                                  @Skip:
                                  SetA Okay
                                End [ 'RAx', 'RDx', 'RSi', 'Xmm0' ];
                                If Okay
                                  then
                                    Begin
                                     {$IfDef Vector}
                                      Asm
                                       { Calc := Trunc( Where ) }
                                        MovUPS Xmm0, Where
                                        CvtTPS2DQ Xmm1, Xmm0
                                        MovDQU Calc, Xmm1
                                      End [ 'Xmm0', 'Xmm1' ];
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc.Red, Calc.Blue, Calc.Green );
                                     {$Else}
                                      Asm
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Red + 2
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        MovZX EBx, word ptr Where_Blue + 2
                                        And EAx, $FF
                                        And EBx, $FF
                                        Mov Calc_Red, EAx
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Green + 2
                                        Mov Calc_Blue, EBx
                                        And EAx, $FF
                                        Mov Calc_Green, EAx
                                      End [ 'RAx', 'RBx' ];
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                     {$EndIf} {Vector}
                                    End;
                              End;
                         {$IfDef Vector}
                          Asm
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( MOffset ) }
                            Inc MOffset
                           { Dec( Amount ) }
                            Dec Amount
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm0, Where_V
                           { Where := Where + Delta }
                            MovUPS Xmm1, Where
                            MovUPS Xmm2, Delta
                            AddSD Xmm0, Delta_V
                            AddPS Xmm1, Xmm2
                            MovSD Where_V, Xmm0
                            MovUPS Where, Xmm1
                          End [ 'Xmm0', 'Xmm1', 'Xmm2' ];
                         {$Else}
                          Asm
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                            Add Where_Red, EAx
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                            Add Where_Blue, EBx
                           { Inc( Where_Green, Delta_Green ) }
                            Mov EAx, Delta_Green
                            Add Where_Green, EAx
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( MOffset ) }
                            Inc MOffset
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm0, Where_V
                            AddSD Xmm0, Delta_V
                            MovSD Where_V, Xmm0
                           { Dec( Amount ) }
                            Dec Amount
                          End [ 'RAx', 'RBx', 'Xmm0' ];
                         {$EndIf} {Vector}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Asm
             { Top_Left := Top_Left + D_Left }
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
             { Top_Right := Top_Right + D_Right }
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
             { Top_LeftC := Top_LeftC + DC_Left }
              MovUPS Xmm4, Top_LeftC
              MovUPS Xmm5, DC_Left
             { Top_RightC := Top_RightC + DC_Right }
              MovUPS Xmm6, Top_RightC
              MovUPS Xmm7, DC_Right
              AddPD Xmm0, Xmm1
              AddPD  Xmm2, Xmm3
              AddPS Xmm4, Xmm5
              AddPS Xmm6, Xmm7
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
              MovUPS Top_LeftC, Xmm4
              MovUPS Top_RightC, Xmm6
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
              Add My_Index, EAx
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip2
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip2
             { MIndex := Left_Points[ Where_Left ] }
              MovZX RAx, word ptr Where_Left
              MovZX RBx, word ptr Left_Points[ RAx * 2 - 2 ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov R8, R_Array
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov R9, B_Array
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov R10, G_Array
              MovZX R8, byte ptr [ R8 + RBx ]
              MovZX R9, byte ptr [ R9 + RBx ]
              MovZX R10, byte ptr [ R10 + RBx ]
              Mov Bottom_Left_R, R8d
              Mov Bottom_Left_B, R9d
              Mov Bottom_Left_G, R10d
             { Bottom_Left_X := X_Array[ MIndex ] }
              ShL RBx, 2
              Mov R8, X_Array
             { Bottom_Left_V := 1.0 / Z_Array[ MIndex ] }
              Mov R9, Z_Array
              Mov EAx, [ R8 + RBx ]
              LEA R9, [ R9 + RBx ]
              Mov Bottom_Left_X, EAx
              MovSD Xmm0, Hold1
              CvtSI2SD Xmm1, dword ptr [ R9 ]
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              DivSD Xmm0, Xmm1
              Mov EAx, [ RSi + RBx ]
              MovSD Bottom_Left_V, Xmm0
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip1
              CvtSI2SD Xmm7, EAx
              CvtSI2SS Xmm6, EAx
             { D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_X
              CvtSI2SD Xmm0, R8d
             {$Else}
              CvtSI2SD Xmm0, Bottom_Left_X
             {$EndIf}
              SubSD Xmm0, Top_Left.X
              DivSD Xmm0, Xmm7
             { D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left }
              MovSD Xmm1, Bottom_Left_V
              MovSD D_Left.X, Xmm0
              SubSD Xmm1, Top_Left.V
              DivSD Xmm1, Xmm7
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R9d, Bottom_Left_R
              CvtSI2SS Xmm2, R9d
             {$Else}
              CvtSI2SS Xmm2, Bottom_Left_R
             {$EndIf}
              MovSD D_Left.V, Xmm1
              SubSS Xmm2, Top_LeftC.Red
              DivSS Xmm2, Xmm6
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_B
              CvtSI2SS Xmm3, R8d
             {$Else}
              CvtSI2SS Xmm3, Bottom_Left_B
             {$EndIf}
              MovSS DC_Left.Red, Xmm2
              SubSS Xmm3, Top_LeftC.Blue
              DivSS Xmm3, Xmm6
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R9d, Bottom_Left_G
              CvtSI2SS Xmm4, R9d
             {$Else}
              CvtSI2SS Xmm4, Bottom_Left_G
             {$EndIf}
              MovSS DC_Left.Blue, Xmm3
              SubSS Xmm4, Top_LeftC.Green
              DivSS Xmm4, Xmm6
              MovSS DC_Left.Green, Xmm4
              @Skip1:
             { Inc( Where_Left ) }
              Inc word ptr Where_Left
              @Skip2:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX RAx, word ptr Where_Right
              MovZX RBx, word ptr Right_Points[ RAx * 2 - 2 ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov R8, R_Array
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov R9, B_Array
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov R10, G_Array
              MovZX R8, byte ptr [ R8 + RBx ]
              MovZX R9, byte ptr [ R9 + RBx ]
              MovZX R10, byte ptr [ R10 + RBx ]
              Mov Bottom_Right_R, R8d
              Mov Bottom_Right_B, R9d
              Mov Bottom_Right_G, R10d
             { Bottom_Right_X := X_Array[ MIndex ] }
              ShL RBx, 2
              Mov R8, X_Array
             { Bottom_Right_V := 1.0 / Z_Array[ MIndex ] }
              Mov R9, Z_Array
              Mov EAx, [ R8 + RBx ]
              LEA R9, [ R9 + RBx ]
              Mov Bottom_Right_X, EAx
              MovSD Xmm0, Hold1
              CvtSI2SD Xmm1, dword ptr [ R9 ]
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              DivSD Xmm0, Xmm1
              Mov EAx, [ RSi + RBx ]
              MovSD Bottom_Right_V, Xmm0
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
              CvtSI2SD Xmm7, EAx
              CvtSI2SS Xmm6, EAx
             { D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_X
              CvtSI2SD Xmm0, R8d
             {$Else}
              CvtSI2SD Xmm0, Bottom_Right_X
             {$EndIf}
              SubSD Xmm0, Top_Right.X
              DivSD Xmm0, Xmm7
             { D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right }
              MovSD Xmm1, Bottom_Right_V
              MovSD D_Right.X, Xmm0
              SubSD Xmm1, Top_Right.V
              DivSD Xmm1, Xmm7
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R9d, Bottom_Right_R
              CvtSI2SS Xmm2, R9d
             {$Else}
              CvtSI2SS Xmm2, Bottom_Right_R
             {$EndIf}
              MovSD D_Right.V, Xmm1
              SubSS Xmm2, Top_RightC.Red
              DivSS Xmm2, Xmm6
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_B
              CvtSI2SS Xmm3, R8d
             {$Else}
              CvtSI2SS Xmm3, Bottom_Right_B
             {$EndIf}
              MovSS DC_Right.Red, Xmm2
              SubSS Xmm3, Top_RightC.Blue
              DivSS Xmm3, Xmm6
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R9d, Bottom_Right_G
              CvtSI2SS Xmm4, R9d
             {$Else}
              CvtSI2SS Xmm4, Bottom_Right_G
             {$EndIf}
              MovSS DC_Right.Blue, Xmm3
              SubSS Xmm4, Top_RightC.Green
              DivSS Xmm4, Xmm6
              MovSS DC_Right.Green, Xmm4
              @Skip4:
             { Inc( Where_Right ) }
              Inc word ptr Where_Right
              @Skip3:
            End [ 'RAx', 'RBx', 'RSi', 'R8', 'R9', 'R10', 'Xmm0', 'Xmm1',
                  'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Arm}
          Hold1 := 1.0;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 (* Check_Z := Trunc( 1.0 / Where_V ) *)
                                  FLdD D1, Hold1
                                  FLdD D2, Where_V
                                  FDivD D0, D1, D2
                                  FtoSID S0, D0
                                  FStS S0, Check_Z
                                End [ 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                                        LdR R1, MOffset
                                        LdR R2, ZBuffer_Pointer
                                        LdR R3, Check_Z
                                        Sub R1, R1, #1
                                        LSL R0, R1, #1
                                        StRH R3, [ R2, R0 ]
                                       (* Calc_Red := Where_Red shr Shift_Value *)
                                        LdR R1, Where_Red
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Red
                                       (* Calc_Blue := Where_Blue shr Shift_Value *)
                                        LdR R1, Where_Blue
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Blue
                                       (* Calc_Green := Where_Green shr Shift_Value *)
                                        LdR R1, Where_Green
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Green
                                      End [ 'R0', 'R1', 'R2', 'R3' ];
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                          Asm
                           (* Inc( Where_Red, Delta_Red ) *)
                            LdR R0, Delta_Red
                           (* Inc( Where_Blue, Delta_Blue ) *)
                            LdR R1, Delta_Blue
                           (* Inc( Where_Green, Delta_Green ) *)
                            LdR R2, Delta_Green
                            LdR R3, Where_Red
                            LdR R4, Where_Blue
                            LdR R5, Where_Green
                            Add R0, R0, R3
                            Add R1, R1, R4
                            Add R2, R2, R5
                           (* Where_V := Where_V + Delta_V *)
                            FLdD D0, Delta_V
                            StR R0, Where_Red
                            FLdD D1, Where_V
                            StR R1, Where_Blue
                            FAddD D2, D0, D1
                            StR R2, Where_Green
                           (* Inc( Where_X ) *)
                            LdR R3, Where_X
                            FStD D2, Where_V
                           (* Inc( MOffset ) *)
                            LdR R4, MOffset
                           (* Dec( Amount ) *)
                            LdR R5, Amount
                            Add R3, R3, #1
                            Add R4, R4, #1
                            Sub R5, R5, #1
                            StR R3, Where_X
                            StR R4, MOffset
                            StR R5, Amount
                          End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 (* Check_Z := Trunc( 1.0 / Where_V ) *)
                                  LdR D1, Hold1
                                  LdR D2, Where_V
                                  FDiv D0, D1, D2
                                  FCvTZS W0, D0
                                  StR W0, Check_Z
                                End [ 'X0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                                        LdRSW X1, MOffset
                                        LdR X2, ZBuffer_Pointer
                                        LdR W3, Check_Z
                                        Sub X1, X1, #1
                                        LSL X0, X1, #1
                                        StRH W3, [ X2, X0 ]
                                       (* Calc_Red := Where_Red shr Shift_Value *)
                                        LdR W1, Where_Red
                                       (* Calc_Blue := Where_Blue shr Shift_Value *)
                                        LdR W2, Where_Blue
                                       (* Calc_Green := Where_Green shr Shift_Value *)
                                        LdR W3, Where_Green
                                        LSR W1, W1, Shift_Value
                                        LSR W2, W2, Shift_Value
                                        LSR W3, W3, Shift_Value
                                        StR W1, Calc_Red
                                        StR W2, Calc_Blue
                                        StR W3, Calc_Green
                                      End [ 'X0', 'X1', 'X2', 'X3' ];
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                          Asm
                           (* Inc( Where_Red, Delta_Red ) *)
                            LdR W0, Delta_Red
                           (* Inc( Where_Blue, Delta_Blue ) *)
                            LdR W1, Delta_Blue
                           (* Inc( Where_Green, Delta_Green ) *)
                            LdR W2, Delta_Green
                            LdR W3, Where_Red
                            LdR W4, Where_Blue
                            LdR W5, Where_Green
                           (* Where_V := Where_V + Delta_V *)
                            LdR D0, Delta_V
                            LdR D1, Where_V
                            Add W0, W0, W3
                            Add W1, W1, W4
                            Add W2, W2, W5
                            StR W0, Where_Red
                            StR W1, Where_Blue
                            StR W2, Where_Green
                            FAdd D2, D0, D1
                           (* Inc( Where_X ) *)
                            LdR W3, Where_X
                           (* Inc( MOffset ) *)
                            LdR W4, MOffset
                           (* Dec( Amount ) *)
                            LdR W5, Amount
                            StR D2, Where_V
                            Add W3, W3, #1
                            Add W4, W4, #1
                            Sub W5, W5, #1
                            StR W3, Where_X
                            StR W4, MOffset
                            StR W5, Amount
                          End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$Else}
                        Unfinished.
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
              LdR Q4, Top_LeftC
              LdR Q5, DC_Left
              LdR Q6, Top_RightC
              LdR Q7, DC_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1.2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.4S, V4.4S, V5.4S
              FAdd V6.4S, V6.4S, V7.4S
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E25D484  (* FAdd V4.4S,V4.4S,V5.4S *)
              .Long 0x4E27D4C6  (* FAdd V6.4S,V6.4S,V7.4S *)
             {$EndIf} (*Neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
              StR Q4, Top_LeftC
              StR Q6, Top_RightC
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Arm64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If My_X_Right < My_X_Left
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      Area_Pointer^[ MOffset ] := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Arm}
         {$EndIf} {AMD64}
         {$EndIf} {Intel16}
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Palette_Release;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Palette_Release error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Color panel type - Internal draw gouraud colored panel with depth.

    This procedure draws a perspective corrected gouraud
    color panel with depth on the image surface.

***********************************************************)

    Procedure Color_Panel_Type.Internal_Draw_Gouraud_Color_Panel_Depth( Var X_Array, Y_Array, Z_Array: Pass_Integer_Type;
                                                                        Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                        Points: Word );
      Const
        Title = 'Color_Panel_Type.Internal_Draw_Gouraud_Color_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Top_Left,
        Top_Right: Side_Record_Type;
       {$IfDef Arm}
        Hold1,
       {$EndIf}
        Where_V,
        Delta_V,
        My_V_Left,
        TemporaryD,
        My_V_Right,
        Bottom_Left_V,
        Bottom_Right_V: Double;
        Area_Pointer: BImage_Type_Pointer;
        ZBuffer_Pointer: ZBuffer_Type_Pointer;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        My_Red_Left,
        My_Red_Right,
        My_Blue_Left,
        My_Blue_Right,
        My_Green_Left,
        My_Green_Right: Single;
        Amount,
        MOffset,
        Check_Z,
        Where_X,
        Dy_Left,
        Dy_Right,
        My_Index,
        My_Color,
        My_Shade,
        Calc_Red,
        Calc_Blue,
        Delta_Red,
        Where_Red,
        My_X_Left,
        My_Y_Left,
        TemporaryL,
        Calc_Green,
        Delta_Blue,
        Where_Blue,
        My_X_Right,
        My_Y_Right,
        Top_Left_Y,
        Delta_Green,
        Where_Green,
        Top_Right_Y,
        Image_Width,
        Image_Height,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_R,
        Bottom_Left_B,
        Bottom_Left_G,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_R,
        Bottom_Right_B,
        Bottom_Right_G: LongInt;
       {$IfDef AMD64}
        Local_Shift_Control: LongInt;
        Hold1: Double;
       {$IfDef Vector}
        Where,
        Delta: Single_Color_Array;
        Calc: Integer_Color_Array;
       {$EndIf} {Vector}
       {$EndIf} {AMD64}
        My_Result: Integer_Type;
        BIndex,
        MIndex,
        TIndex,
        Array_Max: Word_Type;
        Left_Edges,
        Right_Edges: Integer;
        Where_Left,
        Where_Right: Word;
        Left_Points,
        Right_Points: Word_Array;
        Okay: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef MSDOS}
        Try
       {$EndIf}
          Image_Width := X_Area;
          Image_Height := Y_Area;
          Array_Max := Image_Width * Image_Height;
         { Now clip the panel if out of bounds }
          If ( Y_Array[ 0 ] > Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
               {$EndIf}
                Exit;
              End;
          For TIndex := 0 to Pred( Points ) do
            If Z_Array[ TIndex ] <= 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
                 {$EndIf}
                  Exit;
                End;
         { Now set up the top coordinates }
          TIndex := 1;
          Top_Left.X := X_Array[ 0 ];
          Top_Left_Y := Y_Array[ 0 ];
          Top_Right_Y := Top_Left_Y;
          Top_Left.V := 1.0 / Z_Array[ 0 ];
          Top_LeftC.Red := R_Array[ 0 ];
          Top_LeftC.Blue := B_Array[ 0 ];
          Top_LeftC.Green := G_Array[ 0 ];
          Top_Right := Top_Left;
          Top_RightC := Top_LeftC;
          While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
            Begin
              If X_Array[ TIndex ] < Top_Right.X
                then
                  Begin
                    Top_RightC.Red := R_Array[ TIndex ];
                    Top_RightC.Blue := B_Array[ TIndex ];
                    Top_RightC.Green := G_Array[ TIndex ];
                    Top_Right.X := X_Array[ TIndex ];
                    Top_Right_Y := Y_Array[ TIndex ];
                    Top_Right.V := 1.0 / Z_Array[ TIndex ];
                  End
                else
                  If X_Array[ TIndex ] > Top_Left.X
                    then
                      Begin
                        Top_LeftC.Red := R_Array[ TIndex ];
                        Top_LeftC.Blue := B_Array[ TIndex ];
                        Top_LeftC.Green := G_Array[ TIndex ];
                        Top_Left.X := X_Array[ TIndex ];
                        Top_Left_Y := Y_Array[ TIndex ];
                        Top_Left.V := 1.0 / Z_Array[ TIndex ];
                      End;
              Inc( TIndex );
            End;
         { Now set up the bottom coordinates }
          BIndex := Pred( Points );
          Bottom_Left_R := R_Array[ BIndex ];
          Bottom_Right_R := Bottom_Left_R;
          Bottom_Left_B := B_Array[ BIndex ];
          Bottom_Right_B := Bottom_Left_B;
          Bottom_Left_G := G_Array[ BIndex ];
          Bottom_Right_G := Bottom_Left_G;
          Bottom_Left_X := X_Array[ BIndex ];
          Bottom_Right_X := Bottom_Left_X;
          Bottom_Left_Y := Y_Array[ BIndex ];
          Bottom_Right_Y := Bottom_Left_Y;
          Bottom_Left_V := 1.0 / Z_Array[ BIndex ];
          Bottom_Right_V := Bottom_Left_V;
          Dec( BIndex );
         { Determine which sides the other points are on and set things up }
          Left_Edges := 1;
          Where_Left := 1;
          Right_Edges := 1;
          Where_Right := 1;
          For MIndex := TIndex to BIndex do
            Begin
              If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Trunc( Top_Left.X ),
                                 Top_Left_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) > 0
                then
                  Begin
                    Left_Points[ Left_Edges ] := MIndex;
                    Inc( Left_Edges );
                  End
                else
                  If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Trunc( Top_Right.X ),
                                     Top_Right_Y, X_Array[ MIndex ], Y_Array[ MIndex ] ) < 0
                    then
                      Begin
                        Right_Points[ Right_Edges ] := MIndex;
                        Inc( Right_Edges );
                      End;
            End;
          Left_Points[ Left_Edges ] := Pred( Points );
          Right_Points[ Right_Edges ] := Pred( Points );
         { Now set up the bottoms for the first loop }
          If Left_Edges > 1
            then
              Begin
                MIndex := Left_Points[ Where_Left ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Left_R := R_Array[ MIndex ];
                Bottom_Left_B := B_Array[ MIndex ];
                Bottom_Left_G := G_Array[ MIndex ];
                Bottom_Left_X := X_Array[ MIndex ];
                Bottom_Left_Y := Y_Array[ MIndex ];
                Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Left );
              End;
          If Right_Edges > 1
            then
              Begin
                MIndex := Right_Points[ Where_Right ];
               {$IfDef Debug}
                If MIndex >= Points
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLn( Trace_File, Title + ': MIndex range check error' );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                     {$EndIf}
                      RunError( Range_Check_Error );
                    End;
               {$EndIf} {Debug}
                Bottom_Right_R := R_Array[ MIndex ];
                Bottom_Right_B := B_Array[ MIndex ];
                Bottom_Right_G := G_Array[ MIndex ];
                Bottom_Right_X := X_Array[ MIndex ];
                Bottom_Right_Y := Y_Array[ MIndex ];
                Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                Inc( Where_Right );
              End;
          Dy_Left := Bottom_Left_Y - Top_Left_Y;
          Dy_Right := Bottom_Right_Y - Top_Right_Y;
          If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, range check error' );
               {$EndIf}
                Exit;
              End;
          TemporaryD := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
          D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
          TemporaryD := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
          D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
          Exit;
        End;
       {$EndIf} {MSDOS}
        My_Result := Color_Semaphore.Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Reserve_Fast error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
        Area_Pointer := Image_Area;
        ZBuffer_Pointer := ZBuffer;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                My_Index := -Million
              else
                My_Index := Pred( Top_Left_Y ) * Image_Width;
        My_Result := Palette_Reserve;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PnlClr8.' + Title + ': Palette_Reserve error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$IfNDef MSDOS}
        Try
       {$EndIf}
         {$IfNDef Optimize}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_Right.X < Top_Left.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel32}
          Asm
            FInit
          End;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef SpeedPascal}
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_Right.X < Top_Left.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                 {$Else}
                  Asm
                    PushAD
                   { My_X_Left := Trunc( Top_Left.X ) }
                    FLd Top_Left.X
                    FIStP My_X_Left
                   { My_X_Right := Trunc( Top_Right.X ) }
                    FLd Top_Right.X
                    FIStP My_X_Right
                   { My_V_Left := Top_Left.V }
                    FLd Top_Left.V
                    FStP My_V_Left
                   { My_V_Right := Top_Right.V }
                    FLd Top_Right.V
                    FStP My_V_Right
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_Red_Left
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_Blue_Left
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_Green_Left
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_Red_Right
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_Blue_Right
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_Green_Right
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    Cmp EAx, EBx
                    JGE @Over1
                   { Swap My_V_Left & My_V_Right }
                    FLd My_V_Left
                    FLd My_V_Right
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EBx
                    FStP My_V_Left
                    FStP My_V_Right
                   { Swap My_Red_Left & My_Red_Right }
                    FLd My_Red_Left
                    FLd My_Red_Right
                   { continue swap }
                    Mov My_X_Left, EAx
                    FStP My_Red_Left
                    FStP My_Red_Right
                   { Swap My_Blue_Left & My_Blue_Right }
                    FLd My_Blue_Left
                    FLd My_Blue_Right
                    FStP My_Blue_Left
                    FStP My_Blue_Right
                   { Swap My_Green_Left & My_Green_Right }
                    FLd My_Green_Left
                    FLd My_Green_Right
                    FStP My_Green_Left
                    FStP My_Green_Right
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Mov EAx, My_X_Right
                    Mov EBx, My_X_Left
                    Sub EAx, EBx
                   { Where_X := My_X_Left }
                    Mov Where_X, EBx
                    Inc EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EBx, My_Index
                   { Where_Red := Trunc( My_Red_Left * Shift_Control ) }
                    FLd My_Red_Left
                    FIMul Shift_Control
                    Mov Amount, EAx
                    FIStP Where_Red
                   { Where_Blue := Trunc( My_Blue_Left * Shift_Control ) }
                    FLd My_Blue_Left
                    FIMul Shift_Control
                    Mov MOffset, EBx
                    FIStP Where_Blue
                   { Where_Green := Trunc( My_Green_Left * Shift_Control ) }
                    FLd My_Green_Left
                    FIMul Shift_Control
                    FIStP Where_Green
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    FLd My_V_Right
                    FLd My_V_Left
                   { Where_V := My_V_Left }
                    FSt Where_V
                    FSub
                    FIDiv Amount
                    FStP Delta_V
                   { Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Red_Right
                    FSub My_Red_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Red
                   { Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Blue_Right
                    FSub My_Blue_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Blue
                   { Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control ) }
                    FLd My_Green_Right
                    FSub My_Green_Left
                    FIDiv Amount
                    FIMul Shift_Control
                    FIStP Delta_Green
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Cmp Where_X, 0
                    JGE @Over2
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    FLd Where_V
                    FLd Delta_V
                    FIMul Where_X
                   { Dec( MOffset, Where_X ) }
                    Mov EAx, Where_X
                    FSub
                    Sub MOffset, EAx
                    FStP Where_V
                   { Inc( Amount, Where_X ) }
                    Add Amount, EAx
                   { Where_Red := Where_Red - ( Delta_Red * Where_X ) }
                    IMul dword ptr Delta_Red
                    Sub Where_Red, EAx
                   { Where_Blue := Where_Blue - ( Delta_Blue * Where_X ) }
                    Mov EAx, Where_X
                    IMul dword ptr Delta_Blue
                    Sub Where_Blue, EAx
                   { Where_Green := Where_Green - ( Delta_Green * Where_X ) }
                    Mov EAx, Where_X
                    IMul dword ptr Delta_Green
                    Sub Where_Green, EAx
                   { Where_X := 0 }
                    Mov Where_X, 0
                    @Over2:
                   {$EndIf}
                    PopAD
                    FWait
                  End;
                 {$EndIf} {SP}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
{Changed}
                               {$IfDef SpeedPascal}
                                Asm
                                  PushAD
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  FLd1
                                  FLd Where_V
                                  FDiv
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov ESi, ZBuffer_Pointer
                                  FIStP Check_Z
                                  Mov EDx, MOffset
                                  FWait
                                  Mov EAx, Check_Z
                                  Dec EDx
                                  Mov Okay, 0
                                  Cmp [ ESi + EDx * 2 ], Ax
                                  JBE !Skip1
                                  And Ax, $7FFF
                                  Mov Okay, 1
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ ESi + EDx * 2 ], Ax
                                 { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                  ShR EAx, Shift_Amount
                                  And EAx, Max_Depth
                                  Mov My_Shade, EAx
                                  !Skip1:
                                  PopAD
                                End;
                               {$Else}
                                Asm
                                  PushAD
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  FLd1
                                  FDiv Where_V
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov ESi, ZBuffer_Pointer
                                  FIStP Check_Z
                                  Mov EDx, MOffset
                                  FWait
                                  Mov EAx, Check_Z
                                  Mov Okay, False
                                  Cmp [ ESi + EDx * 2 - 2 ], Ax
                                  JBE @Skip1
                                  And Ax, $7FFF
                                  Mov Okay, True
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ ESi + EDx * 2 - 2 ], Ax
                                 { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                  ShR EAx, Shift_Amount
                                  And EAx, Max_Depth
                                  Mov My_Shade, EAx
                                  @Skip1:
                                  PopAD
                                End;
                               {$EndIf} {SP}
                                If Okay
                                  then
                                    Begin
                                     {$IfDef SpeedPascal}
                                      Asm
                                        PushAD
                                        Mov EDx, $FF
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        Mov EAx, Where_Red
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        Mov EBx, Where_Blue
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        Mov ECx, Where_Green
                                        SAR EAx, Shift_Value
                                        SAR EBx, Shift_Value
                                        SAR ECx, Shift_Value
                                        And EAx, EDx
                                        And EBx, EDx
                                        And ECx, EDx
                                        Mov Calc_Red, EAx
                                        Mov Calc_Blue, EBx
                                        Mov Calc_Green, ECx
                                        PopAD
                                      End;
                                     {$Else}
                                      Asm
                                        PushAD
                                        Mov EDx, $FF
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Red + 2
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        MovZX EBx, word ptr Where_Blue + 2
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        MovZX ECx, word ptr Where_Green + 2
                                        And EAx, EDx
                                        And EBx, EDx
                                        And ECx, EDx
                                        Mov Calc_Red, EAx
                                        Mov Calc_Blue, EBx
                                        Mov Calc_Green, ECx
                                        PopAD
                                      End;
                                     {$EndIf} {SP}
{Changed}
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                         {$IfDef SpeedPascal}
                          Asm
                            PushAD
                           { Inc( Where_X ) }
                            Inc dword ptr Where_X
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                           { Inc( Where_Green, Delta_Green ) }
                            Mov ECx, Delta_Green
                            Add Where_Red, EAx
                            Add Where_Blue, EBx
                            Add Where_Green, ECx
                           { Inc( MOffset ) }
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            Inc dword ptr MOffset
                            FLd Delta_V
                            FAdd
                            PopAD
                            FStP Where_V
                            { Dec( Amount ) }
                            Dec dword ptr Amount
                            FWait
                          End;
                         {$Else}
                          Asm
                            PushAD
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                           { Inc( Where_Green, Delta_Green ) }
                            Mov ECx, Delta_Green
                            Add Where_Red, EAx
                            Add Where_Blue, EBx
                            Add Where_Green, ECx
                           { Inc( MOffset ) }
                           { Where_V := Where_V + Delta_V }
                            FLd Where_V
                            Inc MOffset
                            FAdd Delta_V
                            PopAD
                            FStP Where_V
                            { Dec( Amount ) }
                            Dec Amount
                            FWait
                          End;
                         {$EndIf} {SP}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
           {$IfDef SpeedPascal}
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
           {$Else}
            Asm
              PushAD
             { Top_Left.X := Top_Left.X + D_Left.X }
              FLd Top_Left.X
              FAdd D_Left.X
              FStP Top_Left.X
             { Top_Left.V := Top_Left.V + D_Left.V }
              FLd Top_Left.V
              FAdd D_Left.V
              FStP Top_Left.V
             { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
              FLd Top_LeftC.Red
              FAdd DC_Left.Red
              FStP Top_LeftC.Red
             { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
              FLd Top_LeftC.Blue
              FAdd DC_Left.Blue
              FStP Top_LeftC.Blue
             { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
              FLd Top_LeftC.Green
              FAdd DC_Left.Green
              FStP Top_LeftC.Green
             { Top_Right.X := Top_Right.X + D_Right.X }
              FLd Top_Right.X
              FAdd D_Right.X
              FStP Top_Right.X
             { Top_Right.V := Top_Right.V + D_Right.V }
              FLd Top_Right.V
              FAdd D_Right.V
              FStP Top_Right.V
             { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
              FLd Top_RightC.Red
              FAdd DC_Right.Red
              FStP Top_RightC.Red
             { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
              FLd Top_RightC.Blue
              FAdd DC_Right.Blue
              FStP Top_RightC.Blue
             { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
              FLd Top_RightC.Green
              FAdd DC_Right.Green
              FStP Top_RightC.Green
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
             { Inc( Top_Left_Y ) }
              Inc dword ptr Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc dword ptr Top_Right_Y
              Add My_Index, EAx
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip2
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip2
             { MIndex := Left_Points[ Where_Left ] }
              MovZX EAx, word ptr Where_Left
              Dec EAx
              ShL EAx, 1
              MovZX EBx, word ptr Left_Points[ EAx ]
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Left_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Left_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              Mov Bottom_Left_G, EAx
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              ShL EBx, 2
              Mov EAx, [ ESi + EBx ]
             { Bottom_Left_V := 1.0 / Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Left_X, EAx
              LEA EAx, [ ESi + EBx ]
              FLd1
              FIDiv dword ptr [ EAx ]
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              FStP Bottom_Left_V
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip1
             { D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left }
              FILd Bottom_Left_X
              FSub Top_Left.X
              FIDiv Dy_Left
              FStP D_Left.X
             { D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left }
              FLd Bottom_Left_V
              FSub Top_Left.V
              FIDiv Dy_Left
              FStP D_Left.V
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
              FILd Bottom_Left_R
              FSub Top_LeftC.Red
              FIDiv Dy_Left
              FStP DC_Left.Red
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
              FILd Bottom_Left_B
              FSub Top_LeftC.Blue
              FIDiv Dy_Left
              FStP DC_Left.Blue
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
              FILd Bottom_Left_G
              FSub Top_LeftC.Green
              FIDiv Dy_Left
              FStP DC_Left.Green
              @Skip1:
             { Inc( Where_Left ) }
              Inc word ptr Where_Left
              @Skip2:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX EAx, word ptr Where_Right
              Dec EAx
              ShL EAx, 1
              MovZX EBx, word ptr Right_Points[ EAx ]
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov ESi, R_Array
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov ESi, B_Array
              Mov Bottom_Right_R, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov ESi, G_Array
              Mov Bottom_Right_B, EAx
              MovZX EAx, byte ptr [ ESi + EBx ]
              Mov Bottom_Right_G, EAx
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov ESi, X_Array
              ShL EBx, 2
              Mov EAx, [ ESi + EBx ]
             { Bottom_Right_V := 1.0 / Z_Array[ MIndex ] }
              Mov ESi, Z_Array
              Mov Bottom_Right_X, EAx
              LEA EAx, [ ESi + EBx ]
              FLd1
              FIDiv dword ptr [ EAx ]
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov ESi, Y_Array
              FStP Bottom_Right_V
              Mov EAx, [ ESi + EBx ]
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right }
              FILd Bottom_Right_X
              FSub Top_Right.X
              FIDiv Dy_Right
              FStP D_Right.X
             { D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right }
              FLd Bottom_Right_V
              FSub Top_Right.V
              FIDiv Dy_Right
              FStP D_Right.V
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
              FILd Bottom_Right_R
              FSub Top_RightC.Red
              FIDiv Dy_Right
              FStP DC_Right.Red
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
              FILd Bottom_Right_B
              FSub Top_RightC.Blue
              FIDiv Dy_Right
              FStP DC_Right.Blue
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
              FILd Bottom_Right_G
              FSub Top_RightC.Green
              FIDiv Dy_Right
              FStP DC_Right.Green
              @Skip4:
             { Inc( Where_Right ) }
              Inc word ptr Where_Right
              @Skip3:
              PopAD
              FWait
            End;
           {$EndIf} {SP}
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Intel16}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_Right.X < Top_Left.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Asm
                          Push Ds
                          FInit
                         { Repeat }
                          Mov Ax, word ptr MOffset
                          LEs Di, ZBuffer_Pointer
                          Dec Ax
                          FLd Where_V
                          ShL Ax, 1
                          Mov Dx, word ptr Where_X + 2
                          Add Di, Ax
                          Mov Ax, word ptr Where_X
                          @My_Loop:
                         { If Where_X > 0 then }
                          Test Dx, Dx
                          JL @Over9
                          JG @Over8
                          Test Ax, Ax
                          JBE @Over9
                          @Over8:
                         { Check_Z := Trunc( 1.0 / Where_V ) }
                          FLd1
                          FDiv St(0), St(1)
                          FIStP Check_Z
                         { If ZBuffer_Pointer^[ MOffset ] > Check_Z then }
                          FWait
                          Cmp word ptr Check_Z + 2, 0
                          Mov Dx, word ptr Check_Z
                          JNE @Over9
                          Cmp [ Es:Di ], Dx
                          JBE @Over9
                         { Save Where_V for later }
                          FStP Where_V
                         { ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                          Mov [ Es:Di ], Dx
                         { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                          Mov Cl, Shift_Amount
                          Push Es
                          ShR Dx, Cl
                          Push Ds
                          And Dx, Max_Depth
                          Push Si
                          Mov word ptr My_Shade, Dx
                          Push Di
                         { Calc_Red := Where_Red shr Shift_Value } {16}
                          Mov Ax, word ptr Where_Red + 2
                         { Calc_Blue := Where_Blue shr Shift_Value } {16}
                          Mov Bx, word ptr Where_Blue + 2
                         { Calc_Green := Where_Green shr Shift_Value } {16}
                          Mov Cx, word ptr Where_Green + 2
                          Push Ax
                          Push Bx
                          Push Cx
                         { My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green ) }
                          Call Images8.Internal_Map_Color
                         { Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ] }
                          Mov Dx, Max_Depth
                          Mov Bx, word ptr My_Shade
                          Inc Dx
                          LEA Si, Color_Table
                          IMul Dx
                          LEs Di, Area_Pointer
                          Add Bx, Ax
                          Add Di, word ptr MOffset
                          Add Si, Bx
                          Dec Di
                          MovSB
                          Pop Di
                          Pop Si
                          Pop Ds
                          Pop Es
                          FLd Where_V
                          @Over9:
                         { Inc( Where_X ) }
                          Add word ptr Where_X, 1
                         { Inc( Where_Red, Delta_Red ) }
                          Mov Ax, word ptr Delta_Red
                          AdC word ptr Where_X + 2, 0
                          Mov Dx, word ptr Delta_Red + 2
                          Add word ptr Where_Red, Ax
                         { Inc( Where_Blue, Delta_Blue ) }
                          Mov Ax, word ptr Delta_Blue
                          AdC word ptr Where_Red + 2, Dx
                          Mov Dx, word ptr Delta_Blue + 2
                          Add word ptr Where_Blue, Ax
                         { Inc( Where_Green, Delta_Green ) }
                          Mov Ax, word ptr Delta_Green
                          AdC word ptr Where_Blue + 2, Dx
                          Mov Dx, word ptr Delta_Green + 2
                          Add word ptr Where_Green, Ax
                          AdC word ptr Where_Green + 2, Dx
                         { Inc( MOffset ) }
                          Add word ptr MOffset, 1
                          AdC word ptr MOffset, 0
                          Add Di, 2
                         { Dec( Amount ) }
                          Sub word ptr Amount, 1
                          SbB word ptr Amount + 2, 0
                         { Where_V := Where_V + Delta_V }
                          FAdd Delta_V
                         { Until ( Amount <= 0 ) or ( Where_X > Image_Width ) }
                          JL @Done
                          JNZ @SkipRest
                          Cmp word ptr Amount, 0
                          JBE @Done
                          @SkipRest:
                          Mov Dx, word ptr Where_X + 2
                          Cmp Dx, word ptr Image_Width + 2
                          JG @Done
                          Mov Ax, word ptr Where_X
                          Cmp Ax, word ptr Image_Width
                          JBE @My_Loop
                          @Done:
                          FStP Where_V
                          Pop Ds
                        End;
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef AMD64}
          Hold1 := 1;
          Local_Shift_Control := Shift_Control;
         {$IfNDef Vector}
          Asm
            FInit
          End;
         {$EndIf}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                 {$IfDef Vector}
                  Asm
                   { My_X_Left := Trunc( Top_Left.X ) }
                   { My_X_Right := Trunc( Top_Right.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Left.X
                    LEA R9, Top_Right.X
                    CvtTSD2SI EAx, [ R8 ]
                    CvtTSD2SI EDx, [ R9 ]
                   {$Else}
                    CvtTSD2SI EAx, Top_Left.X
                    CvtTSD2SI EDx, Top_Right.X
                   {$EndIf}
                    Mov My_X_Left, EAx
                    Mov My_X_Right, EDx
                   { My_V_Left := Top_Left.V }
                    MovSD Xmm0, Top_Left.V
                   { My_V_Right := Top_Right.V }
                    MovSD Xmm1, Top_Right.V
                    MovSD My_V_Left, Xmm0
                    MovSD My_V_Right, Xmm1
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    Mov EAx, $7FFFFFFF
                    MovSS Xmm0, Top_LeftC.Red
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    MovSS Xmm1, Top_LeftC.Blue
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    MovSS Xmm2, Top_LeftC.Green
                    MovD Xmm6, EAx
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    MovSS Xmm3, Top_RightC.Red
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    MovSS Xmm4, Top_RightC.Blue
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    MovSS Xmm5, Top_RightC.Green
                    AndPS Xmm0, Xmm6
                    AndPS Xmm1, Xmm6
                    AndPS Xmm2, Xmm6
                    AndPS Xmm3, Xmm6
                    AndPS Xmm4, Xmm6
                    AndPS Xmm5, Xmm6
                    MovSS My_Red_Left, Xmm0
                    MovSS My_Blue_Left, Xmm1
                    MovSS My_Green_Left, Xmm2
                    MovSS My_Red_Right, Xmm3
                    MovSS My_Blue_Right, Xmm4
                    MovSS My_Green_Right, Xmm5
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EDx, My_X_Left
                    Cmp EAx, EDx
                    JGE @Over1
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm0, My_V_Left
                    MovSD Xmm1, My_V_Right
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EDx
                    MovSD My_V_Left, Xmm1
                    MovSD My_V_Right, Xmm0
                   { Swap My_Red_Left & My_Red_Right }
                    MovSS Xmm2, My_Red_Left
                    MovSS Xmm3, My_Red_Right
                   { continue swap }
                    Mov My_X_Left, EAx
                    MovSS My_Red_Left, Xmm3
                    MovSS My_Red_Right, Xmm2
                   { Swap My_Blue_Left & My_Blue_Right }
                    MovSS Xmm0, My_Blue_Left
                    MovSS Xmm1, My_Blue_Right
                    MovSS My_Blue_Left, Xmm1
                    MovSS My_Blue_Right, Xmm0
                   { Swap My_Green_Left & My_Green_Right }
                    MovSS Xmm2, My_Green_Left
                    MovSS Xmm3, My_Green_Right
                    MovSS My_Green_Left, Xmm3
                    MovSS My_Green_Right, Xmm2
                    Mov EAx, My_X_Right
                    Mov EDx, My_X_Left
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Sub EAx, EDx
                   { Where_X := My_X_Left }
                    Mov Where_X, EDx
                    Inc EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EDx, My_Index
                    Mov Amount, EAx
                    CvtSI2SD Xmm7, EAx
                    CvtSI2SS Xmm6, EAx
                    Mov MOffset, EDx
                   { Where.Red := My_Red_Left }
                    MovSS Xmm0, My_Red_Left
                   { Where.Blue := My_Blue_Left }
                    MovSS Xmm1, My_Blue_Left
                   { Where.Green := My_Green_Left }
                    MovSS Xmm2, My_Green_Left
                   { Where.Alpha := 0 }
                    XOr EAx, EAx
                    MovSS Where.Red, Xmm0
                    MovSS Where.Blue, Xmm1
                    MovSS Where.Green, Xmm2
                    Mov Where.Alpha, EAx
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    MovSD Xmm1, My_V_Right
                    MovSD Xmm2, My_V_Left
                    SubSD Xmm1, Xmm2
                   { Where_V := My_V_Left }
                    MovSD Where_V, Xmm2
                    DivSD Xmm1, Xmm7
                   { Delta.Red := ( My_Red_Right - My_Red_Left ) / Amount }
                    MovSS Xmm3, My_Red_Right
                    MovSD Delta_V, Xmm1
                    SubSS Xmm3, My_Red_Left
                   { Delta.Blue := ( My_Blue_Right - My_Blue_Left ) / Amount )  }
                    MovSS Xmm4, My_Blue_Right
                    DivSS Xmm3, Xmm6
                    SubSS Xmm4, My_Blue_Left
                    MovSS Delta.Red, Xmm3
                    DivSS Xmm4, Xmm6
                   { Delta.Green := ( My_Green_Right - My_Green_Left ) / Amount }
                    MovSS Xmm5, My_Green_Right
                    MovSS Delta.Blue, Xmm4
                    SubSS Xmm5, My_Green_Left
                    DivSS Xmm5, Xmm6
                   { Delta.Alpha := 0 }
                    Mov Delta.Alpha, EAx
                    MovSS Delta.Green, Xmm5
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Cmp Where_X, 0
                    JGE @Over2
                   { Dec( MOffset, Where_X ) }
                    Mov EAx, Where_X
                   { Inc( Amount, Where_X ) }
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    MovSD Xmm1, Where_V
                    CvtSI2SD Xmm2, EAx
                    Sub MOffset, EAx
                    Add Amount, EAx
                    MulSD Xmm2, Delta_V
                   { Where := Where - ( Delta * Where_X ) }
                    CvtSI2SS Xmm7, EAx
                    SubSD Xmm1, Xmm2
                    MovUPS Xmm0, Where
                    ShufPS Xmm7, Xmm7, 0
                    MovUPS Xmm2, Delta
                    MovSD Where_V, Xmm1
                    MulPS Xmm2, Xmm7
                    SubPS Xmm0, Xmm2
                   { Where_X := 0 }
                    Mov Where_X, 0
                    MovUPS Where, Xmm0
                    @Over2:
                   {$EndIf}
                  End [ 'RAx', 'RDx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
                 {$Else}
                  Asm
                   { My_X_Left := Trunc( Top_Left.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Left.X
                    CvtTSD2SI EAx, [ R8 ]
                   {$Else}
                    CvtTSD2SI EAx, Top_Left.X
                   {$EndIf}
                    Mov My_X_Left, EAx
                   { My_X_Right := Trunc( Top_Right.X ) }
                   {$IfDef ErrorOverride}
                    LEA R8, Top_Right.X
                    CvtTSD2SI EDx, [ R8 ]
                   {$Else}
                    CvtTSD2SI EDx, Top_Right.X
                   {$EndIf}
                    Mov My_X_Right, EDx
                   { My_V_Left := Top_Left.V }
                    MovSD Xmm0, Top_Left.V
                    MovSD My_V_Left, Xmm0
                   { My_V_Right := Top_Right.V }
                    MovSD Xmm1, Top_Right.V
                    MovSD My_V_Right, Xmm1
                   { My_Red_Left := Abs( Top_LeftC.Red ) }
                    FLd Top_LeftC.Red
                    FAbs
                    FStP My_Red_Left
                   { My_Blue_Left := Abs( Top_LeftC.Blue ) }
                    FLd Top_LeftC.Blue
                    FAbs
                    FStP My_Blue_Left
                   { My_Green_Left := Abs( Top_LeftC.Green ) }
                    FLd Top_LeftC.Green
                    FAbs
                    FStP My_Green_Left
                   { My_Red_Right := Abs( Top_RightC.Red ) }
                    FLd Top_RightC.Red
                    FAbs
                    FStP My_Red_Right
                   { My_Blue_Right := Abs( Top_RightC.Blue ) }
                    FLd Top_RightC.Blue
                    FAbs
                    FStP My_Blue_Right
                   { My_Green_Right := Abs( Top_RightC.Green ) }
                    FLd Top_RightC.Green
                    FAbs
                    FStP My_Green_Right
                   { If My_X_Right < My_X_Left then }
                    Mov EAx, My_X_Right
                    Mov EDx, My_X_Left
                    Cmp EAx, EDx
                    JGE @Over1
                   { Swap My_V_Left & My_V_Right }
                    MovSD Xmm0, My_V_Left
                    MovSD Xmm1, My_V_Right
                   { SwapL( My_X_Left, My_X_Right ) }
                    Mov My_X_Right, EDx
                    MovSD My_V_Left, Xmm1
                   { Swap My_Red_Left & My_Red_Right }
                    MovSS Xmm2, My_Red_Left
                    MovSD My_V_Right, Xmm0
                    MovSS Xmm3, My_Red_Right
                    Mov My_X_Left, EAx
                    MovSS My_Red_Left, Xmm3
                   { Swap My_Blue_Left & My_Blue_Right }
                    MovSS Xmm0, My_Blue_Left
                    MovSS My_Red_Right, Xmm2
                    MovSS Xmm1, My_Blue_Right
                    MovSS My_Blue_Left, Xmm1
                    MovSS My_Blue_Right, Xmm0
                   { Swap My_Green_Left & My_Green_Right }
                    MovSS Xmm2, My_Green_Left
                    FWait
                    MovSS Xmm3, My_Green_Right
                    MovSS My_Green_Left, Xmm3
                    MovSS My_Green_Right, Xmm2
                    Mov EAx, My_X_Right
                    Mov EDx, My_X_Left
                    @Over1:
                   { Amount := Succ( My_X_Right - My_X_Left ) }
                    Sub EAx, EDx
                   { Where_X := My_X_Left }
                    Mov Where_X, EDx
                    Inc EAx
                   { MOffset := My_Index + My_X_Left }
                    Add EDx, My_Index
                    Mov Amount, EAx
                    Mov MOffset, EDx
                   {$IfDef ErrorOverride}
                    Mov R8d, Local_Shift_Control
                    CvtSI2SS Xmm7, R8d
                   {$Else}
                    CvtSI2SS Xmm7, Local_Shift_Control
                   {$EndIf}
                   { Where_Red := Trunc( My_Red_Left * Shift_Control ) }
                    MovSS Xmm0, My_Red_Left
                    MulSS Xmm0, Xmm7
                    CvtTSS2SI EAx, Xmm0
                    Mov Where_Red, EAx
                   { Where_Blue := Trunc( My_Blue_Left * Shift_Control ) }
                    MovSS Xmm1, My_Blue_Left
                    MulSS Xmm1, Xmm7
                    CvtTSS2SI EAx, Xmm1
                    Mov Where_Blue, EAx
                   { Where_Green := Trunc( My_Green_Left * Shift_Control ) }
                    MovSS Xmm2, My_Green_Left
                    MulSS Xmm2, Xmm7
                    CvtTSS2SI EAx, Xmm2
                   { Delta_V := ( My_V_Right - My_V_Left ) / Amount }
                    MovSD Xmm1, My_V_Right
                    Mov Where_Green, EAx
                    MovSD Xmm2, My_V_Left
                   { Where_V := My_V_Left }
                    MovSD Where_V, Xmm2
                    SubSD Xmm1, Xmm2
                   {$IfDef ErrorOverride}
                    Mov R8d, Amount
                    CvtSI2SD Xmm7, R8d
                   {$Else}
                    CvtSI2SD Xmm7, Amount
                   {$EndIf}
                    DivSD Xmm1, Xmm7
                   { Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control ) }
                    MovSS Xmm0, My_Red_Right
                    MovSD Delta_V, Xmm1
                    SubSS Xmm0, My_Red_Left
                   {$IfDef ErrorOverride}
                    Mov R8d, Amount
                    CvtSI2SS Xmm6, R8d
                   {$Else}
                    CvtSI2SS Xmm6, Amount
                   {$EndIf}
                    DivSS Xmm0, Xmm6
                   {$IfDef ErrorOverride}
                    Mov R8d, Local_Shift_Control
                    CvtSI2SS Xmm7, R8d
                   {$Else}
                    CvtSI2SS Xmm7, Local_Shift_Control
                   {$EndIf}
                    MulSS Xmm0, Xmm7
                    CvtTSS2SI EAx, Xmm0
                   { Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control ) }
                    MovSS Xmm1, My_Blue_Right
                    Mov Delta_Red, EAx
                    SubSS Xmm1, My_Blue_Left
                    DivSS Xmm1, Xmm6
                    MulSS Xmm1, Xmm7
                    CvtTSS2SI EAx, Xmm1
                   { Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control ) }
                    MovSS Xmm0, My_Green_Right
                    Mov Delta_Blue, EAx
                    SubSS Xmm0, My_Green_Left
                    DivSS Xmm0, Xmm6
                    MulSS Xmm0, Xmm7
                    CvtTSS2SI EAx, Xmm0
                    Mov Delta_Green, EAx
                   {$IfDef Faster}
                   { If Where_X < 0 then }
                    Cmp Where_X, 0
                    JGE @Over2
                   { Where_V := Where_V - ( Delta_V * Where_X ) }
                    MovSD Xmm1, Where_V
                    Mov EAx, Where_X
                    CvtSI2SD Xmm2, EAx
                    MulSD Xmm2, Delta_V
                    SubSD Xmm1, Xmm2
                    MovSD Where_V, Xmm1
                   { Dec( MOffset, Where_X ) }
                    Sub MOffset, EAx
                   { Inc( Amount, Where_X ) }
                    Add Amount, EAx
                   { Where_Red := Where_Red - ( Delta_Red * Where_X ) }
                    IMul Delta_Red
                    Sub Where_Red, EAx
                   { Where_Blue := Where_Blue - ( Delta_Blue * Where_X ) }
                    Mov EAx, Where_X
                    IMul Delta_Blue
                    Sub Where_Blue, EAx
                   { Where_Green := Where_Green - ( Delta_Green * Where_X ) }
                    Mov EAx, Where_X
                    IMul Delta_Green
                    Sub Where_Green, EAx
                   { Where_X := 0 }
                    Mov Where_X, 0
                    @Over2:
                   {$EndIf} {Faster}
                  End [ 'RAx', 'RDx', 'R8', 'St(0)', 'St(1)', 'Xmm0', 'Xmm1',
                        'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
                 {$EndIf} {Vector}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 { Check_Z := Trunc( 1.0 / Where_V ) }
                                  MovSD Xmm0, Hold1
                                  DivSD Xmm0, Where_V
                                 { Okay := ZBuffer_Pointer^[ MOffset ] > Check_Z } { Delphi chokes here }
                                  Mov RSi, ZBuffer_Pointer
                                  MovSXD RDx, MOffset
                                  CvtSD2SI EAx, Xmm0
                                  Cmp [ RSi + RDx * 2 - 2 ], Ax
                                  JBE @Skip1
                                 { If Okay then ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) }
                                  Mov [ RSi + RDx * 2 - 2 ], Ax
                                  Mov Check_Z, EAx
                                  @Skip1:
                                  SetA Okay
                                End [ 'RAx', 'RDx', 'RSi', 'Xmm0' ];
                                If Okay
                                  then
                                    Begin
                                     {$IfDef Vector}
                                      Asm
                                       { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                        Mov EAx, Check_Z
                                       { Calc := Trunc( Where ) }
                                        MovUPS Xmm0, Where
                                        ShR EAx, Shift_Amount
                                        CvtTPS2DQ Xmm1, Xmm0
                                        And EAx, Max_Depth
                                        MovDQU Calc, Xmm1
                                        Mov My_Shade, EAx
                                      End [ 'RAx', 'Xmm0', 'Xmm1' ];
                                      My_Color := Internal_Map_Color( Calc.Red, Calc.Blue, Calc.Green );
                                     {$Else}
                                      Asm
                                       { Calc_Red := Where_Red shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Red + 2
                                       { Calc_Blue := Where_Blue shr Shift_Value } {16}
                                        MovZX EBx, word ptr Where_Blue + 2
                                        And EAx, $FF
                                        And EBx, $FF
                                        Mov Calc_Red, EAx
                                       { Calc_Green := Where_Green shr Shift_Value } {16}
                                        MovZX EAx, word ptr Where_Green + 2
                                        Mov Calc_Blue, EBx
                                        And EAx, $FF
                                       { My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth }
                                        Mov EBx, Check_Z
                                        Mov Calc_Green, EAx
                                        ShR EBx, Shift_Amount
                                        And EBx, Max_Depth
                                        Mov My_Shade, EBx
                                      End [ 'RAx', 'RBx' ];
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                     {$EndIf} {Vector}
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                         {$IfDef Vector}
                          Asm
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Where := Where + Delta }
                            MovUPS Xmm0, Where
                            MovUPS Xmm1, Delta
                           { Inc( MOffset ) }
                            Inc MOffset
                            AddPS Xmm0, Xmm1
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm2, Where_V
                            MovUPS Where, Xmm0
                            AddSD Xmm2, Delta_V
                            { Dec( Amount ) }
                            Dec Amount
                            MovSD Where_V, Xmm2
                          End [ 'Xmm0', 'Xmm1', 'Xmm2' ];
                         {$Else}
                          Asm
                           { Inc( Where_X ) }
                            Inc Where_X
                           { Inc( Where_Red, Delta_Red ) }
                            Mov EAx, Delta_Red
                            Add Where_Red, EAx
                           { Inc( Where_Blue, Delta_Blue ) }
                            Mov EBx, Delta_Blue
                            Add Where_Blue, EBx
                           { Inc( Where_Green, Delta_Green ) }
                            Mov EAx, Delta_Green
                            Add Where_Green, EAx
                           { Inc( MOffset ) }
                            Inc MOffset
                           { Where_V := Where_V + Delta_V }
                            MovSD Xmm0, Where_V
                            AddSD Xmm0, Delta_V
                            MovSD Where_V, Xmm0
                            { Dec( Amount ) }
                            Dec Amount
                          End [ 'RAx', 'RBx', 'Xmm0' ];
                         {$EndIf} {Vector}
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Asm
             { Top_Left := Top_Left + D_Left }
              MovUPD Xmm0, Top_Left
              MovUPD Xmm1, D_Left
             { Top_Right := Top_Right + D_Right }
              MovUPD Xmm2, Top_Right
              MovUPD Xmm3, D_Right
              AddPD Xmm0, Xmm1
              AddPD  Xmm2, Xmm3
              MovUPD Top_Left, Xmm0
              MovUPD Top_Right, Xmm2
             { Top_LeftC := Top_LeftC + DC_Left }
              MovUPS Xmm4, Top_LeftC
              MovUPS Xmm5, DC_Left
             { Top_RightC := Top_RightC + DC_Right }
              MovUPS Xmm6, Top_RightC
              MovUPS Xmm7, DC_Right
              AddPS Xmm4, Xmm5
              AddPS Xmm6, Xmm7
             { Inc( My_Index, Image_Width ) }
              Mov EAx, Image_Width
              MovUPS Top_LeftC, Xmm4
              MovUPS Top_RightC, Xmm6
              Add My_Index, EAx
             { Inc( Top_Left_Y ) }
              Inc Top_Left_Y
             { Inc( Top_Right_Y ) }
              Inc Top_Right_Y
             { Dec( Dy_Left ) }
              Dec Dy_Left
             { If Dy_Left <= 0 then }
              JNLE @Skip2
             { Dec( Left_Edges ) }
              Dec Left_Edges
             { If Left_Edges > 0 then }
              JLE @Skip2
             { MIndex := Left_Points[ Where_Left ] }
              MovZX RAx, word ptr Where_Left
             { Bottom_Left_R := R_Array[ MIndex ] }
              Mov RCx, R_Array
             { Bottom_Left_B := B_Array[ MIndex ] }
              Mov RDx, B_Array
              MovZX RBx, word ptr Left_Points[ RAx * 2 - 2 ]
             { Bottom_Left_G := G_Array[ MIndex ] }
              Mov RAx, G_Array
              MovZX ECx, byte ptr [ RCx + RBx ]
              MovZX EDx, byte ptr [ RDx + RBx ]
              MovZX EAx, byte ptr [ RAx + RBx ]
              Mov Bottom_Left_R, ECx
              Mov Bottom_Left_B, EDx
              Mov Bottom_Left_G, EAx
             { Bottom_Left_X := X_Array[ MIndex ] }
              Mov R8, X_Array
              ShL RBx, 2
             { Bottom_Left_V := 1.0 / Z_Array[ MIndex ] }
              Mov R9, Z_Array
              Mov EAx, [ R8 + RBx ]
              LEA R9, [ R9 + RBx ]
              Mov Bottom_Left_X, EAx
              CvtSI2SD Xmm1, dword ptr [ R9 ]
              MovSD Xmm0, Hold1
             { Bottom_Left_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              DivSD Xmm0, Xmm1
              Mov EAx, [ RSi + RBx ]
              MovSD Bottom_Left_V, Xmm0
              Mov Bottom_Left_Y, EAx
             { Dy_Left := Bottom_Left_Y - Top_Left_Y }
              Sub EAx, Top_Left_Y
              Mov Dy_Left, EAx
             { If Dy_Left > 0 then }
              JLE @Skip1
             { D_Left.X := ( Bottom_Left_X - Top_Left.X ) / Dy_Left }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Left_X
              CvtSI2SD Xmm1, R8d
             {$Else}
              CvtSI2SD Xmm1, Bottom_Left_X
             {$EndIf}
              SubSD Xmm1, Top_Left.X
              CvtSI2SD Xmm7, EAx
              CvtSI2SS Xmm6, EAx
              DivSD Xmm1, Xmm7
             { D_Left.V := ( Bottom_Left_V - Top_Left.V ) / Dy_Left }
              MovSD Xmm0, Bottom_Left_V
              MovSD D_Left.X, Xmm1
              SubSD Xmm0, Top_Left.V
             { DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) / Dy_Left }
             { DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) / Dy_Left }
             { DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) / Dy_Left }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Left_R
              LEA R9, Bottom_Left_B
              LEA R10, Bottom_Left_G
              CvtSI2SS Xmm1, dword ptr [ R8 ]
              CvtSI2SS Xmm2, dword ptr [ R9 ]
              CvtSI2SS Xmm3, dword ptr [ R10 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Left_R
              CvtSI2SS Xmm2, Bottom_Left_B
              CvtSI2SS Xmm3, Bottom_Left_G
             {$EndIf}
              DivSD Xmm0, Xmm7
              SubSS Xmm1, Top_LeftC.Red
              SubSS Xmm2, Top_LeftC.Blue
              SubSS Xmm3, Top_LeftC.Green
              MovSD D_Left.V, Xmm0
              DivSS Xmm1, Xmm6
              DivSS Xmm2, Xmm6
              DivSS Xmm3, Xmm6
              MovSS DC_Left.Red, Xmm1
              MovSS DC_Left.Blue, Xmm2
              MovSS DC_Left.Green, Xmm3
              @Skip1:
             { Inc( Where_Left ) }
              Inc word ptr Where_Left
              @Skip2:
             { Dec( Dy_Right ) }
              Dec Dy_Right
             { If Dy_Right <= 0 then }
              JNLE @Skip3
             { Dec( Right_Edges ) }
              Dec Right_Edges
             { If Right_Edges > 0 then }
              JLE @Skip3
             { MIndex := Right_Points[ Where_Right ] }
              MovZX RAx, word ptr Where_Right
             { Bottom_Right_R := R_Array[ MIndex ] }
              Mov RCx, R_Array
             { Bottom_Right_B := B_Array[ MIndex ] }
              Mov RDx, B_Array
              MovZX RBx, word ptr Right_Points[ RAx * 2 - 2 ]
             { Bottom_Right_G := G_Array[ MIndex ] }
              Mov RAx, G_Array
              MovZX ECx, byte ptr [ RCx + RBx ]
              MovZX EDx, byte ptr [ RDx + RBx ]
              MovZX EAx, byte ptr [ RAx + RBx ]
              Mov Bottom_Right_R, ECx
              Mov Bottom_Right_B, EDx
              Mov Bottom_Right_G, EAx
             { Bottom_Right_X := X_Array[ MIndex ] }
              Mov R8, X_Array
              ShL RBx, 2
             { Bottom_Right_V := 1.0 / Z_Array[ MIndex ] }
              Mov R9, Z_Array
              Mov EAx, [ R8 + RBx ]
              LEA R9, [ R9 + RBx ]
              Mov Bottom_Right_X, EAx
              CvtSI2SD Xmm1, dword ptr [ R9 ]
              MovSD Xmm0, Hold1
             { Bottom_Right_Y := Y_Array[ MIndex ] }
              Mov RSi, Y_Array
              DivSD Xmm0, Xmm1
              Mov EAx, [ RSi + RBx ]
              MovSD Bottom_Right_V, Xmm0
              Mov Bottom_Right_Y, EAx
             { Dy_Right := Bottom_Right_Y - Top_Right_Y }
              Sub EAx, Top_Right_Y
              Mov Dy_Right, EAx
             { If Dy_Right > 0 then }
              JLE @Skip4
             { D_Right.X := ( Bottom_Right_X - Top_Right.X ) / Dy_Right }
             {$IfDef ErrorOverride}
              Mov R8d, Bottom_Right_X
              CvtSI2SD Xmm1, R8d
             {$Else}
              CvtSI2SD Xmm1, Bottom_Right_X
             {$EndIf}
              SubSD Xmm1, Top_Right.X
              CvtSI2SD Xmm7, EAx
              CvtSI2SS Xmm6, EAx
              DivSD Xmm1, Xmm7
             { D_Right.V := ( Bottom_Right_V - Top_Right.V ) / Dy_Right }
              MovSD Xmm0, Bottom_Right_V
              MovSD D_Right.X, Xmm1
              SubSD Xmm0, Top_Right.V
             { DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) / Dy_Right }
             { DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) / Dy_Right }
             { DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) / Dy_Right }
             {$IfDef ErrorOverride}
              LEA R8, Bottom_Right_R
              LEA R9, Bottom_Right_B
              LEA R10, Bottom_Right_G
              CvtSI2SS Xmm1, dword ptr [ R8 ]
              CvtSI2SS Xmm2, dword ptr [ R9 ]
              CvtSI2SS Xmm3, dword ptr [ R10 ]
             {$Else}
              CvtSI2SS Xmm1, Bottom_Right_R
              CvtSI2SS Xmm2, Bottom_Right_B
              CvtSI2SS Xmm3, Bottom_Right_G
             {$EndIf}
              DivSD Xmm0, Xmm7
              SubSS Xmm1, Top_RightC.Red
              SubSS Xmm2, Top_RightC.Blue
              SubSS Xmm3, Top_RightC.Green
              MovSD D_Right.V, Xmm0
              DivSS Xmm1, Xmm6
              DivSS Xmm2, Xmm6
              DivSS Xmm3, Xmm6
              MovSS DC_Right.Red, Xmm1
              MovSS DC_Right.Blue, Xmm2
              MovSS DC_Right.Green, Xmm3
              @Skip4:
             { Inc( Where_Right ) }
              Inc word ptr Where_Right
              @Skip3:
              FWait
            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'R8', 'R9', 'R10',
                  'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
         {$IfDef Arm}
          Hold1 := 1.0;
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_Right.X < Top_Left.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                       {$IfDef Arm32}
                       {$IfDef VFP}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 (* Check_Z := Trunc( 1.0 / Where_V ) *)
                                  FLdD D1, Hold1
                                  FLdD D2, Where_V
                                  FDivD D0, D1, D2
                                  FtoSID S0, D0
                                  FStS S0, Check_Z
                                End [ 'D0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                                        LdR R1, MOffset
                                        LdR R2, ZBuffer_Pointer
                                        LdR R3, Check_Z
                                        Sub R1, R1, #1
                                        LSL R0, R1, #1
                                        StRH R3, [ R2, R0 ]
                                       (* My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                                        Mov R0, Shift_Amount
                                        Mov R1, Max_Depth
                                        And R2, R1, R3, ASR R0
                                        StR R2, My_Shade
                                       (* Calc_Red := Where_Red shr Shift_Value *)
                                        LdR R1, Where_Red
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Red
                                       (* Calc_Blue := Where_Blue shr Shift_Value *)
                                        LdR R1, Where_Blue
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Blue
                                       (* Calc_Green := Where_Green shr Shift_Value *)
                                        LdR R1, Where_Green
                                        LSR R2, R1, Shift_Value
                                        StR R2, Calc_Green
                                      End [ 'R0', 'R1', 'R2', 'R3' ];
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                          Asm
                           (* Inc( Where_Red, Delta_Red ) *)
                            LdR R0, Delta_Red
                           (* Inc( Where_Blue, Delta_Blue ) *)
                            LdR R1, Delta_Blue
                           (* Inc( Where_Green, Delta_Green ) *)
                            LdR R2, Delta_Green
                            LdR R3, Where_Red
                            LdR R4, Where_Blue
                            LdR R5, Where_Green
                            Add R0, R0, R3
                            Add R1, R1, R4
                            Add R2, R2, R5
                           (* Where_V := Where_V + Delta_V *)
                            FLdD D0, Delta_V
                            StR R0, Where_Red
                            FLdD D1, Where_V
                            StR R1, Where_Blue
                            FAddD D2, D0, D1
                            StR R2, Where_Green
                           (* Inc( Where_X ) *)
                            LdR R3, Where_X
                            FStD D2, Where_V
                           (* Inc( MOffset ) *)
                            LdR R4, MOffset
                           (* Dec( Amount ) *)
                            LdR R5, Amount
                            Add R3, R3, #1
                            Add R4, R4, #1
                            Sub R5, R5, #1
                            StR R3, Where_X
                            StR R4, MOffset
                            StR R5, Amount
                          End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$Else}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$EndIf} {VFP}
                       {$Else}
                       {$IfDef Arm64}
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Asm
                                 (* Check_Z := Trunc( 1.0 / Where_V ) *)
                                  LdR D1, Hold1
                                  LdR D2, Where_V
                                  FDiv D0, D1, D2
                                  FCvTZS W0, D0
                                  StR W0, Check_Z
                                End [ 'X0', 'D1', 'D2' ];
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      Asm
                                       (* ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z ) *)
                                        LdRSW X1, MOffset
                                        LdR X2, ZBuffer_Pointer
                                        LdR W3, Check_Z
                                        Sub X1, X1, #1
                                        LSL X0, X1, #1
                                        StRH W3, [ X2, X0 ]
                                       (* My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth *)
                                        Mov W0, Shift_Amount
                                        Mov W1, Max_Depth
                                        ASR W3, W3, W0
                                        And W2, W1, W3
                                        StR W2, My_Shade
                                       (* Calc_Red := Where_Red shr Shift_Value *)
                                        LdR W1, Where_Red
                                       (* Calc_Blue := Where_Blue shr Shift_Value *)
                                        LdR W2, Where_Blue
                                       (* Calc_Green := Where_Green shr Shift_Value *)
                                        LdR W3, Where_Green
                                        LSR W1, W1, Shift_Value
                                        LSR W2, W2, Shift_Value
                                        LSR W3, W3, Shift_Value
                                        StR W1, Calc_Red
                                        StR W2, Calc_Blue
                                        StR W3, Calc_Green
                                      End [ 'X0', 'X1', 'X2', 'X3' ];
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                          Asm
                           (* Inc( Where_Red, Delta_Red ) *)
                            LdR W0, Delta_Red
                           (* Inc( Where_Blue, Delta_Blue ) *)
                            LdR W1, Delta_Blue
                           (* Inc( Where_Green, Delta_Green ) *)
                            LdR W2, Delta_Green
                            LdR W3, Where_Red
                            LdR W4, Where_Blue
                            LdR W5, Where_Green
                            Add W0, W0, W3
                            Add W1, W1, W4
                            Add W2, W2, W5
                           (* Where_V := Where_V + Delta_V *)
                            LdR D0, Delta_V
                            LdR D1, Where_V
                            StR W0, Where_Red
                            StR W1, Where_Blue
                            FAdd D2, D0, D1
                            StR W2, Where_Green
                           (* Inc( Where_X ) *)
                            LdR W3, Where_X
                            StR D2, Where_V
                           (* Inc( MOffset ) *)
                            LdR W4, MOffset
                           (* Dec( Amount ) *)
                            LdR W5, Amount
                            Add W3, W3, #1
                            Add W4, W4, #1
                            Sub W5, W5, #1
                            StR W3, Where_X
                            StR W4, MOffset
                            StR W5, Amount
                          End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'D0', 'D1', 'D2' ];
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                       {$Else}
                        Unfinished.
                       {$EndIf} {Arm64}
                       {$EndIf} {Arm32}
                      End;
                End;
            Inc( My_Index, Image_Width );
           {$IfDef Arm64}
           {$IfDef Faster}
            Asm
              LdR Q0, Top_Left
              LdR Q1, D_Left
              LdR Q2, Top_Right
              LdR Q3, D_Right
              LdR Q4, Top_LeftC
              LdR Q5, DC_Left
              LdR Q6, Top_RightC
              LdR Q7, DC_Right
             {$IfDef Neon}
              FAdd V0.2D, V0.2D, V1,2D
              FAdd V2.2D, V2.2D, V3.2D
              FAdd V4.4S, V4.4S, V5.4S
              FAdd V6.4S, V6.4S, V7.4S
             {$Else}
              .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1,2D *)
              .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
              .Long 0x4E25D484  (* FAdd V4.4S, V4.4S, V5.4S *)
              .Long 0x4E27D4C6  (* FAdd V6.4S, V6.4S, V7.4S *)
             {$EndIf} (*Neon*)
              StR Q0, Top_Left
              StR Q2, Top_Right
              StR Q4, Top_LeftC
              StR Q6, Top_RightC
            End [ 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7' ];
           {$Else}
            Asm
              LdP D0, D1, Top_Left
              LdP D2, D3, D_Left
              LdP D4, D5, Top_Right
              LdP D6, D7, D_Right
              FAdd D0, D0, D2
              FAdd D1, D1, D3
              FAdd D4, D4, D6
              FAdd D5, D5, D7
              StP D0, D1, Top_Left
              StP D4, D5, Top_Right
            End [ 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Faster}
           {$Else}
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
           {$EndIf} {Arm64}
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$Else}
          Repeat
            If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Image_Height )
              then
                Begin
                  My_X_Left := Trunc( Top_Left.X );
                  My_V_Left := Top_Left.V;
                  My_Red_Left := Abs( Top_LeftC.Red );
                  My_Blue_Left := Abs( Top_LeftC.Blue );
                  My_Green_Left := Abs( Top_LeftC.Green );
                  My_X_Right := Trunc( Top_Right.X );
                  My_V_Right := Top_Right.V;
                  My_Red_Right := Abs( Top_RightC.Red );
                  My_Blue_Right := Abs( Top_RightC.Blue );
                  My_Green_Right := Abs( Top_RightC.Green );
                 { Now draw the scan line }
                  If Top_Right.X < Top_Left.X
                    then
                      Begin
                        TemporaryL := My_X_Left;
                        My_X_Left := My_X_Right;
                        My_X_Right := TemporaryL;
                        TemporaryD := My_V_Left;
                        My_V_Left := My_V_Right;
                        My_V_Right := TemporaryD;
                        TemporaryD := My_Red_Left;
                        My_Red_Left := My_Red_Right;
                        My_Red_Right := TemporaryD;
                        TemporaryD := My_Blue_Left;
                        My_Blue_Left := My_Blue_Right;
                        My_Blue_Right := TemporaryD;
                        TemporaryD := My_Green_Left;
                        My_Green_Left := My_Green_Right;
                        My_Green_Right := TemporaryD;
                      End;
                  Amount := Succ( My_X_Right - My_X_Left );
                  MOffset := My_Index + My_X_Left;
                  Where_X := My_X_Left;
                  Where_V := My_V_Left;
                 { Colors will be fixed point values }
                  Where_Red := Trunc( My_Red_Left * Shift_Control );
                  Where_Blue := Trunc( My_Blue_Left * Shift_Control );
                  Where_Green := Trunc( My_Green_Left * Shift_Control );
                  Delta_V := ( My_V_Right - My_V_Left ) / Amount;
                 { Deltas for colors are fixed point values }
                  Delta_Red := Trunc( ( ( My_Red_Right - My_Red_Left ) / Amount ) * Shift_Control );
                  Delta_Blue := Trunc( ( ( My_Blue_Right - My_Blue_Left ) / Amount ) * Shift_Control );
                  Delta_Green := Trunc( ( ( My_Green_Right - My_Green_Left ) / Amount ) * Shift_Control );
                 {$IfDef Faster}
                  If Where_X < 0
                    then
                      Begin
                        Dec( MOffset, Where_X );
                        Inc( Amount, Where_X );
                        Where_V := Where_V - ( Delta_V * Where_X );
                        Where_Red := Where_Red - ( Delta_Red * Where_X );
                        Where_Blue := Where_Blue - ( Delta_Blue * Where_X );
                        Where_Green := Where_Green - ( Delta_Green * Where_X );
                        Where_X := 0;
                      End;
                 {$EndIf} {Faster}
                  If ( Where_X <= Image_Width ) and ( My_V_Left > 0.0 ) and ( My_V_Right > 0.0 )
                    then
                      Begin
                        Repeat
                          If Where_X > 0
                            then
                              Begin
                                Check_Z := Trunc( 1.0 / Where_V );
                                If ZBuffer_Pointer^[ MOffset ] > Check_Z
                                  then
                                    Begin
                                      ZBuffer_Pointer^[ MOffset ] := ZBuffer_Element( Check_Z );
                                      Calc_Red := Where_Red shr Shift_Value;
                                      Calc_Blue := Where_Blue shr Shift_Value;
                                      Calc_Green := Where_Green shr Shift_Value;
                                      My_Color := Internal_Map_Color( Calc_Red, Calc_Blue, Calc_Green );
                                      My_Shade := ( Check_Z shr Shift_Amount ) and Max_Depth;
                                      Area_Pointer^[ MOffset ] := Color_Table[ My_Color, My_Shade ];
                                    End;
                              End;
                          Inc( Where_X );
                          Inc( Where_Red, Delta_Red );
                          Inc( Where_Blue, Delta_Blue );
                          Inc( Where_Green, Delta_Green );
                          Inc( MOffset );
                          Where_V := Where_V + Delta_V;
                          Dec( Amount );
                        Until ( Amount <= 0 ) or ( Where_X > Image_Width ) or ( MOffset > Array_Max );
                      End;
                End;
            Inc( My_Index, Image_Width );
            Top_Left.X := Top_Left.X + D_Left.X;
            Top_Left.V := Top_Left.V + D_Left.V;
            Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
            Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
            Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
            Top_Right.X := Top_Right.X + D_Right.X;
            Top_Right.V := Top_Right.V + D_Right.V;
            Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
            Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
            Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
            Inc( Top_Left_Y );
            Inc( Top_Right_Y );
            Dec( Dy_Left );
            If Dy_Left <= 0
              then
                Begin
                  Dec( Left_Edges );
                  If Left_Edges > 0
                    then
                      Begin
                        MIndex := Left_Points[ Where_Left ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Left_R := R_Array[ MIndex ];
                        Bottom_Left_B := B_Array[ MIndex ];
                        Bottom_Left_G := G_Array[ MIndex ];
                        Bottom_Left_X := X_Array[ MIndex ];
                        Bottom_Left_Y := Y_Array[ MIndex ];
                        Bottom_Left_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Left := Bottom_Left_Y - Top_Left_Y;
                        If Dy_Left > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Left;
                              D_Left.X := ( Bottom_Left_X - Top_Left.X ) * TemporaryD;
                              D_Left.V := ( Bottom_Left_V - Top_Left.V ) * TemporaryD;
                              DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * TemporaryD;
                              DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * TemporaryD;
                              DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Left );
                      End;
                End;
            Dec( Dy_Right );
            If Dy_Right <= 0
              then
                Begin
                  Dec( Right_Edges );
                  If Right_Edges > 0
                    then
                      Begin
                        MIndex := Right_Points[ Where_Right ];
                       {$IfDef Debug}
                        If MIndex >= Points
                          then
                            Begin
                             {$IfDef Trace}
                              TWriteLn( Trace_File, Title + ': MIndex range check error' );
                             {$EndIf}
                             {$IfDef ErrorDialog}
                              Severe_Error_Dialog( 'PnlClr8.' + Title + ': MIndex range check error', Range_Check_Error );
                             {$EndIf}
                              RunError( Range_Check_Error );
                            End;
                       {$EndIf} {Debug}
                        Bottom_Right_R := R_Array[ MIndex ];
                        Bottom_Right_B := B_Array[ MIndex ];
                        Bottom_Right_G := G_Array[ MIndex ];
                        Bottom_Right_X := X_Array[ MIndex ];
                        Bottom_Right_Y := Y_Array[ MIndex ];
                        Bottom_Right_V := 1.0 / Z_Array[ MIndex ];
                        Dy_Right := Bottom_Right_Y - Top_Right_Y;
                        If Dy_Right > 0
                          then
                            Begin
                              TemporaryD := 1.0 / Dy_Right;
                              D_Right.X := ( Bottom_Right_X - Top_Right.X ) * TemporaryD;
                              D_Right.V := ( Bottom_Right_V - Top_Right.V ) * TemporaryD;
                              DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * TemporaryD;
                              DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * TemporaryD;
                              DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * TemporaryD;
                            End;
                        Inc( Where_Right );
                      End;
                End;
          Until ( Top_Left_Y > Image_Height ) or ( Left_Edges <= 0 ) or ( Right_Edges <= 0 );
         {$EndIf} {Arm}
         {$EndIf} {AMD64}
         {$EndIf} {Intel16}
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
       {$IfNDef MSDOS}
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception occured!' );
         {$IfDef Linux}
          WriteLn( Title + ': Exception occured!', #13 );
         {$EndIf} {Lnx}
         {$EndIf} {Trace}
        End;
       {$EndIf} {MSDOS}
        My_Result := Palette_Release;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Palette_Release error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Palette_Release error', My_Result );
             {$EndIf}
            End;
        My_Result := Color_Semaphore.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PnlClr8.' + Title + ': Color_Semaphore.Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.

***************************************)

  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'PnlClr8.Txt', 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PnlClr8 initialized' );
   {$EndIf}
  End.


