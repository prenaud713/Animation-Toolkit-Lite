(*****************************************************************************

  Threaded Panel Texture True Color
    Unit version 2.30

  This unit holds special routines designed to rapidly draw perspective
    corrected 3d-panels on Z_buffered image planes using multiple threads.

  Purpose:
    3d graphics require very fast rendering routines to quickly produce
    images.  This unit attempts to render the given 3d panels as quickly as
    possible while still maintaining accuracy and versitility.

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
    Uses perspective correction for the best compromise of imaging accuracy
      versus speed.
    Depth shading and light-source shading supported.
    Full support for transparency in texture maps.

  Limitations:
    As of version 3.2.2, the Free Pascal compiler for the 64-bit version of
      Arm doesn't support Neon instructions so a workaround is used.

  Versions:
    1.00 - original version derived from Panel Texture True Color unit.
    1.01 - Updated code for tracing.
    2.00 - Updated code for consolidating two units into one to eliminate
           redundant code and improve performance.
    2.01 - Added additional code & code size reduction.
    2.10 - Updated code to work with faster PnlCoreT unit.
    2.20 - Updated code for revised PnlCoreT unit.
    2.21 - Minor tweaks to improve performance.
    2.22 - Updated code to use TCore unit.
    2.23 - Updated unit to allow direct use of quick sorting.
    2.24 - Minor changes to increase speed.
    2.25 - Tweaks for faster assembler code.
    2.26 - Added Arm 32-bit assembler code.
    2.27 - Altered code to emphasize the different sorting methods available.
    2.28 - Added Arm 64-bit assembler code.
    2.29 - Optimized AMD 64-bit assembler code.
    2.30 - Optimized Arm 64-bit assembler with neon code.

  Warnings:
    Be sure to deactivate multiple threads when single stepping through code.

  Authors:
    Paul Renaud - 2016-2025, 1999-2003.

  Dedication:
    In the memory of St Anthony.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 3.2.2+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit TPnlTxtT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      ColorBse,
      ImgBaseT,
      ImgCoreT,
      PnlCoreT,
      PnlSort;

    Type
     { Defines the panel texture object type }
      Texture_Panel_Type = Object( Panel_Core_Type )
                             Function ColorPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                  Points: ShortInt; Color: Image_Element ): LongInt;
                             Function ColorPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                       Points: ShortInt; Color, Background: Image_Element ): LongInt;
                             Function GouraudPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                    Var S_Array: Pass_Byte_Type; Points: ShortInt;
                                                    Color: Image_Element ): LongInt;
                             Function GouraudPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                         Var S_Array: Pass_Byte_Type; Points: ShortInt;
                                                         Color, Background: Image_Element ): LongInt;
                             Function GouraudColorPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                         Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                         Points: ShortInt ): LongInt;
                             Function GouraudColorPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type;
                                                              Var Z_Array: Pass_Real_Type;
                                                              Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                              Points: ShortInt; Background: Image_Element ): LongInt;
                             Function FullGouraudPanel( Var X_Array, Y_Array, C_Array: Pass_Integer_Type;
                                                        Var Z_Array: Pass_Real_Type; Points: ShortInt ): LongInt;
                             Function FullGouraudPanelDepth( Var X_Array, Y_Array, C_Array: Pass_Integer_Type;
                                                             Var Z_Array: Pass_Real_Type; Points: ShortInt;
                                                             Background: Image_Element ): LongInt;
                             Function TexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                    Var Z_Array: Pass_Real_Type; Points: ShortInt;
                                                    Texture: Image_Type ): LongInt;
                             Function TexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                         Var Z_Array: Pass_Real_Type; Points: ShortInt;
                                                         Texture: Image_Type; Background: Image_Element ): LongInt;
                             Function ShadedTexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                          Var Z_Array: Pass_Real_Type; Var S_Array: Pass_Byte_Type;
                                                          Points: ShortInt; Texture: Image_Type ): LongInt;
                             Function ShadedTexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                               Var Z_Array: Pass_Real_Type; Var S_Array: Pass_Byte_Type;
                                                               Points: ShortInt; Texture: Image_Type;
                                                               Background: Image_Element ): LongInt;
                             Function ColoredTexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                           Var Z_Array: Pass_Real_Type; Var R_Array, B_Array,
                                                           G_Array: Pass_Byte_Type; Points: ShortInt;
                                                           Texture: Image_Type ): LongInt;
                             Function ColoredTexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                                Var Z_Array: Pass_Real_Type; Var R_Array, B_Array,
                                                                G_Array: Pass_Byte_Type; Points: ShortInt;
                                                                Texture: Image_Type; Background: Image_Element ): LongInt;
                           Private
                             Procedure Draw_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                         Const Z_Array: Pass_Real_Type;
                                                         Points: ShortInt; Color: Image_Element );
                             Procedure Draw_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                               Const Z_Array: Pass_Real_Type; Points: ShortInt;
                                                               Color, Far_Color: Image_Element );
                             Procedure Draw_Gouraud_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                           Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type;
                                                           Points: ShortInt; Color: Image_Element );
                             Procedure Draw_Gouraud_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                 Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type;
                                                                 Points: ShortInt; Color, Far_Color: Image_Element );
                             Procedure Draw_Gouraud_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                 Const Z_Array: Pass_Real_Type; Const R_Array, B_Array,
                                                                 G_Array: Pass_Byte_Type; Points: ShortInt );
                             Procedure Draw_Gouraud_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                       Const Z_Array: Pass_Real_Type; Const R_Array, B_Array,
                                                                       G_Array: Pass_Byte_Type; Points: ShortInt;
                                                                       Far_Color: Image_Element );
                             Procedure Draw_Gouraud_Full_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                      Const Z_Array: Pass_Real_Type;
                                                                      Const Color_Array: Pass_Integer_Type;
                                                                      Points: ShortInt );
                             Procedure Draw_Gouraud_Full_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                            Const Z_Array: Pass_Real_Type;
                                                                            Const Color_Array: Pass_Integer_Type;
                                                                            Points: ShortInt; Far_Color: Image_Element );
                             Function  Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                    Points, Line, Line_Total: LongInt; Color: Image_Element ): LongInt;
                             Function  Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                          Const Z_Array: Pass_Real_Type; Points, Line,
                                                          Line_Total: LongInt; Color, Far_Color: Image_Element ): LongInt;
                             Function  Gouraud_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                      Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type; Points,
                                                      Line, Line_Total: LongInt; Color: Image_Element ): LongInt;
                             Function  Gouraud_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                            Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type;
                                                            Points, Line, Line_Total: LongInt;
                                                            Color, Far_Color: Image_Element ): LongInt;
                             Function  Gouraud_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                            Const Z_Array: Pass_Real_Type;
                                                            Const R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                            Points, Line, Line_Total: LongInt ): LongInt;
                             Function  Gouraud_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                  Const Z_Array: Pass_Real_Type; Const R_Array, B_Array,
                                                                  G_Array: Pass_Byte_Type; Points, Line, Line_Total: LongInt;
                                                                  Far_Color: Image_Element ): LongInt;
                             Function  Gouraud_Full_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                 Const Z_Array: Pass_Real_Type;
                                                                 Const Color_Array: Pass_Integer_Type;
                                                                 Points, Line, Line_Total: LongInt ): LongInt;
                             Function  Gouraud_Full_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                       Const Z_Array: Pass_Real_Type;
                                                                       Const Color_Array: Pass_Integer_Type;
                                                                       Points, Line, Line_Total: LongInt;
                                                                       Far_Color: Image_Element ): LongInt;
                             Procedure Draw_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                           Const Z_Array: Pass_Real_Type; Var I_Array,
                                                           J_Array: Pass_Integer_Type; Points: ShortInt );
                             Procedure Draw_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                 Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                 Var I_Array, J_Array: Pass_Integer_Type; Points: ShortInt;
                                                                 Far_Color: Image_Element );
                             Procedure Draw_Shaded_Texture_Panel( Texture: Image_Type; Const X_Array,
                                                                  Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                  Var I_Array, J_Array: Pass_Integer_Type;
                                                                  Const S_Array: Pass_Byte_Type; Points: ShortInt );
                             Procedure Draw_Shaded_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                        Y_Array: Pass_Integer_Type;
                                                                        Const Z_Array: Pass_Real_Type;
                                                                        Var I_Array, J_Array: Pass_Integer_Type;
                                                                        Const S_Array: Pass_Byte_Type;
                                                                        Points: ShortInt; Far_Color: Image_Element );
                             Procedure Draw_Colored_Texture_Panel( Texture: Image_Type; Const X_Array,
                                                                   Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                   Var I_Array, J_Array: Pass_Integer_Type; Const R_Array,
                                                                   B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );
                             Procedure Draw_Colored_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                         Y_Array: Pass_Integer_Type;
                                                                         Const Z_Array: Pass_Real_Type; Var I_Array,
                                                                         J_Array: Pass_Integer_Type; Const R_Array, B_Array,
                                                                         G_Array: Pass_Byte_Type; Points: ShortInt;
                                                                         Far_Color: Image_Element );
                             Function  Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                      Const Z_Array: Pass_Real_Type; Var I_Array, J_Array: Pass_Integer_Type;
                                                      Points: ShortInt; Line, Line_Total: Word ): LongInt;
                             Function  Texture_Panel_Depth( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                            Const Z_Array: Pass_Real_Type; Var I_Array,
                                                            J_Array: Pass_Integer_Type; Points: ShortInt;
                                                            Line, Line_Total: Word; Far_Color: Image_Element ): LongInt;
                             Function  Shaded_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                             Const Z_Array: Pass_Real_Type; Var I_Array,
                                                             J_Array: Pass_Integer_Type; Const S_Array: Pass_Byte_Type;
                                                            Points: ShortInt; Line, Line_Total: Word ): LongInt;
                             Function  Shaded_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                   Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                   Var I_Array, J_Array: Pass_Integer_Type;
                                                                   Const S_Array: Pass_Byte_Type; Points: ShortInt; Line,
                                                                   Line_Total: Word; Far_Color: Image_Element ): LongInt;
                             Function  Colored_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                              Const Z_Array: Pass_Real_Type; Var I_Array,
                                                              J_Array: Pass_Integer_Type; Const R_Array, B_Array,
                                                              G_Array: Pass_Byte_Type; Points: ShortInt; Line,
                                                              Line_Total: Word ): LongInt;
                             Function  Colored_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                    Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                    Var I_Array, J_Array: Pass_Integer_Type; Const R_Array,
                                                                    B_Array, G_Array: Pass_Byte_Type; Points: ShortInt; Line,
                                                                    Line_Total: Word; Far_Color: Image_Element ): LongInt;
                           End;

     { Defines a pointer ot the texture panel }
      Texture_Panel_Pointer_Type = ^Texture_Panel_Type;

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates faster assembler code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Used for generating additional tracing information. }
    {$UnDef Trace}
    {$Define noTrace}

   { This generates additional debugging code }
    {$UnDef Debug}
    {$Define Debug}

   { This switch uses the quick sorting method for sorting }
    {$UnDef Quick}
    {$Define noQuick}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

   { This switch generates faster Arm64 assembler code }
    {$UnDef Faster}
    {$Define noFaster}  { not entirely working due to variable range issues }

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ImagesT,
      ImgSprtT,
      MemLock,
      MiscBase,
      PnlCore,
      Semaphor,
      ShadesT,
      TCore,
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ThrdMng;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Type
     { This defines a structure to hold panel limits }
      Panel_Array6 = Array[ 1 .. 6 ] of Byte;
      Panel_Array8 = Array[ 1 .. 8 ] of Byte;

    Const
     { If true, this constant limits the threads to a single one }
      Single_Thread = False;

     { These define the optimal size values for various panel types
        as determined for multi-threaded rendered panels.

       To calibrate, start off with low value in height and width,
        then increase them until you get best results, }
      cPanel_Height_Limit: Panel_Array8 =
       {$IfDef Intel32}
        ( 50, 30, 55, 50, 50, 55, 50, 50 );
       {$Else}
       {$IfDef AMD64}
        ( 50, 40, 40, 40, 45, 40, 40, 40 );
       {$Else}
        ( 10, 10, 10, 10, 10, 10, 10, 10 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
      cPanel_Width_Limit: Panel_Array8 =
       {$IfDef Intel32}
        ( 60, 60, 65, 65, 60, 60, 50, 50 );
       {$Else}
       {$IfDef AMD64}
        ( 25, 25, 20, 20, 25, 25, 25, 25 );
       {$Else}
        ( 10, 10, 10, 10, 10, 10, 10, 10 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}

      tPanel_Height_Limit: Panel_Array6 =
       {$IfDef Intel32}
        ( 20, 20, 25, 30, 25, 25 );
       {$Else}
       {$IfDef AMD64}
        ( 35, 25, 30, 30, 30, 30 );
       {$Else}
        ( 10, 10, 10, 10, 10, 10 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
      tPanel_Width_Limit: Panel_Array6 =
       {$IfDef Intel32}
        ( 75, 75, 55, 55, 65, 65 );
       {$Else}
       {$IfDef AMD64}
        ( 10, 15, 10, 15, 20, 10 );
       {$Else}
        ( 10, 10, 10, 10, 10, 10 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}

     { Used for testing values }
      Million = 1000000;

     { Defines the maximum threads to allow }
      Maximum_Threads = 8;

     { Defines the size of the thread stacks }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 65000;
     {$EndIf}

     { Identifier used for checking structure integrity }
      Identifier = 31415926;

    Type
     { Defines an array of threads }
      Threads_Array_Type = Array[ 1 .. Maximum_Threads ] of Thread_Manager_Pointer_Type;

     { Defines the block to pass to the threads }
      Thread_Information_Block = Record
                                   Panel,
                                   My_Texture: Texture_Panel_Pointer_Type;
                                   My_X_Array,
                                   My_Y_Array,
                                   My_I_Array,
                                   My_J_Array: Pass_Integer_Type;
                                   My_Z_Array: Pass_Real_Type;
                                   Identity: LongInt;
                                   FarColor,
                                   DrawColor: Image_Element;
                                   Do_Line,
                                   Total_Lines: Word;
                                   Number_Points: ShortInt;
                                   Case Boolean of
                                     True:(
                                       My_R_Array,
                                       My_B_Array,
                                       My_G_Array: Pass_Byte_Type );
                                     False:(
                                       My_Color_Array: Pass_Integer_Type );
                                 End;

     { Defines a pointer to the thread block }
      Thread_Information_Pointer = ^Thread_Information_Block;

     { Defines a pointer to the block }
      Block_Pointer_Type = ^Block_Type;

     { Defines a block used for managing threads }
      Block_Type = Record
                     Data: Array[ 1 .. Maximum_Threads ] of Thread_Information_Block;
                     Next: Block_Pointer_Type;
                   End;

     { Defines an array of words - DO NOT CHANGE! }
      Word_Array = packed Array[ 1 .. Max_Points ] of Word;

     { Defines a working structure }
      Edges_Type = Record
                     Points: Word_Array;
                     Edges,
                     Where: Integer;
                   End;

     { Used to access the color array internally - DO NOT CHANGE! }
      Colors_Array = packed Array[ 0 .. Max_Points ] of Image_Element;

     { Defines the real type to use internally }
      Precision_Type = Single;

    Var
     { Holds the old exit procedure }
      Exit_Procedure: Pointer;

     { Holds the unit semaphore }
      Unit_Semaphore: Semaphore_Type;

     { Holds the recycling bin }
      Recycle_Bin: Block_Pointer_Type;

     {$IfDef Trace}
     { Defines the trace file if necessary }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Allocate block.

    this function allocates a block for
    thread use.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Allocate_Block( Var Block: Block_Pointer_Type ): LongInt;
      Const
        Title = 'Allocate_Block';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Allocate_Block := 0;
       { Lock the unit semaphore for the recycle list }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Allocate_Block := My_Result;
              Block := Nil;
              Exit;
            End;
       { Check the recycle bin }
        If Recycle_Bin = Nil
          then
            Begin
             { No block in bin, allocate a new one off the heap }
              Memory_Lock;
              New( Block );
              Memory_Unlock;
            End
          else
            Begin
             { Take block off the top of the bin }
              Block := Recycle_Bin;
              Recycle_Bin := Block^.Next;
            End;
       { Initialize the next link }
        Block^.Next := Nil;
       { Release the unit semaphore for the recycle list }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Allocate_Block := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Deallocate Block.

    This function disposes of a block to
    the recycle bin.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Deallocate_Block( Var Block: Block_Pointer_Type ): LongInt;
      Const
        Title = 'Deallocate_Block';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the default return code }
        Deallocate_Block := 0;
       { Make sure the block is valid }
        If Block <> Nil
          then
            Begin
             { Lock the unit semaphore for the recycle bin }
              My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                    Deallocate_Block := My_Result;
                    Exit;
                  End;
             { Put the block on top of the recycle bin }
              Block^.Next := Recycle_Bin;
              Recycle_Bin := Block;
             { Release the unit semaphore }
              My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Release_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Release_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                    Deallocate_Block := My_Result;
                  End;
              Block := Nil;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Color Panel Thread.

    This thread draws the color panel on
    the image.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Color_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Color_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Color_Panel_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Color_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result := Panel^.Color_Panel( My_X_Array, My_Y_Array, My_Z_Array,
                                               Number_Points, Do_Line, Total_Lines, DrawColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set the result }
        Color_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Color Panel Depth Thread.

    This thread draws the color panel
    with depth on the image.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Color_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Color_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Color_Panel_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Color_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Color_Panel_Depth( My_X_Array, My_Y_Array, My_Z_Array, Number_Points,
                                                     Do_Line, Total_Lines, DrawColor, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set the result }
        Color_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud Panel Thread.

    This thread draws the shaded color
    gouraud panel on the image.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Gouraud_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Panel_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Panel( My_X_Array, My_Y_Array, My_Z_Array, My_R_Array,
                                                 Number_Points, Do_Line, Total_Lines, DrawColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return value }
        Gouraud_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud Panel depth Thread.

    This thread draws the shaded color
    gouraud panel with depth on the
    image.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Gouraud_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Panel_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Panel_Depth( My_X_Array, My_Y_Array, My_Z_Array, My_R_Array,
                                                       Number_Points, Do_Line, Total_Lines, DrawColor, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set return code }
        Gouraud_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud Color Panel Thread.

    This thread draws the color gouraud
    panel on the image.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Gouraud_Color_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Color_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Color_Panel_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Color_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Color_Panel( My_X_Array, My_Y_Array, My_Z_Array, My_R_Array, My_B_Array,
                                                       My_G_Array, Number_Points, Do_Line, Total_Lines );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set return code }
        Gouraud_Color_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud Color Panel Thread.

    This thread draws the color gouraud
    panel with depth shading on the
    image.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Gouraud_Color_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Color_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Color_Panel_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Color_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Color_Panel_Depth( My_X_Array, My_Y_Array, My_Z_Array, My_R_Array, My_B_Array,
                                                             My_G_Array, Number_Points, Do_Line, Total_Lines, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set return code }
        Gouraud_Color_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Gouraud Full Color Panel Thread.

    This thread draws the full color gouraud panel
    on the image.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Gouraud_Full_Color_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Full_Color_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Full_Color_Panel_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Full_Color_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Full_Color_Panel( My_X_Array, My_Y_Array, My_Z_Array, My_Color_Array,
                                                            Number_Points, Do_Line, Total_Lines );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Gouraud_Full_Color_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Gouraud Full Color Panel Depth Thread.

    This thread draws the full color gouraud panel
    with depth shading on the image.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Gouraud_Full_Color_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Gouraud_Full_Color_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for parameter }
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, No parameters!' );
             {$EndIf}
              Gouraud_Full_Color_Panel_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        With Data^ do
          Begin
           { Check for valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid parameters!' );
                 {$EndIf}
                  Gouraud_Full_Color_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel line }
              My_Result := Panel^.Gouraud_Full_Color_Panel_Depth( My_X_Array, My_Y_Array, My_Z_Array, My_Color_Array,
                                                                  Number_Points, Do_Line, Total_Lines, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured', My_Result );
             {$EndIf}
            End;
          End;
       { Set return code }
        Gouraud_Full_Color_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Texture panel thread.

    This function draws the perspective
    corrected textured panel on the base
    image. It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Texture_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Texture_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Texture_Panel_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Texture_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Texture_Panel( My_Texture^, My_X_Array, My_Y_Array, My_Z_Array, My_I_Array,
                                                  My_J_Array, Number_Points, Do_Line, Total_Lines );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Texture_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Texture panel depth thread.

    This function draws the perspective
    corrected textured panel with depth
    shading on the base image. It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Texture_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Texture_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Texture_Panel_Depth_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Texture_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Texture_Panel_Depth( My_Texture^, My_X_Array, My_Y_Array, My_Z_Array, My_I_Array,
                                                        My_J_Array, Number_Points, Do_Line, Total_Lines, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Texture_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Shaded texture panel thread.

    This function draws the shaded
    perspective corrected textured panel
    on the base image. It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function Shaded_Texture_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Shaded_Texture_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Shaded_Texture_Panel_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Shaded_Texture_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Shaded_Texture_Panel( My_Texture^, My_X_Array, My_Y_Array, My_Z_Array, My_I_Array,
                                                         My_J_Array, My_R_Array, Number_Points, Do_Line, Total_Lines );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Shaded_Texture_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Shaded texture panel depth thread.

    This function draws the shaded perspective
    corrected textured panel with depth shading on
    the base image. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Shaded_Texture_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Shaded_Texture_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Shaded_Texture_Panel_Depth_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Shaded_Texture_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Shaded_Texture_Panel_Depth( My_Texture^, My_X_Array, My_Y_Array,
                                                               My_Z_Array, My_I_Array, My_J_Array, My_R_Array,
                                                               Number_Points, Do_Line, Total_Lines, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Shaded_Texture_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Colored texture panel thread.

    This function draws the colored perspective
    corrected textured panel on the base image. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Colored_Texture_Panel_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Colored_Texture_Panel_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Colored_Texture_Panel_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Colored_Texture_Panel_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Colored_Texture_Panel( My_Texture^, My_X_Array, My_Y_Array, My_Z_Array,
                                                          My_I_Array, My_J_Array, My_R_Array, My_B_Array,
                                                          My_G_Array, Number_Points, Do_Line, Total_Lines );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Colored_Texture_Panel_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Colored texture panel depth thread.

    This function draws the colored perspective
    corrected textured panel with depth shading on
    the base image. It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Colored_Texture_Panel_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Colored_Texture_Panel_Depth_Thread';
      Var
        Data: Thread_Information_Pointer absolute P;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for a parameter }
        If Data = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, no parameters!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': No parameters!', Invalid_Parameter );
             {$EndIf}
              Colored_Texture_Panel_Depth_Thread := Invalid_Parameter;
              Exit;
            End;
        With Data^ do
          Begin
           { Verify valid parameter }
            If ( Identity <> Identifier ) or ( Panel = Nil ) or ( My_Texture = Nil )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid parameter!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Invalid parameter!', Invalid_Structure );
                 {$EndIf}
                  Colored_Texture_Panel_Depth_Thread := Invalid_Structure;
                  Exit;
                End;
            Try
             { Draw the panel }
              My_Result :=  Panel^.Colored_Texture_Panel_Depth( My_Texture^, My_X_Array, My_Y_Array, My_Z_Array, My_I_Array,
                                                                My_J_Array, My_R_Array, My_B_Array, My_G_Array,
                                                                Number_Points, Do_Line, Total_Lines, FarColor );
            Except
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Exception Occured!' );
             {$EndIf}
              My_Result := Exception_Occured;
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', My_Result );
             {$EndIf}
            End;
          End;
       { Set the return code }
        Colored_Texture_Panel_Depth_Thread := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIF}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Start thread array.

    This function sets up several
    threads for use.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Start_Thread_Array( Var Threads: Threads_Array_Type; Number: Word ): LongInt;
      Const
        Title = 'Start_Thread_Array';
      Var
        My_Result: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Start_Thread_Array := 0;
       { Adjust parameters }
        If Number > Maximum_Threads
          then
            Number := Maximum_Threads;
       { For each thread... }
        For Indexer := 1 to Number do
          Begin
           { Start the threads }
            My_Result := Thread_Creation( Threads[ Indexer ], Thread_Stack_Size );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                 {$EndIf}
                  Start_Thread_Array := My_Result;
                  Exit;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Finish thread array.

    This function waits for the threads
    to be complete before shutting them
    down. It returns zero if successful,
    otherwise an error code.

***************************************)

    Function Finish_Thread_Array( Var Threads: Threads_Array_Type; Number: Word ): LongInt;
      Const
        Title = 'Finish_Thread_Array';
      Var
        My_Result: LongInt;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Finish_Thread_Array := 0;
       { Adjust parameters }
        If Number > Maximum_Threads
          then
            Number := Maximum_Threads;
       { For each thread... }
        For Indexer := 1 to Number do
          Begin
           { Dispose of the threads }
            My_Result := Thread_Destruction( Threads[ Indexer ] );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                 {$EndIf}
                  Finish_Thread_Array := My_Result;
                  Exit;
                End;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Clamp Points.

    This procedure clamps the values of
    the arrays to the width and height.

***************************************)

    Procedure Clamp_Points( Var I_Array, J_Array: Pass_Integer_Type; Points, Width, Height: Word );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Var
        I,
        J,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Clamp_Points starting' );
       {$EndIf}
        For Indexer := 0 to Pred( Points ) do
          Begin
            I := I_Array[ Indexer ];
            If I >= Width
              then
                I_Array[ Indexer ] := Pred( Width )
              else
                If I < 0
                  then
                    I_Array[ Indexer ] := 0;
            J := J_Array[ Indexer ];
            If J >= Height
              then
                J_Array[ Indexer ] := Pred( Height )
              else
                If J < 0
                  then
                    J_Array[ Indexer ] := 0;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Clamp_Points finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}


(***************************************

  Procedure:  Determine Sides.

    This routine goes through the sorted
    list and determines which side each
    point is from top to bottom.

***************************************)

    Procedure Determine_Sides( Var Left, Right: Edges_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                               Points, BIndex, TIndex, Top_Left_X, Top_Left_Y, Top_Right_X, Top_Right_Y,
                               Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y: LongInt );
      Var
        X,
        Y,
        Indexer: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Determine_Sides starting' );
       {$EndIf}
        Left.Edges := 1;
        Left.Where := 1;
        Right.Edges := 1;
        Right.Where := 1;
        For Indexer := TIndex to BIndex do
          Begin
            X := X_Array[ Indexer ];
            Y := Y_Array[ Indexer ];
            If Calculate_Area( Bottom_Left_X, Bottom_Left_Y, Top_Left_X, Top_Left_Y, X, Y ) > 0
              then
                Begin
                  Left.Points[ Left.Edges ] := Indexer;
                  Inc( Left.Edges );
                End
              else
                If Calculate_Area( Bottom_Right_X, Bottom_Right_Y, Top_Right_X , Top_Right_Y, X, Y ) < 0
                  then
                    Begin
                      Right.Points[ Right.Edges ] := Indexer;
                      Inc( Right.Edges );
                    End;
          End;
        Left.Points[ Left.Edges ] := Pred( Points );
        Right.Points[ Right.Edges ] := Pred( Points );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Determine_Sides finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Texture Panel Type - Color panel.

    This function draws a perspective corrected
    color panel on the image surface.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                             Points, Line, Line_Total: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Color_Panel';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        Value,
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Color_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Inc( Right.Where );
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
        D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) / Dy_Left;
        D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) / Dy_Left;
        D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) / Dy_Right;
        D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) / Dy_Right;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.Color := Color;
        Data.ZBuffer := ZBuffer;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Draw_Color_Line( Data );
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Begin
                            Value := 1.0 / Dy_Left;
                            D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
                            D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
                          End;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Begin
                            Value := 1.0 / Dy_Right;
                            D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
                            D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
                          End;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Texture Panel Type - Color panel depth.

    This function draws a perspective corrected
    color panel with depth on the image surface.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function Texture_Panel_Type.Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                   Const Z_Array: Pass_Real_Type; Points, Line,
                                                   Line_Total: LongInt; Color, Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Color_Panel_Depth';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Color_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Color := Color;
        Data.Far_Color := Far_Color;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Draw_Color_Line_Depth( Data );
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Texture Panel Type - Gouraud panel.

    This function draws a gouraud color panel on
    the image surface.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.Gouraud_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                               Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type;
                                               Points, Line, Line_Total: LongInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Panel';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        Ds_Left,
        Ds_Right,
        Top_Left_S,
        Top_Right_S: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_S,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * Value;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * Value;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Gouraud_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        Top_Left_S := S_Array[ 0 ];
        Top_Right_S := Top_Left_S;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_S := S_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_Left_Y := Y_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ),Top_Left_Y, Trunc( Data.Our_Right.X ), Top_Right_Y,
                         Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Left_S := S_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Right_S := S_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Color := Color;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
                Data.My_S_Left := Abs( Top_Left_S );
                Data.My_S_Right := Abs( Top_Right_S );
                Draw_Gouraud_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Top_Left_S := Top_Left_S + Ds_Left }
            MovSS Xmm0, Top_Left_S
           { Top_Right_S := Top_Right_S + Ds_Right }
            MovSS Xmm1, Top_Right_S
            AddSS Xmm0,  Ds_Left
            AddSS Xmm1, Ds_Right
            MovSS Top_Left_S, Xmm0
            MovSS Top_Right_S, Xmm1
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_Left_S := Top_Left_S + Ds_Left }
            FLd Ds_Left
            FAdd Top_Left_S
            FStP Top_Left_S
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_Right_S := Top_Right_S + Ds_Right }
            FLd Ds_Right
            FAdd Top_Right_S
            FStP Top_Right_S
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            FLdS S1, Ds_Left
            FLdS S0, Top_Left_S
            FAddS S0, S0, S1
            FStS S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            FLdS S1, Ds_Right
            FLdS S0, Top_Right_S
            FAddS S0, S0, S1
            FStS S0, Top_Right_S
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'S0', 'S1' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3', 'S0', 'S1', 'S2', 'S3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Left_S := S_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Right_S := S_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture Panel Type - Gouraud shaded panel with depth.

    This function draws a gouraud color panel with depth on
    the image surface.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Gouraud_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                     Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type; Points,
                                                     Line, Line_Total: LongInt; Color, Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Panel_Depth';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        Ds_Left,
        Ds_Right,
        Top_Left_S,
        Top_Right_S: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Left_S,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * Value;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * Value;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Gouraud_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        Top_Left_S := S_Array[ 0 ];
        Top_Right_S := Top_Left_S;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_S := S_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_Left_Y := Y_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ), Top_Right_Y,
                         Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Left_S := S_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Right_S := S_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Color := Color;
        Data.Far_Color := Far_Color;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
                Data.My_S_Left := Abs( Top_Left_S );
                Data.My_S_Right := Abs( Top_Right_S );
                Draw_Gouraud_Line_Depth( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Top_Left_S := Top_Left_S + Ds_Left }
            MovSS Xmm0, Top_Left_S
           { Top_Right_S := Top_Right_S + Ds_Right }
            MovSS Xmm1, Top_Right_S
            AddSS Xmm0, Ds_Left
            AddSS Xmm1, Ds_Right
            MovSS Top_Left_S, Xmm0
            MovSS Top_Right_S, Xmm1
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_Left_S := Top_Left_S + Ds_Left }
            FLd Ds_Left
            FAdd Top_Left_S
            FStP Top_Left_S
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_Right_S := Top_Right_S + Ds_Right }
            FLd Ds_Right
            FAdd Top_Right_S
            FStP Top_Right_S
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            FLdS S1, Ds_Left
            FLdS S0, Top_Left_S
            FAddS S0, S0, S1
            FStS S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            FLdS S1, Ds_Right
            FLdS S0, Top_Right_S
            FAddS S0, S0, S1
            FStS S0, Top_Right_S
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'S0', 'S1' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S1, Ds_Left
            LdR S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Ds_Right
            LdR S3, Top_Right_S
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3', 'S0', 'S1', 'S2', 'S3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S1, Ds_Left
            LdR S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Ds_Right
            LdR S3, Top_Right_S
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Left_S := S_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Right_S := S_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture Panel Type - Internal draw gouraud colored panel.

    This function draws a gouraud color panel on the image
    surface.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.Gouraud_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                     Const R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                     Points, Line, Line_Total: LongInt ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Color_Panel';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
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
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Gouraud_Color_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Initialize variables }
        DC_Left.Alpha := Float_Zero;
        DC_Right.Alpha := Float_Zero;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        Top_LeftC.Red := R_Array[ 0 ];
        Top_LeftC.Blue := B_Array[ 0 ];
        Top_LeftC.Green := G_Array[ 0 ];
        Top_LeftC.Alpha := Float_Zero;
        Top_RightC := Top_LeftC;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_RightC.Red := R_Array[ TIndex ];
                  Top_RightC.Blue := B_Array[ TIndex ];
                  Top_RightC.Green := G_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_LeftC.Red := R_Array[ TIndex ];
                      Top_LeftC.Blue := B_Array[ TIndex ];
                      Top_LeftC.Green := G_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_Right_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Left_R := R_Array[ Indexer ];
              Bottom_Left_B := B_Array[ Indexer ];
              Bottom_Left_G := G_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Right_R := R_Array[ Indexer ];
              Bottom_Right_B := B_Array[ Indexer ];
              Bottom_Right_G := G_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Intialize values }
        Data.My_Left_Color.Alpha := 0;
        Data.My_Right_Color.Alpha := 0;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  MovUPS Xmm0, Top_LeftC
                  MovUPS Xmm1, Top_RightC
                  CvtTPS2DQ Xmm2, Xmm0
                  CvtTPS2DQ Xmm3, Xmm1
                  PAbsD Xmm0, Xmm2
                  PAbsD Xmm1, Xmm3
                  MovDQU Data.My_Left_Color, Xmm0
                  MovDQU Data.My_Right_Color, Xmm1
                End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$Else}
                Asm
                  FInit
                 { Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) }
                  FLd Top_LeftC.Red
                  FAbs
                  FIStP Data.My_Left_Color.Red
                 { Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) }
                  Fld Top_LeftC.Blue
                  FAbs
                  FIStP Data.My_Left_Color.Blue
                 { Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) }
                  Fld Top_LeftC.Green
                  FAbs
                  FIStP Data.My_Left_Color.Green
                 { Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) }
                  Fld Top_RightC.Red
                  FAbs
                  FIStP Data.My_Right_Color.Red
                 { Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) }
                  Fld Top_RightC.Blue
                  FAbs
                  FIStP Data.My_Right_Color.Blue
                 { Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) }
                  Fld Top_RightC.Green
                  FAbs
                  FIStP Data.My_Right_Color.Green
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfDef VFP}
                Asm
                 (* Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) *)
                  FLdS S2, Top_LeftC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FStS S0, Data.My_Left_Color.Red
                  FStS S1, Data.My_Left_Color.Blue
                  FStS S2, Data.My_Left_Color.Green
                 (* Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) *)
                  FLdS S2, Top_RightC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FStS S0, Data.My_Right_Color.Red
                  FStS S1, Data.My_Right_Color.Blue
                  FStS S2, Data.My_Right_Color.Green
                End [ 'S0', 'S1', 'S2' ];
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-e ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                  FCvTZU V0.4S, V0.4S
                  FCvTZU V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S,V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S,V1.4S *)
                  .Long 0x6EA1B800  (* FCvTZU V0.4S,V0.4S *)
                  .Long 0x6EA1B821  (* FCvTZU V1.4S,V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_Left_Color
                  StR Q1, Data.My_Right_Color
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S3, Top_RightC.Red
                  LdR S4, Top_RightC.Blue
                  LdR S5, Top_RightC.Green
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S3, S3
                  FAbs S4, S4
                  FAbs S5, S5
                  FCvTZU W0, S0
                  FCvTZU W1, S1
                  FCvTZU W2, S2
                  FCvTZU W3, S3
                  FCvTZU W4, S4
                  FCvTZU W5, S5
                  StR W0, Data.My_Left_Color.Red
                  StR W1, Data.My_Left_Color.Blue
                  StR W2, Data.My_Left_Color.Green
                  StR W3, Data.My_Right_Color.Red
                  StR W4, Data.My_Right_Color.Blue
                  StR W5, Data.My_Right_Color.Green
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Gouraud_Color_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm2, Top_LeftC
            MovUPS Xmm3, DC_LefT
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPS Top_LeftC, Xmm2
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm0, Data.Our_Right
            MovUPD Xmm1, D_Right
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, Dc_Right
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Right, Xmm0
            MovUPS Top_RightC, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            FLd DC_Left.Red
            FAdd Top_LeftC.Red
            FStP Top_LeftC.Red
           { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
            FLd DC_Left.Blue
            FAdd Top_LeftC.Blue
            FStP Top_LeftC.Blue
           { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
            FLd DC_Left.Green
            FAdd Top_LeftC.Green
            FStP Top_LeftC.Green
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
            FLd DC_Right.Red
            FAdd Top_RightC.Red
            FStP Top_RightC.Red
           { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
            FLd DC_Right.Blue
            FAdd Top_RightC.Blue
            FStP Top_RightC.Blue
           { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
            FLd DC_Right.Green
            FAdd Top_RightC.Green
            FStP Top_RightC.Green
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
            FLdS S3, DC_Left.Red
            FLdS S4, DC_Left.Blue
            FLdS S5, DC_Left.Green
            FAddS S0, S0, S3
            FAddS S1, S1, S4
            FAddS S2, S2, S5
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
            FLdS S3, DC_Right.Red
            FLdS S4, DC_Right.Blue
            FLdS S5, DC_Right.Green
            FAddS S0, S0, S3
            FAddS S1, S1, S4
            FAddS S2, S2, S5
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-f ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR S0, DC_Left.Red
            LdR S1, DC_Left.Blue
            LdR S2, DC_Left.Green
            LdR S3, Top_LeftC.Red
            LdR S4, Top_LeftC.Blue
            LdR S5, Top_LeftC.Green
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR S6, DC_Right.Red
            LdR S7, DC_Right.Blue
            LdR S8, DC_Right.Green
            LdR S9, Top_RightC.Red
            LdR S10, Top_RightC.Blue
            LdR S11, Top_RightC.Green
            FAdd S0, S0, S3
            FAdd S1, S1, S4
            FAdd S2, S2, S5
            FAdd S6, S6, S9
            FAdd S7, S7, S10
            FAdd S8, S8, S11
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
            StR S6, Top_RightC.Red
            StR S7, Top_RightC.Blue
            StR S8, Top_RightC.Green
          End [ 'W0', 'W1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8',
                'S9', 'S10', 'S11', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Left_R := R_Array[ Indexer ];
                      Bottom_Left_B := B_Array[ Indexer ];
                      Bottom_Left_G := G_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Right_R := R_Array[ Indexer ];
                      Bottom_Right_B := B_Array[ Indexer ];
                      Bottom_Right_G := G_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture Panel Type - Gouraud colored panel with depth.

    This function draws a gouraud color panel with depth on
    the image surface.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Gouraud_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                           Const Z_Array: Pass_Real_Type; Const R_Array,
                                                           B_Array, G_Array: Pass_Byte_Type; Points, Line,
                                                           Line_Total: LongInt; Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Color_Panel_Depth';
      Var
        D_Left,
        D_Right: Side_Record_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Data: Pass_Data_Type;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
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
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
          DC_Left.Red := ( Bottom_Left_R - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_Left_B - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_Left_G - Top_LeftC.Green ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
          DC_Right.Red := ( Bottom_Right_R - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_Right_B - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_Right_G - Top_RightC.Green ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Gouraud_Color_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Initialize variables }
        DC_Left.Alpha := Float_Zero;
        DC_Right.Alpha := Float_zero;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        Top_LeftC.Red := R_Array[ 0 ];
        Top_LeftC.Blue := B_Array[ 0 ];
        Top_LeftC.Green := G_Array[ 0 ];
        Top_LeftC.Alpha := Float_Zero;
        Top_RightC := Top_LeftC;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_RightC.Red := R_Array[ TIndex ];
                  Top_RightC.Blue := B_Array[ TIndex ];
                  Top_RightC.Green := G_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_LeftC.Red := R_Array[ TIndex ];
                      Top_LeftC.Blue := B_Array[ TIndex ];
                      Top_LeftC.Green := G_Array[ TIndex ];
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
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Left_R := R_Array[ Indexer ];
              Bottom_Left_B := B_Array[ Indexer ];
              Bottom_Left_G := G_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              Bottom_Right_R := R_Array[ Indexer ];
              Bottom_Right_B := B_Array[ Indexer ];
              Bottom_Right_G := G_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Intialize variables }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Far_Color := Far_Color;
        Data.My_Left_Color.Alpha := 0;
        Data.My_Right_Color.Alpha := 0;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  MovUPS Xmm0, Top_LeftC
                  MovUPS Xmm1, Top_RightC
                  CvtTPS2DQ Xmm2, Xmm0
                  CvtTPS2DQ Xmm3, Xmm1
                  PAbsD Xmm0, Xmm2
                  PAbsD Xmm1, Xmm3
                  MovDQU Data.My_Left_Color, Xmm0
                  MovDQU Data.My_Right_Color, Xmm1
                End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$Else}
                Asm
                  FInit
                 { Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) }
                  FLd Top_LeftC.Red
                  FAbs
                  FIStP Data.My_Left_Color.Red
                 { Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) }
                  Fld Top_LeftC.Blue
                  FAbs
                  FIStP Data.My_Left_Color.Blue
                 { Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) }
                  FLd Top_LeftC.Green
                  FAbs
                  FIStP Data.My_Left_Color.Green
                 { Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) }
                  Fld Top_RightC.Red
                  FAbs
                  FIStP Data.My_Right_Color.Red
                 { Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) }
                  FLd Top_RightC.Blue
                  FAbs
                  FIStP Data.My_Right_Color.Blue
                 { Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) }
                  FLd Top_RightC.Green
                  FAbs
                  FIStP Data.My_Right_Color.Green
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfDef VFP}
                Asm
                 (* Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) *)
                  FLdS S2, Top_LeftC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FStS S0, Data.My_Left_Color.Red
                  FStS S1, Data.My_Left_Color.Blue
                  FStS S2, Data.My_Left_Color.Green
                 (* Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) *)
                  FLdS S2, Top_RightC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FStS S0, Data.My_Right_Color.Red
                  FStS S1, Data.My_Right_Color.Blue
                  FStS S2, Data.My_Right_Color.Green
                End [ 'S0', 'S1', 'S2' ];
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-g ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                  FCvTZU V0.4S, V0.4S
                  FCvTZU V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S,V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S,V1.4S *)
                  .Long 0x6EA1B800  (* FCvTZU V0.4S,V0.4S *)
                  .Long 0x6EA1B821  (* FCvTZU V1.4S,V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_Left_Color
                  StR Q1, Data.My_Right_Color
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S3, Top_RightC.Red
                  LdR S4, Top_RightC.Blue
                  LdR S5, Top_RightC.Green
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S3, S3
                  FAbs S4, S4
                  FAbs S5, S5
                  FCvTZU W0, S0
                  FCvTZU W1, S1
                  FCvTZU W2, S2
                  FCvTZU W3, S3
                  FCvTZU W4, S4
                  FCvTZU W5, S5
                  StR W0, Data.My_Left_Color.Red
                  StR W1, Data.My_Left_Color.Blue
                  StR W2, Data.My_Left_Color.Green
                  StR W3, Data.My_Right_Color.Red
                  StR W4, Data.My_Right_Color.Blue
                  StR W5, Data.My_Right_Color.Green
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Gouraud_Color_Line_Depth( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm2, Top_LeftC
            MovUPS Xmm3, DC_LefT
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPS Top_LeftC, Xmm2
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm0, Data.Our_Right
            MovUPD Xmm1, D_Right
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, Dc_Right
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Right, Xmm0
            MovUPS Top_RightC, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            FLd DC_Left.Red
            FAdd Top_LeftC.Red
            FStP Top_LeftC.Red
           { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
            FLd DC_Left.Blue
            FAdd Top_LeftC.Blue
            FStP Top_LeftC.Blue
           { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
            FLd DC_Left.Green
            FAdd Top_LeftC.Green
            FStP Top_LeftC.Green
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
            FLd DC_Right.Red
            FAdd Top_RightC.Red
            FStP Top_RightC.Red
           { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
            FLd DC_Right.Blue
            FAdd Top_RightC.Blue
            FStP Top_RightC.Blue
           { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
            FLd DC_Right.Green
            FAdd Top_RightC.Green
            FStP Top_RightC.Green
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
            FLdS S3, DC_Left.Red
            FLdS S4, DC_Left.Blue
            FLdS S5, DC_Left.Green
            FAddS S0, S0, S3
            FAddS S1, S1, S4
            FAddS S2, S2, S5
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
            FLdS S3, DC_Right.Red
            FLdS S4, DC_Right.Blue
            FLdS S5, DC_Right.Green
            FAddS S0, S0, S3
            FAddS S1, S1, S4
            FAddS S2, S2, S5
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            LdR S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            LdR S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            LdR S2, Top_LeftC.Green
            LdR S3, DC_Left.Red
            LdR S4, DC_Left.Blue
            LdR S5, DC_Left.Green
            FAdd S0, S0, S3
            FAdd S1, S1, S4
            FAdd S2, S2, S5
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            LdR S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            LdR S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            LdR S2, Top_RightC.Green
            LdR S3, DC_Right.Red
            LdR S4, DC_Right.Blue
            LdR S5, DC_Right.Green
            FAdd S0, S0, S3
            FAdd S1, S1, S4
            FAdd S2, S2, S5
            StR S0, Top_RightC.Red
            StR S1, Top_RightC.Blue
            StR S2, Top_RightC.Green
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Left_R := R_Array[ Indexer ];
                      Bottom_Left_B := B_Array[ Indexer ];
                      Bottom_Left_G := G_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      Bottom_Right_R := R_Array[ Indexer ];
                      Bottom_Right_B := B_Array[ Indexer ];
                      Bottom_Right_G := G_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture Panel Type - Gouraud alpha colored panel.

    This function draws a gouraud color panel on the image
    surface.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.Gouraud_Full_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                          Const Z_Array: Pass_Real_Type;
                                                          Const Color_Array: Pass_Integer_Type;
                                                          Points, Line, Line_Total: LongInt ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Full_Color_Panel';
      Var
        My_Color_Array: Colors_Array absolute Color_Array;
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Bottom_Left,
        Bottom_Right: Integer_Color_Array;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
          DC_Left.Red := ( Bottom_Left.Red - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_Left.Blue - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_Left.Green - Top_LeftC.Green ) * Value;
          DC_Left.Alpha := ( Bottom_Left.Alpha - Top_LeftC.Alpha ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
          DC_Right.Red := ( Bottom_Right.Red - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_Right.Blue - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_Right.Green - Top_RightC.Green ) * Value;
          DC_Right.Alpha := ( Bottom_Right.Alpha - Top_RightC.Alpha ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Gouraud_Full_Color_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Initialize variables }
        DC_Left.Alpha := Float_Zero;
        DC_Right.Alpha := Float_Zero;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
       { Set up the top colors }
        With My_Color_Array[ 0 ] do
          Begin
            Top_LeftC.Red := Red;
            Top_LeftC.Blue := Blue;
            Top_LeftC.Green := Green;
            Top_LeftC.Alpha := Alpha;
          End;
        Top_RightC := Top_LeftC;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_Right_Y := Y_Array[ TIndex ];
                  With My_Color_Array[ TIndex ] do
                    Begin
                      Top_RightC.Red := Red;
                      Top_RightC.Blue := Blue;
                      Top_RightC.Green := Green;
                      Top_RightC.Alpha := Alpha;
                    End;
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_Left_Y := Y_Array[ TIndex ];
                      With My_Color_Array[ TIndex ] do
                        Begin
                          Top_LeftC.Red := Red;
                          Top_LeftC.Blue := Blue;
                          Top_LeftC.Green := Green;
                          Top_LeftC.Alpha := Alpha;
                        End;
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
        With My_Color_Array[ BIndex ] do
          Begin
            Bottom_Left.Red := Red;
            Bottom_Left.Blue := Blue;
            Bottom_Left.Green := Green;
            Bottom_Left.Alpha := Alpha;
          End;
        Bottom_Right := Bottom_Left;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Full_Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              With My_Color_Array[ Indexer ] do
                Begin
                  Bottom_Left.Red := Red;
                  Bottom_Left.Blue := Blue;
                  Bottom_Left.Green := Green;
                  Bottom_Left.Alpha := Alpha;
                End;
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Full_Color_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              With My_Color_Array[ Indexer ] do
                Begin
                  Bottom_Right.Red := Red;
                  Bottom_Right.Blue := Blue;
                  Bottom_Right.Green := Green;
                  Bottom_Right.Alpha := Alpha;
                End;
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
       { Final set up for the panel }
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
       { Draw the panel }
        Repeat
         { Draw the scan line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  MovUPS Xmm0, Top_LeftC
                  MovUPS Xmm1, Top_RightC
                  CvtTPS2DQ Xmm2, Xmm0
                  CvtTPS2DQ Xmm3, Xmm1
                  PAbsD Xmm0, Xmm2
                  PAbsD Xmm1, Xmm3
                  MovDQU Data.My_Left_Color, Xmm0
                  MovDQU Data.My_Right_Color, Xmm1
                End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$Else}
                Asm
                  FInit
                 { Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) }
                  Fld Top_LeftC.Red
                  FAbs
                  FIStP Data.My_Left_Color.Red
                 { Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) }
                  Fld Top_LeftC.Blue
                  FAbs
                  FIStP Data.My_Left_Color.Blue
                 { Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) }
                  FLd Top_LeftC.Green
                  FAbs
                  FIStP Data.My_Left_Color.Green
                 { Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) ) }
                  FLd Top_LeftC.Alpha
                  FAbs
                  FIStP Data.My_Left_Color.Alpha
                 { Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) }
                  FLd Top_RightC.Red
                  FAbs
                  FIStP Data.My_Right_Color.Red
                 { Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) }
                  FLd Top_RightC.Blue
                  FAbs
                  FIStP Data.My_Right_Color.Blue
                 { Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) }
                  FLd Top_RightC.Green
                  FAbs
                  FIStP Data.My_Right_Color.Green
                 { Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) ) }
                  FLd Top_RightC.Alpha
                  FAbs
                  FIStP Data.My_Right_Color.Alpha
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfDef VFP}
                Asm
                 (* Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) *)
                  FLdS S2, Top_LeftC.Green
                 (* Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) ) *)
                  FLdS S3, Top_LeftC.Alpha
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FAbsS S3, S3
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FToUIS S3, S3
                  FStS S0, Data.My_Left_Color.Red
                  FStS S1, Data.My_Left_Color.Blue
                  FStS S2, Data.My_Left_Color.Green
                  FStS S3, Data.My_Left_Color.Alpha
                 (* Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) *)
                  FLdS S2, Top_RightC.Green
                 (* Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) ) *)
                  FLdS S3, Top_RightC.Alpha
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FAbsS S3, S3
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FToUIS S3, S3
                  FStS S0, Data.My_Right_Color.Red
                  FStS S1, Data.My_Right_Color.Blue
                  FStS S2, Data.My_Right_Color.Green
                  FStS S3, Data.My_Right_Color.Alpha
                End [ 'S0', 'S1', 'S2', 'S3' ];
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$EndIF} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-i ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                  FCvTZU V0.4S, V0.4S
                  FCvTZU V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S,V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S,V1.4S *)
                  .Long 0x6EA1B800  (* FCvTZU V0.4S,V0.4S *)
                  .Long 0x6EA1B821  (* FCvTZU V1.4S,V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_Left_Color
                  StR Q1, Data.My_Right_Color
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S3, Top_LeftC.Alpha
                  LdR S4, Top_RightC.Red
                  LdR S5, Top_RightC.Blue
                  LdR S6, Top_RightC.Green
                  LdR S7, Top_RightC.Alpha
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S3, S3
                  FAbs S4, S4
                  FAbs S5, S5
                  FAbs S6, S6
                  FAbs S7, S7
                  FCvTZU W0, S0
                  FCvTZU W1, S1
                  FCvTZU W2, S2
                  FCvTZU W3, S3
                  FCvTZU W4, S4
                  FCvTZU W5, S5
                  FCvTZU W6, S6
                  FCvTZU W7, S7
                  StR W0, Data.My_Left_Color.Red
                  StR W1, Data.My_Left_Color.Blue
                  StR W2, Data.My_Left_Color.Green
                  StR W3, Data.My_Left_Color.Alpha
                  StR W4, Data.My_Right_Color.Red
                  StR W5, Data.My_Right_Color.Blue
                  StR W6, Data.My_Right_Color.Green
                  StR W7, Data.My_Right_Color.Alpha
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Gouraud_Full_Color_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm2, Top_LeftC
            MovUPS Xmm3, DC_LefT
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPS Top_LeftC, Xmm2
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm0, Data.Our_Right
            MovUPD Xmm1, D_Right
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, Dc_Right
            AddPD Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPD Data.Our_Right, Xmm0
            MovUPS Top_RightC, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            FLd DC_Left.Red
            FAdd Top_LeftC.Red
            FStP Top_LeftC.Red
           { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
            FLd DC_Left.Blue
            FAdd Top_LeftC.Blue
            FStP Top_LeftC.Blue
           { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
            FLd DC_Left.Green
            FAdd Top_LeftC.Green
            FStP Top_LeftC.Green
           { Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha }
            FLd DC_Left.Alpha
            FAdd Top_LeftC.Alpha
            FStP Top_LeftC.Alpha
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
            FLd DC_Right.Red
            FAdd Top_RightC.Red
            FStP Top_RightC.Red
           { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
            FLd DC_Right.Blue
            FAdd Top_RightC.Blue
            FStP Top_RightC.Blue
           { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
            FLd DC_Right.Green
            FAdd Top_RightC.Green
            FStP Top_RightC.Green
           { Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha }
            FLd DC_Right.Alpha
            FAdd Top_RightC.Alpha
            FStP Top_RightC.Alpha
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
           (* Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha *)
            FLdS S3, Top_LeftC.Alpha
            FLdS S4, DC_Left.Red
            FLdS S5, DC_Left.Blue
            FLdS S6, DC_Left.Green
            FLdS S7, DC_Left.Alpha
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FAddS S3, S3, S7
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
            FStS S3, Top_LeftC.Alpha
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
           (* Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha *)
            FLdS S3, Top_RightC.Alpha
            FLdS S4, DC_Right.Red
            FLdS S5, DC_Right.Blue
            FLdS S6, DC_Right.Green
            FLdS S7, DC_Right.Alpha
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FAddS S3, S3, S7
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
            FStS S3, Top_RightC.Alpha
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-j ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right := Data.Our_Right + D_Right *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            LdR S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            LdR S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            LdR S2, Top_LeftC.Green
           (* Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha *)
            LdR S3, Top_LeftC.Alpha
            LdR S4, DC_Left.Red
            LdR S5, DC_Left.Blue
            LdR S6, DC_Left.Green
            LdR S7, DC_Left.Alpha
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            FAdd S3, S3, S7
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
            StR S3, Top_LeftC.Alpha
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            LdR S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            LdR S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            LdR S2, Top_RightC.Green
           (* Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha *)
            LdR S3, Top_RightC.Alpha
            LdR S4, DC_Right.Red
            LdR S5, DC_Right.Blue
            LdR S6, DC_Right.Green
            LdR S7, DC_Right.Alpha
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            FAdd S3, S3, S7
            StR S0, Top_RightC.Red
            StR S1, Top_RightC.Blue
            StR S2, Top_RightC.Green
            StR S3, Top_RightC.Alpha
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Full_Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      With My_Color_Array[ Indexer ] do
                        Begin
                          Bottom_Left.Red := Red;
                          Bottom_Left.Blue := Blue;
                          Bottom_Left.Green := Green;
                          Bottom_Left.Alpha := Alpha;
                        End;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Full_Color_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      With My_Color_Array[ Indexer ] do
                        Begin
                          Bottom_Right.Red := Red;
                          Bottom_Right.Blue := Blue;
                          Bottom_Right.Green := Green;
                          Bottom_Right.Alpha := Alpha;
                        End;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture Panel Type - Gouraud full colored panel with depth.

    This function draws a gouraud color panel with depth on
    the image surface.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Gouraud_Full_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                Const Z_Array: Pass_Real_Type;
                                                                Const Color_Array: Pass_Integer_Type; Points, Line,
                                                                Line_Total: LongInt; Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Gouraud_Full_Color_Panel_Depth';
      Var
        My_Color_Array: Colors_Array absolute Color_Array;
        D_Left,
        D_Right: Side_Record_Type;
        Data: Pass_Data_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Bottom_Left,
        Bottom_Right: Integer_Color_Array;
        Bottom_Left_V,
        Bottom_Right_V: Precision_Type;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_Y,
        Bottom_Left_X,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left_V - Data.Our_Left.V ) * Value;
          DC_Left.Red := ( Bottom_Left.Red - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_Left.Blue - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_Left.Green - Top_LeftC.Green ) * Value;
          DC_Left.Alpha := ( Bottom_Left.Alpha - Top_LeftC.Alpha ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right_V - Data.Our_Right.V ) * Value;
          DC_Right.Red := ( Bottom_Right.Red - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_Right.Blue - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_Right.Green - Top_RightC.Green ) * Value;
          DC_Right.Alpha := ( Bottom_Right.Alpha - Top_RightC.Alpha ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Gouraud_Full_Color_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Points > Max_Points ) or ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Initialize variables }
        DC_Left.Alpha := Float_Zero;
        DC_Right.Alpha := Float_Zero;
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Left.V := 1.0 / Z_Array[ 0 ];
        Data.Our_Right := Data.Our_Left;
        With My_Color_Array[ 0 ] do
          Begin
            Top_LeftC.Red := Red;
            Top_LeftC.Blue := Blue;
            Top_LeftC.Green := Green;
            Top_LeftC.Alpha := Alpha;
          End;
        Top_RightC := Top_LeftC;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Data.Our_Right.V := 1.0 / Z_Array[ TIndex ];
                  Top_Right_Y := Y_Array[ TIndex ];
                  With My_Color_Array[ TIndex ] do
                    Begin
                      Top_RightC.Red := Red;
                      Top_RightC.Blue := Blue;
                      Top_RightC.Green := Green;
                      Top_RightC.Alpha := Alpha;
                    End;
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Data.Our_Left.V := 1.0 / Z_Array[ TIndex ];
                      Top_Left_Y := Y_Array[ TIndex ];
                      With My_Color_Array[ TIndex ] do
                        Begin
                          Top_LeftC.Red := Red;
                          Top_LeftC.Blue := Blue;
                          Top_LeftC.Green := Green;
                          Top_LeftC.Alpha := Alpha;
                        End;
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
        With My_Color_Array[ BIndex ] do
          Begin
            Bottom_Left.Red := Red;
            Bottom_Left.Blue := Blue;
            Bottom_Left.Green := Green;
            Bottom_Left.Alpha := Alpha;
          End;
        Bottom_Right := Bottom_Left;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Full_Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
              With My_Color_Array[ Indexer ] do
                Begin
                  Bottom_Left.Red := Red;
                  Bottom_Left.Blue := Blue;
                  Bottom_Left.Green := Green;
                  Bottom_Left.Alpha := Alpha;
                End;
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Gouraud_Full_Color_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
              With My_Color_Array[ Indexer ] do
                Begin
                  Bottom_Right.Red := Red;
                  Bottom_Right.Blue := Blue;
                  Bottom_Right.Green := Green;
                  Bottom_Right.Alpha := Alpha;
                End;
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of range' );
             {$EndIf}
              Exit;
            End;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Far_Color := Far_Color;
       { Draw the panel }
        Repeat
         { Draw the panel line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  MovUPS Xmm0, Top_LeftC
                  MovUPS Xmm1, Top_RightC
                  CvtTPS2DQ Xmm2, Xmm0
                  CvtTPS2DQ Xmm3, Xmm1
                  PAbsD Xmm0, Xmm2
                  PAbsD Xmm1, Xmm3
                  MovDQU Data.My_Left_Color, Xmm0
                  MovDQU Data.My_Right_Color, Xmm1
                End [ 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$Else}
                Asm
                  FInit
                 { Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) }
                  FLd Top_LeftC.Red
                  FAbs
                  FIStP Data.My_Left_Color.Red
                 { Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) }
                  FLd Top_LeftC.Blue
                  FAbs
                  FIStP Data.My_Left_Color.Blue
                 { Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) }
                  FLd Top_LeftC.Green
                  FAbs
                  FIStP Data.My_Left_Color.Green
                 { Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) ) }
                  FLd Top_LeftC.Alpha
                  FAbs
                  FIStP Data.My_Left_Color.Alpha
                 { Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) }
                  FLd Top_RightC.Red
                  FAbs
                  FIStP Data.My_Right_Color.Red
                 { Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) }
                  FLd Top_RightC.Blue
                  FAbs
                  FIStP Data.My_Right_Color.Blue
                 { Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) }
                  FLd Top_RightC.Green
                  FAbs
                  FIStP Data.My_Right_Color.Green
                 { Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) ) }
                  FLd Top_RightC.Alpha
                  FAbs
                  FIStP Data.My_Right_Color.Alpha
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfDef VFP}
                Asm
                 (* Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) ) *)
                  FLdS S2, Top_LeftC.Green
                 (* Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) ) *)
                  FLdS S3, Top_LeftC.Alpha
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FAbsS S3, S3
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FToUIS S3, S3
                  FStS S0, Data.My_Left_Color.Red
                  FStS S1, Data.My_Left_Color.Blue
                  FStS S2, Data.My_Left_Color.Green
                  FStS S3, Data.My_Left_Color.Alpha
                 (* Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) ) *)
                  FLdS S2, Top_RightC.Green
                 (* Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) ) *)
                  FLdS S3, Top_RightC.Alpha
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FAbsS S3, S3
                  FtoUIS S0, S0
                  FtoUIS S1, S1
                  FToUIS S2, S2
                  FToUIS S3, S3
                  FStS S0, Data.My_Right_Color.Red
                  FStS S1, Data.My_Right_Color.Blue
                  FStS S2, Data.My_Right_Color.Green
                  FStS S3, Data.My_Right_Color.Alpha
                End [ 'S0', 'S1', 'S2', 'S3' ];
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-k ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                  FCvTZU V0.4S, V0.4S
                  FCvTZU V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S,V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S,V1.4S *)
                  .Long 0x6EA1B800  (* FCvTZU V0.4S,V0.4S *)
                  .Long 0x6EA1B821  (* FCvTZU V1.4S,V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_Left_Color
                  StR Q1, Data.My_Right_Color
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S3, Top_LeftC.Alpha
                  LdR S4, Top_RightC.Red
                  LdR S5, Top_RightC.Blue
                  LdR S6, Top_RightC.Green
                  LdR S7, Top_RightC.Alpha
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S3, S3
                  FAbs S4, S4
                  FAbs S5, S5
                  FAbs S6, S6
                  FAbs S7, S7
                  FCvTZU W0, S0
                  FCvTZU W1, S1
                  FCvTZU W2, S2
                  FCvTZU W3, S3
                  FCvTZU W4, S4
                  FCvTZU W5, S5
                  FCvTZU W6, S6
                  FCvTZU W7, S7
                  StR W0, Data.My_Left_Color.Red
                  StR W1, Data.My_Left_Color.Blue
                  StR W2, Data.My_Left_Color.Green
                  StR W3, Data.My_Left_Color.Alpha
                  StR W4, Data.My_Right_Color.Red
                  StR W5, Data.My_Right_Color.Blue
                  StR W6, Data.My_Right_Color.Green
                  StR W7, Data.My_Right_Color.Alpha
                End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_Left_Color.Red := Trunc( Abs( Top_LeftC.Red ) );
                Data.My_Left_Color.Blue := Trunc( Abs( Top_LeftC.Blue ) );
                Data.My_Left_Color.Green := Trunc( Abs( Top_LeftC.Green ) );
                Data.My_Left_Color.Alpha := Trunc( Abs( Top_LeftC.Alpha ) );
                Data.My_Right_Color.Red := Trunc( Abs( Top_RightC.Red ) );
                Data.My_Right_Color.Blue := Trunc( Abs( Top_RightC.Blue ) );
                Data.My_Right_Color.Green := Trunc( Abs( Top_RightC.Green ) );
                Data.My_Right_Color.Alpha := Trunc( Abs( Top_RightC.Alpha ) );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Gouraud_Full_Color_Line_Depth( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Prepare for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm0, Top_LeftC
            MovUPS Xmm1, DC_LefT
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, Dc_Right
            AddPS Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPS Top_LeftC, Xmm0
            MovUPS Top_RightC, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            FLd DC_Left.Red
            FAdd Top_LeftC.Red
            FStP Top_LeftC.Red
           { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
            FLd DC_Left.Blue
            FAdd Top_LeftC.Blue
            FStP Top_LeftC.Blue
           { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
            FLd DC_Left.Green
            FAdd Top_LeftC.Green
            FStP Top_LeftC.Green
           { Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha }
            Fld DC_Left.Alpha
            FAdd Top_LeftC.Alpha
            FStP Top_LeftC.Alpha
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
            FLd DC_Right.Red
            FAdd Top_RightC.Red
            FStP Top_RightC.Red
           { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
            FLd DC_Right.Blue
            FAdd Top_RightC.Blue
            FStP Top_RightC.Blue
           { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
            FLd DC_Right.Green
            FAdd Top_RightC.Green
            FStP Top_RightC.Green
           { Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha }
            FLd DC_Right.Alpha
            FAdd Top_RightC.Alpha
            FStP Top_RightC.Alpha
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
           (* Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha *)
            FLdS S3, Top_LeftC.Alpha
            FLdS S4, DC_Left.Red
            FLdS S5, DC_Left.Blue
            FLdS S6, DC_Left.Green
            FLdS S7, DC_Left.Alpha
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FAddS S3, S3, S7
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
            FStS S3, Top_LeftC.Alpha
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
           (* Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha *)
            FLdS S3, Top_RightC.Alpha
            FLdS S4, DC_Right.Red
            FLdS S5, DC_Right.Blue
            FLdS S6, DC_Right.Green
            FLdS S7, DC_Right.Alpha
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FAddS S3, S3, S7
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
            FStS S3, Top_RightC.Alpha
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-l ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            LdR S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            LdR S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            LdR S2, Top_LeftC.Green
           (* Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha *)
            LdR S3, Top_LeftC.Alpha
            LdR S4, DC_Left.Red
            LdR S5, DC_Left.Blue
            LdR S6, DC_Left.Green
            LdR S7, DC_Left.Alpha
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            FAdd S3, S3, S7
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
            StR S3, Top_LeftC.Alpha
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            LdR S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            LdR S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            LdR S2, Top_RightC.Green
           (* Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha *)
            LdR S3, Top_RightC.Alpha
            LdR S4, DC_Right.Red
            LdR S5, DC_Right.Blue
            LdR S6, DC_Right.Green
            LdR S7, DC_Right.Alpha
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            FAdd S3, S3, S7
            StR S0, Top_RightC.Red
            StR S1, Top_RightC.Blue
            StR S2, Top_RightC.Green
            StR S3, Top_RightC.Alpha
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Top_LeftC.Alpha := Top_LeftC.Alpha + DC_Left.Alpha;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Top_RightC.Alpha := Top_RightC.Alpha + DC_Right.Alpha;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Full_Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_V := 1.0 / Z_Array[ Indexer ];
                      With My_Color_Array[ Indexer ] do
                        Begin
                          Bottom_Left.Red := Red;
                          Bottom_Left.Blue := Blue;
                          Bottom_Left.Green := Green;
                          Bottom_Left.Alpha := Alpha;
                        End;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PnlClrT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Gouraud_Full_Color_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_V := 1.0 / Z_Array[ Indexer ];
                      With My_Color_Array[ Indexer ] do
                        Begin
                          Bottom_Right.Red := Red;
                          Bottom_Right.Blue := Blue;
                          Bottom_Right.Green := Green;
                          Bottom_Right.Alpha := Alpha;
                        End;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Texture panel type -  Texture panel.

    This function draws a perspective corrected
    textured panel on the image surface. It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Texture_Panel_Type.Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                               Const Z_Array: Pass_Real_Type; Var I_Array, J_Array: Pass_Integer_Type;
                                               Points: ShortInt; Line, Line_Total: Word ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Texture_Panel';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Bottom_Left_X,
        Bottom_Left_Y,
        Texture_Width,
        Texture_Height,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Texture_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Inc( Right.Where );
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
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Draw the panel }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Draw_Texture_Line( Data );
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm0, Data.My_LeftT
            MovUPD Xmm1, D_LeftT
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.My_LeftT, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd D_LeftT.I
            FAdd Data.My_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd D_LeftT.J
            FAdd Data.My_LeftT.J
            FStP Data.My_LeftT.J
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            FLd D_RightT.I
            FAdd Data.My_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd D_RightT.J
            FAdd Data.My_RightT.J
            FStP Data.My_RightT.J
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-m ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, Data.My_LeftT
            LdP D2, D3, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, Data.My_RightT
            LdP D6, D7, D_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture panel type - Texture panel depth.

    This function draws a perspective corrected textured
    panel with depth on the image surface.  It returns zero
    if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                     Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                     Var I_Array, J_Array: Pass_Integer_Type; Points: ShortInt;
                                                     Line, Line_Total: Word; Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Texture_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Texture_Width,
        Texture_Height,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Texture_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Inc( Right.Where );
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
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Draw the panel }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Far_Color := Far_Color;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Draw_Texture_Line_Depth( Data );
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm2, Data.My_LeftT
            MovUPD Xmm3, D_LeftT
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.My_LeftT, Xmm2
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm0, Data.Our_Right
            MovUPD Xmm1, D_Right
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Right, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd D_LeftT.I
            FAdd Data.My_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd D_LeftT.J
            FAdd Data.My_LeftT.J
            FStP Data.My_LeftT.J
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            FLd D_RightT.I
            FAdd Data.My_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd D_RightT.J
            FAdd Data.My_RightT.J
            FStP Data.My_RightT.J
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-n ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, D_LeftT
            LdP D2, D3, Data.My_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, D_RightT
            LdP D6, D7, Data.My_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Range_Check_Error );
                           {$EndIf}
                            Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture panel type - Shaded texture panel.

    This function draws a perspective corrected shaded
    textured panel on the image surface.  It returns zero
    if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Shaded_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                      Const Z_Array: Pass_Real_Type; Var I_Array,
                                                      J_Array: Pass_Integer_Type; Const S_Array: Pass_Byte_Type;
                                                      Points: ShortInt; Line, Line_Total: Word ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Shaded_Texture_Panel';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        Ds_Left,
        Ds_Right,
        Top_Left_S,
        Top_Right_S,
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Texture_Width,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_S,
        Texture_Height,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * Value;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * Value;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Shaded_Texture_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Top_Left_S := S_Array[ 0 ];
        Top_Right_S := Top_Left_S;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Top_Right_S := S_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Top_Left_S := S_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_Left_S := S_Array[ BIndex ];
        Bottom_Right_S := Bottom_Left_S;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ), Top_Right_Y,
                         Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Shaded_Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_Left_S := S_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Shaded_Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_Right_S := S_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Inc( Right.Where );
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
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Start the panel }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Repeat
         { Now draw the scan line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
                Data.My_S_Left := Abs( Top_Left_S );
                Data.My_S_Right := Abs( Top_Right_S );
                Draw_Shaded_Texture_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            Add Data.My_Index, EAx
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
            { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm0, Data.My_LeftT
            MovUPD Xmm1, D_LeftT
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.My_LeftT, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Top_Left_S := Top_Left_S + Ds_Left }
            MovSS Xmm0, Top_Left_S
           { Top_Right_S := Top_Right_S + Ds_Right }
            MovSS Xmm1, Top_Right_S
            AddSS Xmm0, Ds_Left
            AddSS Xmm1, Ds_Right
            MovSS Top_Left_S, Xmm0
            MovSS Top_Right_S, Xmm1
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Top_Left_S := Top_Left_S + Ds_Left }
            FLd DS_Left
            FAdd Top_Left_S
            FStP Top_Left_S
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd D_LeftT.I
            FAdd Data.My_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd D_LeftT.J
            FAdd Data.My_LeftT.J
            FStP Data.My_LeftT.J
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Top_Right_S := Top_Right_S + Ds_Right }
            FLd Ds_Right
            FAdd Top_Right_S
            FStP Top_Right_S
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            FLd D_RightT.I
            FAdd Data.My_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd D_RightT.J
            FAdd Data.My_RightT.J
            FStP Data.My_RightT.J
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            FLdS S1, Ds_Left
            FLdS S0, Top_Left_S
            FAddS S0, S0, S1
            FStS S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            FLdS S1, Ds_Right
            FLdS S0, Top_Right_S
            FAddS S0, S0, S1
            FStS S0, Top_Right_S
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-o ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
          End [ 'W0', 'W1', 'S0', 'S1', 'S2', 'S3', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, D_LeftT
            LdP D2, D3, Data.My_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, D_RightT
            LdP D6, D7, Data.My_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
          End [ 'W0', 'W1', 'S0', 'S1', 'S2', 'S3', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Shaded_Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_S := S_Array[ Indexer ];
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Shaded_Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_S := S_Array[ Indexer ];
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture panel type - Shaded texture panel depth.

    This function draws a perspective corrected shaded
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Shaded_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                            Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                            Var I_Array, J_Array: Pass_Integer_Type;
                                                            Const S_Array: Pass_Byte_Type; Points: ShortInt;
                                                            Line, Line_Total: Word; Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Shaded_Texture_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        Ds_Left,
        Ds_Right,
        Top_Left_S,
        Top_Right_S,
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Texture_Width,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Left_S,
        Texture_Height,
        Texture_Offset,
        Bottom_Right_X,
        Bottom_Right_Y,
        Bottom_Right_S: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          Ds_Left := ( Bottom_Left_S - Top_Left_S ) * Value;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          Ds_Right := ( Bottom_Right_S - Top_Right_S ) * Value;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Shaded_Texture_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Top_Left_S := S_Array[ 0 ];
        Top_Right_S := Top_Left_S;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Top_Right_S := S_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Top_Left_S := S_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_Left_S := S_Array[ BIndex ];
        Bottom_Right_S := Bottom_Left_S;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ), Top_Right_Y,
                         Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Shaded_Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_Left_S := S_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Shaded_Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_Right_S := S_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Inc( Right.Where );
            End;
        Dy_Left := Bottom_Left_Y - Top_Left_Y;
        Dy_Right := Bottom_Right_Y - Top_Right_Y;
        If ( Dy_Left <= 0 ) or ( Dy_Right <= 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, side culling' );
             {$EndIf}
              Exit;
            End;
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Draw the panel }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Far_Color := Far_Color;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
                Data.My_S_Left := Abs( Top_Left_S );
                Data.My_S_Right := Abs( Top_Right_S );
                Draw_Shaded_Texture_Depth_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
            Add Data.My_Index, EAx
            { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm0, Data.My_LeftT
            MovUPD Xmm1, D_LeftT
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.My_LeftT, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Top_Left_S := Top_Left_S + Ds_Left }
            MovSS Xmm0, Ds_Left
           { Top_Right_S := Top_Right_S + Ds_Right }
            MovSS Xmm1, Ds_Right
            AddSS Xmm0, Top_Left_S
            AddSS Xmm1, Top_Right_S
            MovSS Top_Left_S, Xmm0
            MovSS Top_Right_S, Xmm1
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Top_Left_S := Top_Left_S + Ds_Left }
            FLd Ds_Left
            FAdd Top_Left_S
            FStP Top_Left_S
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd D_LeftT.I
            FAdd Data.My_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd D_LeftT.J
            FAdd Data.My_LeftT.J
            FStP Data.My_LeftT.J
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Top_Right_S := Top_Right_S + Ds_Right }
            FLd Ds_Right
            FAdd Top_Right_S
            FStP Top_Right_S
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            FLd D_RightT.I
            FAdd Data.My_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd D_RightT.J
            FAdd Data.My_RightT.J
            FStP Data.My_RightT.J
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            FLdS S1, Ds_Left
            FLdS S0, Top_Left_S
            FAddS S0, S0, S1
            FStS S0, Top_Left_S
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            FLdS S1, Ds_Right
            FLdS S0, Top_Right_S
            FAddS S0, S0, S1
            FStS S0, Top_Right_S
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-p ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
          End [ 'W0', 'W1', 'S0', 'S1', 'S2', 'S3', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_Left_S := Top_Left_S + Ds_Left *)
            LdR S0, Top_Left_S
            LdR S1, Ds_Left
           (* Top_Right_S := Top_Right_S + Ds_Right *)
            LdR S2, Top_Right_S
            LdR S3, Ds_Right
            FAdd S0, S0, S1
            FAdd S2, S2, S3
            StR S0, Top_Left_S
            StR S2, Top_Right_S
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, D_LeftT
            LdP D2, D3, Data.My_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, D_RightT
            LdP D6, D7, Data.My_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
          End [ 'W0', 'W1', 'S0', 'S1', 'S2', 'S3', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_Left_S := Top_Left_S + Ds_Left;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_Right_S := Top_Right_S + Ds_Right;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Shaded_Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_S := S_Array[ Indexer ];
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Shaded_Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_S := S_Array[ Indexer ];
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture panel type - Colored texture panel.

    This function draws a perspective corrected colored
    textured panel on the image surface.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Colored_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                       Const Z_Array: Pass_Real_Type; Var I_Array, J_Array: Pass_Integer_Type;
                                                       Const R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                       Points: ShortInt; Line, Line_Total: Word ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Colored_Texture_Panel';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        Bottom_LeftC,
        Bottom_RightC: Integer_Color_Array;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Texture_Width,
        Texture_Height,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This sub-procedure sets up the left side *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
          DC_Left.Red := ( Bottom_LeftC.Red - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_LeftC.Blue - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_LeftC.Green - Top_LeftC.Green ) * Value;
          DC_Left.Alpha := Float_Zero;
        End;

     (* This sub-procedure sets up the right side *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
          DC_Right.Red := ( Bottom_RightC.Red - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_RightC.Blue - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_RightC.Green - Top_RightC.Green ) * Value;
          DC_Right.Alpha := Float_Zero;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Colored_Texture_Panel := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Top_LeftC.Red := R_Array[ 0 ];
        Top_LeftC.Blue := B_Array[ 0 ];
        Top_LeftC.Green := G_Array[ 0 ];
        Top_LeftC.Alpha := Float_Zero;
        Top_RightC := Top_LeftC;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Top_RightC.Red := R_Array[ TIndex ];
                  Top_RightC.Blue := B_Array[ TIndex ];
                  Top_RightC.Green := G_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Top_LeftC.Red := R_Array[ TIndex ];
                      Top_LeftC.Blue := B_Array[ TIndex ];
                      Top_LeftC.Green := G_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_LeftC.Red := R_Array[ BIndex ];
        Bottom_LeftC.Blue := B_Array[ BIndex ];
        Bottom_LeftC.Green := G_Array[ BIndex ];
        Bottom_LeftC.Alpha := 0;
        Bottom_RightC := Bottom_LeftC;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ), Top_Right_Y,
                         Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Colored_Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Bottom_LeftC.Red := R_Array[ Indexer ];
              Bottom_LeftC.Blue := B_Array[ Indexer ];
              Bottom_LeftC.Green := G_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Colored_Texture_Panel := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Bottom_RightC.Red := R_Array[ Indexer ];
              Bottom_RightC.Blue := B_Array[ Indexer ];
              Bottom_RightC.Green := G_Array[ Indexer ];
              Inc( Right.Where );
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
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Initalize varibles }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Data.My_CLeft.Alpha := Float_Zero;
        Data.My_CRight.Alpha := Float_Zero;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  Mov EAx, $7FFFFFFF
                  MovUPS Xmm1, Top_LeftC
                  MovD Xmm0, EAx
                  MovUPS Xmm2, Top_RightC
                  ShufPS Xmm0, Xmm0, 0
                  AndPS Xmm1, Xmm0
                  AndPS Xmm2, Xmm0
                  MovUPS Data.My_CLeft, Xmm1
                  MovUPS Data.My_CRight, Xmm2
                End [ 'EAx', 'Xmm0', 'Xmm1', 'Xmm2' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$Else}
                Asm
                  FInit
                 { Data.My_CLeft.Red := Abs( Top_LeftC.Red ) }
                  FLd Top_LeftC.Red
                  FAbs
                  FStP Data.My_CLeft.Red
                 { Data.My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                  FLd Top_LeftC.Blue
                  FAbs
                  FStP Data.My_CLeft.Blue
                 { Data.My_CLeft.Green := Abs( Top_LeftC.Green ) }
                  FLd Top_LeftC.Green
                  FAbs
                  FStP Data.My_CLeft.Green
                 { Data.My_CRight.Red := Abs( Top_RightC.Red ) }
                  FLd Top_RightC.Red
                  FAbs
                  FStP Data.My_CRight.Red
                 { Data.My_CRight.Blue := Abs( Top_RightC.Blue ) }
                  FLd Top_RightC.Blue
                  FAbs
                  FStP Data.My_CRight.Blue
                 { Data.My_CRight.Green := Abs( Top_RightC.Green ) }
                  FLd Top_RightC.Green
                  FAbs
                  FStP Data.My_CRight.Green
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfnDef VFP}
                Asm
                 (* Data.My_CLeft.Red := Abs( Top_LeftC.Red ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_CLeft.Blue := Abs( Top_LeftC.Blue ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_CLeft.Green := Abs( Top_LeftC.Green ) *)
                  FLdS S2, Top_LeftC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FStS S0, Data.My_CLeft.Red
                  FStS S1, Data.My_CLeft.Blue
                  FStS S2, Data.My_CLeft.Green
                 (* Data.My_CRight.Red := Abs( Top_RightC.Red ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_CRight.Blue := Abs( Top_RightC.Blue ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_CRight.Green := Abs( Top_RightC.Green ) *)
                  FLdS S2, Top_RightC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FStS S0, Data.My_CRight.Red
                  FStS S1, Data.My_CRight.Blue
                  FStS S2, Data.My_CRight.Green
                End [ 'S0', 'S1', 'S2' ];
               {$Else}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-q ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S, V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S, V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_CLeft
                  StR Q1, Data.My_CRight
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S4, Top_RightC.Red
                  LdR S5, Top_RightC.Blue
                  LdR S6, Top_RightC.Green
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S4, S4
                  FAbs S5, S5
                  FAbs S6, S6
                  StR S0, Data.My_CLeft.Red
                  StR S1, Data.My_CLeft.Blue
                  StR S2, Data.My_CLeft.Green
                  StR S4, Data.My_CRight.Red
                  StR S5, Data.My_CRight.Blue
                  StR S6, Data.My_CRight.Green
                End [ 'S0', 'S1', 'S2', 'S4', 'S5', 'S6' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Colored_Texture_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Prepare for the next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.Our_Right, Xmm2
            Add Data.My_Index, EAx
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm0, Top_LeftC
            MovUPS Xmm1, DC_Left
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, DC_Right
            AddPS Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPS Top_LeftC, Xmm0
            MovUPS Top_RightC, Xmm2
           { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm0, Data.My_LeftT
            MovUPD Xmm1, D_LeftT
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.My_LeftT, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Inc( Top_Right_Y ) }
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd D_Left.X
            Add Data.My_Index, EAx
            FAdd Data.Our_Left.X
            FStP Data.Our_Left.X
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            FLd DC_Left.Red
            FAdd Top_LeftC.Red
            FStP Top_LeftC.Red
           { Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue }
            FLd DC_Left.Blue
            FAdd Top_LeftC.Blue
            FStP Top_LeftC.Blue
           { Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green }
            FLd DC_Left.Green
            FAdd Top_LeftC.Green
            FStP Top_LeftC.Green
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd D_LeftT.I
            FAdd Data.My_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd D_LeftT.J
            FAdd Data.My_LeftT.J
            FStP Data.My_LeftT.J
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd D_Left.V
            FAdd Data.Our_Left.V
            FStP Data.Our_Left.V
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd D_Right.X
            FAdd Data.Our_Right.X
            FStP Data.Our_Right.X
           { Top_RightC.Red := Top_RightC.Red + DC_Right.Red }
            FLd DC_Right.Red
            FAdd Top_RightC.Red
            FStP Top_RightC.Red
           { Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue }
            FLd DC_Right.Blue
            FAdd Top_RightC.Blue
            FStP Top_RightC.Blue
           { Top_RightC.Green := Top_RightC.Green + DC_Right.Green }
            FLd DC_Right.Green
            FAdd Top_RightC.Green
            FStP Top_RightC.Green
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            FLd D_RightT.I
            FAdd Data.My_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd D_RightT.J
            FAdd Data.My_RightT.J
            FStP Data.My_RightT.J
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd D_Right.V
            FAdd Data.Our_Right.V
            FStP Data.Our_Right.V
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
            FWait
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
            FLdS S4, DC_Left.Red
            FLdS S5, DC_Left.Blue
            FLdS S6, DC_Left.Green
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
            FLdS S4, DC_Right.Red
            FLdS S5, DC_Right.Blue
            FLdS S6, DC_Right.Green
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-r ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            LdR S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            LdR S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            LdR S2, Top_LeftC.Green
            LdR S4, DC_Left.Red
            LdR S5, DC_Left.Blue
            LdR S6, DC_Left.Green
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            LdR S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            LdR S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            LdR S2, Top_RightC.Green
            LdR S4, DC_Right.Red
            LdR S5, DC_Right.Blue
            LdR S6, DC_Right.Green
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            StR S0, Top_RightC.Red
            StR S1, Top_RightC.Blue
            StR S2, Top_RightC.Green
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, D_LeftT
            LdP D2, D3, Data.My_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, D_RightT
            LdP D6, D7, Data.My_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
          End [ 'W0', 'W1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Colored_Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftC.Red := R_Array[ Indexer ];
                      Bottom_LeftC.Blue := B_Array[ Indexer ];
                      Bottom_LeftC.Green := G_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Colored_Texture_Panel := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightC.Red := R_Array[ Indexer ];
                      Bottom_RightC.Blue := B_Array[ Indexer ];
                      Bottom_RightC.Green := G_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Texture panel type - Colored texture panel depth.

    This function draws a perspective corrected colored
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.Colored_Texture_Panel_Depth( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                             Const Z_Array: Pass_Real_Type; Var I_Array,
                                                             J_Array: Pass_Integer_Type; Const R_Array, B_Array,
                                                             G_Array: Pass_Byte_Type; Points: ShortInt;
                                                             Line, Line_Total: Word; Far_Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.Colored_Texture_Panel_Depth';
      Var
        D_Left,
        D_Right,
        Bottom_Left,
        Bottom_Right: Side_Record_Type;
        D_LeftT,
        D_RightT,
        Bottom_LeftT,
        Bottom_RightT: Texture_Record_Type;
        Data: Pass_Data_Type;
        Top_Left_Z,
        Top_Right_Z: Precision_Type;
        DC_Left,
        DC_Right,
        Top_LeftC,
        Top_RightC: Single_Color_Array;
        Bottom_Left_Z,
        Bottom_Right_Z: Single;
        Bottom_LeftC,
        Bottom_RightC: Integer_Color_Array;
        X,
        Dy_Left,
        Dy_Right,
        Top_Left_Y,
        Top_Right_Y,
        Texture_Width,
        Texture_Height,
        Bottom_Left_X,
        Bottom_Left_Y,
        Bottom_Right_X,
        Bottom_Right_Y: LongInt;
        Left,
        Right: Edges_Type;
        BIndex,
        TIndex,
        Indexer,
        Current_Line: Word_Type;

     (* This routine sets up for the left edge *)
      Procedure Left_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Left;
          D_Left.X := ( Bottom_Left_X - Data.Our_Left.X ) * Value;
          D_Left.V := ( Bottom_Left.V - Data.Our_Left.V ) * Value;
          D_LeftT.I := ( Bottom_LeftT.I - Data.My_LeftT.I ) * Value;
          D_LeftT.J := ( Bottom_LeftT.J - Data.My_LeftT.J ) * Value;
          DC_Left.Red := ( Bottom_LeftC.Red - Top_LeftC.Red ) * Value;
          DC_Left.Blue := ( Bottom_LeftC.Blue - Top_LeftC.Blue ) * Value;
          DC_Left.Green := ( Bottom_LeftC.Green - Top_LeftC.Green ) * Value;
          DC_Left.Alpha := Float_Zero;
        End;

     (* This routine sets up for the right edge *)
      Procedure Right_Side;
        Var
          Value: Precision_Type;
        Begin
          Value := 1.0 / Dy_Right;
          D_Right.X := ( Bottom_Right_X - Data.Our_Right.X ) * Value;
          D_Right.V := ( Bottom_Right.V - Data.Our_Right.V ) * Value;
          D_RightT.I := ( Bottom_RightT.I - Data.My_RightT.I ) * Value;
          D_RightT.J := ( Bottom_RightT.J - Data.My_RightT.J ) * Value;
          DC_Right.Red := ( Bottom_RightC.Red - Top_RightC.Red ) * Value;
          DC_Right.Blue := ( Bottom_RightC.Blue - Top_RightC.Blue ) * Value;
          DC_Right.Green := ( Bottom_RightC.Green - Top_RightC.Green ) * Value;
          DC_Right.Alpha := Float_Zero;
        End;

      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Colored_Texture_Panel_Depth := 0;
       { Initialize values }
        Current_Line := 1;
        Data.Image_Width := X_Area;
        Data.Image_Height := Y_Area;
        Top_Left_Y := Y_Array[ 0 ];
        Top_Right_Y := Top_Left_Y;
       { Now clip the panel if out of bounds }
        If ( Top_Left_Y > Data.Image_Height ) or ( Y_Array[ Pred( Points ) ] < 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, out of bounds' );
             {$EndIf}
              Exit;
            End;
        For Indexer := 0 to Pred( Points ) do
          If Z_Array[ Indexer ] <= 0.0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, Z_Array error' );
               {$EndIf}
                Exit;
              End;
       { Set up predefined texture limits }
        Texture_Width := Texture.X_Area;
        Texture_Height := Texture.Y_Area;
       { Clamp the texture points to the limits }
        Clamp_Points( I_Array, J_Array, Points, Texture_Width, Texture_Height );
       { Now set up the top coordinates }
        TIndex := 1;
        Data.Our_Left.X := X_Array[ 0 ];
        Data.Our_Right.X := Data.Our_Left.X;
        Top_Left_Z := Z_Array[ 0 ];
        Top_Right_Z := Top_Left_Z;
        Data.My_LeftT.I := I_Array[ 0 ];
        Data.My_LeftT.J := J_Array[ 0 ];
        Data.My_RightT := Data.My_LeftT;
        Top_LeftC.Red := R_Array[ 0 ];
        Top_LeftC.Blue := B_Array[ 0 ];
        Top_LeftC.Green := G_Array[ 0 ];
        Top_LeftC.Alpha := Float_Zero;
        Top_RightC := Top_LeftC;
        While ( TIndex < Points ) and ( Y_Array[ TIndex ] = Top_Left_Y ) do
          Begin
            X := X_Array[ TIndex ];
            If X < Data.Our_Right.X
              then
                Begin
                  Data.Our_Right.X := X;
                  Top_Right_Y := Y_Array[ TIndex ];
                  Top_Right_Z := Z_Array[ TIndex ];
                  Data.My_RightT.I := I_Array[ TIndex ];
                  Data.My_RightT.J := J_Array[ TIndex ];
                  Top_RightC.Red := R_Array[ TIndex ];
                  Top_RightC.Blue := B_Array[ TIndex ];
                  Top_RightC.Green := G_Array[ TIndex ];
                End
              else
                If X > Data.Our_Left.X
                  then
                    Begin
                      Data.Our_Left.X := X;
                      Top_Left_Y := Y_Array[ TIndex ];
                      Top_Left_Z := Z_Array[ TIndex ];
                      Data.My_LeftT.I := I_Array[ TIndex ];
                      Data.My_LeftT.J := J_Array[ TIndex ];
                      Top_LeftC.Red := R_Array[ TIndex ];
                      Top_LeftC.Blue := B_Array[ TIndex ];
                      Top_LeftC.Green := G_Array[ TIndex ];
                    End;
            Inc( TIndex );
          End;
       { Now set up the bottom coordinates }
        BIndex := Pred( Points );
        Bottom_LeftC.Red := R_Array[ BIndex ];
        Bottom_LeftC.Blue := B_Array[ BIndex ];
        Bottom_LeftC.Green := G_Array[ BIndex ];
        Bottom_LeftC.Alpha := 0;
        Bottom_RightC := Bottom_LeftC;
        Bottom_Left_X := X_Array[ BIndex ];
        Bottom_Right_X := Bottom_Left_X;
        Bottom_Left_Y := Y_Array[ BIndex ];
        Bottom_Right_Y := Bottom_Left_Y;
        Bottom_Left_Z := Z_Array[ BIndex ];
        Bottom_Right_Z := Bottom_Left_Z;
        Bottom_LeftT.I := I_Array[ BIndex ];
        Bottom_LeftT.J := J_Array[ BIndex ];
        Bottom_RightT := Bottom_LeftT;
        Dec( BIndex );
       { Determine which sides the other points are on and set things up }
        Determine_Sides( Left, Right, X_Array, Y_Array, Points, BIndex, TIndex,
                         Trunc( Data.Our_Left.X ), Top_Left_Y, Trunc( Data.Our_Right.X ),
                         Top_Right_Y, Bottom_Left_X, Bottom_Left_Y, Bottom_Right_X, Bottom_RIght_Y );
       { Now set up the bottoms for the first loop }
        If Left.Edges > 1
          then
            Begin
              Indexer := Left.Points[ Left.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Colored_Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Left_X := X_Array[ Indexer ];
              Bottom_Left_Y := Y_Array[ Indexer ];
              Bottom_Left_Z := Z_Array[ Indexer ];
              Bottom_LeftT.I := I_Array[ Indexer ];
              Bottom_LeftT.J := J_Array[ Indexer ];
              Bottom_LeftC.Red := R_Array[ Indexer ];
              Bottom_LeftC.Blue := B_Array[ Indexer ];
              Bottom_LeftC.Green := G_Array[ Indexer ];
              Inc( Left.Where );
            End;
        If Right.Edges > 1
          then
            Begin
              Indexer := Right.Points[ Right.Where ];
             {$IfDef Debug}
              If Indexer >= Points
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': Indexer range check error' );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                   {$EndIf}
                    Colored_Texture_Panel_Depth := Out_Of_Range;
                    Exit;
                  End;
             {$EndIf} {Debug}
              Bottom_Right_X := X_Array[ Indexer ];
              Bottom_Right_Y := Y_Array[ Indexer ];
              Bottom_Right_Z := Z_Array[ Indexer ];
              Bottom_RightT.I := I_Array[ Indexer ];
              Bottom_RightT.J := J_Array[ Indexer ];
              Bottom_RightC.Red := R_Array[ Indexer ];
              Bottom_RightC.Blue := B_Array[ Indexer ];
              Bottom_RightC.Green := G_Array[ Indexer ];
              Inc( Right.Where );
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
        Bottom_Left.V := 1.0 / Bottom_Left_Z;
        Bottom_LeftT.I := Bottom_LeftT.I * Bottom_Left.V;
        Bottom_LeftT.J := Bottom_LeftT.J * Bottom_Left.V;
        Bottom_Right.V := 1.0 / Bottom_Right_Z;
        Bottom_RightT.I := Bottom_RightT.I * Bottom_Right.V;
        Bottom_RightT.J := Bottom_RightT.J * Bottom_Right.V;
        Data.Our_Left.V := 1.0 / Top_Left_Z;
        Data.My_LeftT.I := Data.My_LeftT.I * Data.Our_Left.V;
        Data.My_LeftT.J := Data.My_LeftT.J * Data.Our_Left.V;
        Data.Our_Right.V := 1.0 / Top_Right_Z;
        Data.My_RightT.I := Data.My_RightT.I * Data.Our_Right.V;
        Data.My_RightT.J := Data.My_RightT.J * Data.Our_Right.V;
        Left_Side;
        Right_Side;
       { New code to prevent overflow }
        If Top_Left_Y > Million
          then
            Data.My_Index := Million
          else
            If Top_Left_Y < -Million
              then
                Data.My_Index := -Million
              else
                Data.My_Index := Pred( Top_Left_Y ) * Data.Image_Width;
       { Initialize variables }
        Data.Area := Image_Area;
        Data.ZBuffer := ZBuffer;
        Data.Far_Color := Far_Color;
        Data.Texture := Texture.Image_Area;
        Data.Texture_Width := Texture_Width;
        Data.Texture_Height := Texture_Height;
        Data.My_CLeft.Alpha := Float_Zero;
        Data.My_CRight.Alpha := Float_Zero;
       { Draw the panel }
        Repeat
         { Draw the line }
          If ( Top_Left_Y > 0 ) and ( Top_Left_Y < Data.Image_Height ) and ( Current_Line = Line )
            then
              Begin
               {$IfDef AMD64}
                Asm
                  Mov EAx, $7FFFFFFF
                  MovUPS Xmm1, Top_LeftC
                  MovD Xmm0, EAx
                  MovUPS Xmm2, Top_RightC
                  ShufPS Xmm0, Xmm0, 0
                  AndPS Xmm1, Xmm0
                  AndPS Xmm2, Xmm0
                  MovUPS Data.My_CLeft, Xmm1
                  MovUPS Data.My_CRight, Xmm2
                End [ 'EAx', 'Xmm0', 'Xmm1', 'Xmm2' ];
               {$Else}
               {$IfDef Intel32}
               {$IfDef SpeedPascal}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$Else}
                Asm
                  FInit
                 { Data.My_CLeft.Red := Abs( Top_LeftC.Red ) }
                  FLd Top_LeftC.Red
                  FAbs
                  FStP Data.My_CLeft.Red
                 { Data.My_CLeft.Blue := Abs( Top_LeftC.Blue ) }
                  FLd Top_LeftC.Blue
                  FAbs
                  FStP Data.My_CLeft.Blue
                 { Data.My_CLeft.Green := Abs( Top_LeftC.Green ) }
                  FLd Top_LeftC.Green
                  FAbs
                  FStP Data.My_CLeft.Green
                 { Data.My_CRight.Red := Abs( Top_RightC.Red ) }
                  FLd Top_RightC.Red
                  FAbs
                  FStP Data.My_CRight.Red
                 { Data.My_CRight.Blue := Abs( Top_RightC.Blue ) }
                  FLd Top_RightC.Blue
                  FAbs
                  FStP Data.My_CRight.Blue
                 { Data.My_CRight.Green := Abs( Top_RightC.Green ) }
                  FLd Top_RightC.Green
                  FAbs
                  FStP Data.My_CRight.Green
                  FWait
                End;
               {$EndIf} {SP}
               {$Else}
               {$IfDef Arm32}
               {$IfDef VFP}
                Asm
                 (* Data.My_CLeft.Red := Abs( Top_LeftC.Red ) *)
                  FLdS S0, Top_LeftC.Red
                 (* Data.My_CLeft.Blue := Abs( Top_LeftC.Blue ) *)
                  FLdS S1, Top_LeftC.Blue
                 (* Data.My_CLeft.Green := Abs( Top_LeftC.Green ) *)
                  FLdS S2, Top_LeftC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FStS S0, Data.My_CLeft.Red
                  FStS S1, Data.My_CLeft.Blue
                  FStS S2, Data.My_CLeft.Green
                 (* Data.My_CRight.Red := Abs( Top_RightC.Red ) *)
                  FLdS S0, Top_RightC.Red
                 (* Data.My_CRight.Blue := Abs( Top_RightC.Blue ) *)
                  FLdS S1, Top_RightC.Blue
                 (* Data.My_CRight.Green := Abs( Top_RightC.Green ) *)
                  FLdS S2, Top_RightC.Green
                  FAbsS S0, S0
                  FAbsS S1, S1
                  FAbsS S2, S2
                  FStS S0, Data.My_CRight.Red
                  FStS S1, Data.My_CRight.Blue
                  FStS S2, Data.My_CRight.Green
                End [ 'S0', 'S1', 'S2' ];
               {$Else}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$EndIf} {VFP}
               {$Else}
               {$IfDef Arm64}
               {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-s ' );
                Asm
                  LdR Q0, Top_LeftC
                  LdR Q1, Top_RightC
                 {$IfDef Neon}
                  FAbs V0.4S, V0.4S
                  FAbs V1.4S, V1.4S
                 {$Else}
                  .Long 0x4EA0F800  (* FAbs V0.4S,V0.4S *)
                  .Long 0x4EA0F821  (* FAbs V1.4S,V1.4S *)
                 {$EndIf}
                  StR Q0, Data.My_CLeft
                  StR Q1, Data.My_CRight
                End [ 'Q0', 'Q1' ];
               {$Else}
                Asm
                  LdR S0, Top_LeftC.Red
                  LdR S1, Top_LeftC.Blue
                  LdR S2, Top_LeftC.Green
                  LdR S4, Top_RightC.Red
                  LdR S5, Top_RightC.Blue
                  LdR S6, Top_RightC.Green
                  FAbs S0, S0
                  FAbs S1, S1
                  FAbs S2, S2
                  FAbs S4, S4
                  FAbs S5, S5
                  FAbs S6, S6
                  StR S0, Data.My_CLeft.Red
                  StR S1, Data.My_CLeft.Blue
                  StR S2, Data.My_CLeft.Green
                  StR S4, Data.My_CRight.Red
                  StR S5, Data.My_CRight.Blue
                  StR S6, Data.My_CRight.Green
                End [ 'S0', 'S1', 'S2', 'S4', 'S5', 'S6' ];
               {$EndIf} {Faster}
               {$Else}
                Data.My_CLeft.Red := Abs( Top_LeftC.Red );
                Data.My_CLeft.Blue := Abs( Top_LeftC.Blue );
                Data.My_CLeft.Green := Abs( Top_LeftC.Green );
                Data.My_CRight.Red := Abs( Top_RightC.Red );
                Data.My_CRight.Blue := Abs( Top_RightC.Blue );
                Data.My_CRight.Green := Abs( Top_RightC.Green );
               {$EndIf} {Arm64}
               {$EndIf} {Arm32}
               {$EndIf} {Intel32}
               {$EndIf} {AMD64}
                Draw_Colored_Texture_Depth_Line( Data );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         { Set up for next line }
         {$IfDef Optimize}
         {$IfDef AMD64}
          Asm
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.? := Data.Our_Left.? + D_Left.? }
            MovUPD Xmm0, Data.Our_Left
            MovUPD Xmm1, D_Left
           { Data.My_RightT.? := Data.My_RightT.? + D_RightT.? }
            MovUPD Xmm2, Data.My_RightT
            MovUPD Xmm3, D_RightT
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            Add Data.My_Index, EAx
            MovUPD Data.Our_Left, Xmm0
            MovUPD Data.My_RightT, Xmm2
           { Top_LeftC.? := Top_LeftC.? + DC_Left.? }
            MovUPS Xmm0, Top_LeftC
            MovUPS Xmm1, DC_Left
           { Top_RightC.? := Top_RightC.? + DC_Right.? }
            MovUPS Xmm2, Top_RightC
            MovUPS Xmm3, DC_Right
            AddPS Xmm0, Xmm1
            AddPS Xmm2, Xmm3
            MovUPS Top_LeftC, Xmm0
            MovUPS Top_RightC, Xmm2
           { Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? }
            MovUPD Xmm0, Data.My_LeftT
            MovUPD Xmm1, D_LeftT
           { Data.Our_Right.? := Data.Our_Right.? + D_Right.? }
            MovUPD Xmm2, Data.Our_Right
            MovUPD Xmm3, D_Right
            AddPD Xmm0, Xmm1
            AddPD Xmm2, Xmm3
            MovUPD Data.My_LeftT, Xmm0
            MovUPD Data.Our_Right, Xmm2
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
          End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
         {$Else}
         {$IfDef Intel32}
         {$IfDef SpeedPascal}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$Else}
          Asm
            Push EAx
           { Inc( Data.My_Index, Data.Image_Width ) }
            Mov EAx, Data.Image_Width
           { Data.Our_Left.X := Data.Our_Left.X + D_Left.X }
            FLd Data.Our_Left.X
            Add Data.My_Index, EAx
            FAdd D_Left.X
            FStP Data.Our_Left.X
           { Data.Our_Left.V := Data.Our_Left.V + D_Left.V }
            FLd Data.Our_Left.V
            FAdd D_Left.V
            FStP Data.Our_Left.V
           { Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I }
            FLd Data.My_LeftT.I
            FAdd D_LeftT.I
            FStP Data.My_LeftT.I
           { Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J }
            FLd Data.My_LeftT.J
            FAdd D_LeftT.J
            FStP Data.My_LeftT.J
           { Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red }
            Fld Top_LeftC.Red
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
           { Data.Our_Right.X := Data.Our_Right.X + D_Right.X }
            FLd Data.Our_Right.X
            FAdd D_Right.X
            FStP Data.Our_Right.X
           { Data.Our_Right.V := Data.Our_Right.V + D_Right.V }
            FLd Data.Our_Right.V
            FAdd D_Right.V
            FStP Data.Our_Right.V
           { Data.My_RightT.I := Data.My_RightT.I + D_RightT.I }
            Fld Data.My_RightT.I
            FAdd D_RightT.I
            FStP Data.My_RightT.I
           { Data.My_RightT.J := Data.My_RightT.J + D_RightT.J }
            FLd Data.My_RightT.J
            FAdd D_RightT.J
            FStP Data.My_RightT.J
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
           { Inc( Top_Left_Y ) }
            Inc Top_Left_Y
           { Inc( Top_Right_Y ) }
            Inc Top_Right_Y
            Pop EAx
          End;
         {$EndIf} {SP}
         {$Else}
         {$IfDef Arm32}
         {$IfDef VFP}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR R0, Data.My_Index
            LdR R1, Data.Image_Width
            Add R0, R0, R1
            StR R0, Data.My_Index
           (* Data.Our_Left.X := Data.Our_Left.X + D_Left.X *)
            FLdD D0, D_Left.X
           (* Data.Our_Left.V := Data.Our_Left.V + D_Left.V *)
            FLdD D1, D_Left.V
            FLdD D2, Data.Our_Left.X
            FLdD D3, Data.Our_Left.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Left.X
            FStD D1, Data.Our_Left.V
           (* Data.Our_Right.X := Data.Our_Right.X + D_Right.X *)
            FLdD D0, D_Right.X
           (* Data.Our_Right.V := Data.Our_Right.V + D_Right.V *)
            FLdD D1, D_Right.V
            FLdD D2, Data.Our_Right.X
            FLdD D3, Data.Our_Right.V
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.Our_Right.X
            FStD D1, Data.Our_Right.V
           (* Inc( Top_Left_Y ) *)
            LdR R0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR R1, Top_Right_Y
            Add R0, R0, #1
            Add R1, R1, #1
            StR R0, Top_Left_Y
            StR R1, Top_Right_Y
           (* Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I *)
            FLdD D0, Data.My_LeftT.I
           (* Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J *)
            FLdD D1, Data.My_LeftT.J
            FLdD D2, D_LeftT.I
            FLdD D3, D_LeftT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_LeftT.I
            FStD D1, Data.My_LeftT.J
           (* Data.My_RightT.I := Data.My_RightT.I + D_RightT.I *)
            FLdD D0, Data.My_RightT.I
           (* Data.My_RightT.J := Data.My_RightT.J + D_RightT.J *)
            FLdD D1, Data.My_RightT.J
            FLdD D2, D_RightT.I
            FLdD D3, D_RightT.J
            FAddD D0, D0, D2
            FAddD D1, D1, D3
            FStD D0, Data.My_RightT.I
            FStD D1, Data.My_RightT.J
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            FLdS S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            FLdS S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            FLdS S2, Top_LeftC.Green
            FLdS S4, DC_Left.Red
            FLdS S5, DC_Left.Blue
            FLdS S6, DC_Left.Green
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FStS S0, Top_LeftC.Red
            FStS S1, Top_LeftC.Blue
            FStS S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            FLdS S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            FLdS S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            FLdS S2, Top_RightC.Green
            FLdS S4, DC_Right.Red
            FLdS S5, DC_Right.Blue
            FLdS S6, DC_Right.Green
            FAddS S0, S0, S4
            FAddS S1, S1, S5
            FAddS S2, S2, S6
            FStS S0, Top_RightC.Red
            FStS S1, Top_RightC.Blue
            FStS S2, Top_RightC.Green
          End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {VFP}
         {$Else}
         {$IfDef Arm64}
         {$IfDef Faster}
{Untested alpha code}
Write( 'TPnlTxtT-t ' );
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdR Q0, Data.Our_Left
            LdR Q1, D_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdR Q2, Data.Our_Right
            LdR Q3, D_Right
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.Our_Left
            StR Q2, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdR Q0, Data.My_LeftT
            LdR Q1, D_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdR Q2, Data.My_RightT
            LdR Q3, D_RightT
           {$IfDef Neon}
            FAdd V0.2D, V0.2D, V1.2D
            FAdd V2.2D, V2.2D, V3.2D
           {$Else}
            .Long 0x4E61D400  (* FAdd V0.2D,V0.2D,V1.2D *)
            .Long 0x4E63D442  (* FAdd V2.2D,V2.2D,V3.2D *)
           {$EndIf}
            StR Q0, Data.My_LeftT
            StR Q2, Data.My_RightT
           (* Top_LeftC.? := Top_LeftC.? + DC_Left.? *)
            LdR Q0, Top_LeftC
            LdR Q1, DC_Left
           (* Top_RightC.? := Top_RightC.? + DC_Right.? *)
            LdR Q2, Top_RightC
            LdR Q3, DC_Right
           {$IfDef Neon}
            FAdd V0.4S, V0.4S, V1.4S
            FAdd V2.4S, V2.4S, V3.4S
           {$Else}
            .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
            .Long 0x4E23D442  (* FAdd V2.4S,V2.4S,V3.4S *)
           {$EndIf}
            StR Q0, Top_LeftC
            StR Q2, Top_RightC
          End [ 'W0', 'W1', 'Q0', 'Q1', 'Q2', 'Q3' ];
         {$Else}
          Asm
           (* Inc( Data.My_Index, Data.Image_Width ) *)
            LdR W0, Data.My_Index
            LdR W1, Data.Image_Width
            Add W0, W0, W1
            StR W0, Data.My_Index
           (* Data.Our_Left.? := Data.Our_Left.? + D_Left.? *)
            LdP D0, D1, D_Left
            LdP D2, D3, Data.Our_Left
           (* Data.Our_Right.? := Data.Our_Right.? + D_Right.? *)
            LdP D4, D5, D_Right
            LdP D6, D7, Data.Our_Right
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.Our_Left
            StP D4, D5, Data.Our_Right
           (* Inc( Top_Left_Y ) *)
            LdR W0, Top_Left_Y
           (* Inc( Top_Right_Y ) *)
            LdR W1, Top_Right_Y
            Add W0, W0, #1
            Add W1, W1, #1
            StR W0, Top_Left_Y
            StR W1, Top_Right_Y
           (* Data.My_LeftT.? := Data.My_LeftT.? + D_LeftT.? *)
            LdP D0, D1, D_LeftT
            LdP D2, D3, Data.My_LeftT
           (* Data.My_RightT.? := Data.My_RightT.? + D_RightT.? *)
            LdP D4, D5, D_RightT
            LdP D6, D7, Data.My_RightT
            FAdd D0, D0, D2
            FAdd D1, D1, D3
            FAdd D4, D4, D6
            FAdd D5, D5, D7
            StP D0, D1, Data.My_LeftT
            StP D4, D5, Data.My_RightT
           (* Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red *)
            LdR S0, Top_LeftC.Red
           (* Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue *)
            LdR S1, Top_LeftC.Blue
           (* Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green *)
            LdR S2, Top_LeftC.Green
            LdR S4, DC_Left.Red
            LdR S5, DC_Left.Blue
            LdR S6, DC_Left.Green
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            StR S0, Top_LeftC.Red
            StR S1, Top_LeftC.Blue
            StR S2, Top_LeftC.Green
           (* Top_RightC.Red := Top_RightC.Red + DC_Right.Red *)
            LdR S0, Top_RightC.Red
           (* Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue *)
            LdR S1, Top_RightC.Blue
           (* Top_RightC.Green := Top_RightC.Green + DC_Right.Green *)
            LdR S2, Top_RightC.Green
            LdR S4, DC_Right.Red
            LdR S5, DC_Right.Blue
            LdR S6, DC_Right.Green
            FAdd S0, S0, S4
            FAdd S1, S1, S5
            FAdd S2, S2, S6
            StR S0, Top_RightC.Red
            StR S1, Top_RightC.Blue
            StR S2, Top_RightC.Green
          End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'S0', 'S1', 'S2', 'S4', 'S5', 'S6' ];
         {$EndIf} {Faster}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Arm64}
         {$EndIf} {Arm32}
         {$EndIf} {Intel32}
         {$EndIf} {AMD64}
         {$Else}
          Inc( Data.My_Index, Data.Image_Width );
          Data.Our_Left.X := Data.Our_Left.X + D_Left.X;
          Data.My_LeftT.I := Data.My_LeftT.I + D_LeftT.I;
          Data.My_LeftT.J := Data.My_LeftT.J + D_LeftT.J;
          Data.Our_Left.V := Data.Our_Left.V + D_Left.V;
          Top_LeftC.Red := Top_LeftC.Red + DC_Left.Red;
          Top_LeftC.Blue := Top_LeftC.Blue + DC_Left.Blue;
          Top_LeftC.Green := Top_LeftC.Green + DC_Left.Green;
          Data.Our_Right.X := Data.Our_Right.X + D_Right.X;
          Data.My_RightT.I := Data.My_RightT.I + D_RightT.I;
          Data.My_RightT.J := Data.My_RightT.J + D_RightT.J;
          Data.Our_Right.V := Data.Our_Right.V + D_Right.V;
          Top_RightC.Red := Top_RightC.Red + DC_Right.Red;
          Top_RightC.Blue := Top_RightC.Blue + DC_Right.Blue;
          Top_RightC.Green := Top_RightC.Green + DC_Right.Green;
          Inc( Top_Left_Y );
          Inc( Top_Right_Y );
         {$EndIf} {Optimize}
          Dec( Dy_Left );
          If Dy_Left <= 0
            then
              Begin
                Dec( Left.Edges );
                If Left.Edges > 0
                  then
                    Begin
                      Indexer := Left.Points[ Left.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range  );
                           {$EndIf}
                            Colored_Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Left_X := X_Array[ Indexer ];
                      Bottom_Left_Y := Y_Array[ Indexer ];
                      Bottom_Left_Z := Z_Array[ Indexer ];
                      Bottom_Left.V := 1.0 / Bottom_Left_Z;
                      Bottom_LeftT.I := I_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftT.J := J_Array[ Indexer ] * Bottom_Left.V;
                      Bottom_LeftC.Red := R_Array[ Indexer ];
                      Bottom_LeftC.Blue := B_Array[ Indexer ];
                      Bottom_LeftC.Green := G_Array[ Indexer ];
                      Dy_Left := Bottom_Left_Y - Top_Left_Y;
                      If Dy_Left > 0
                        then
                          Left_Side;
                      Inc( Left.Where );
                    End;
              End;
          Dec( Dy_Right );
          If Dy_Right <= 0
            then
              Begin
                Dec( Right.Edges );
                If Right.Edges > 0
                  then
                    Begin
                      Indexer := Right.Points[ Right.Where ];
                     {$IfDef Debug}
                      If Indexer >= Points
                        then
                          Begin
                           {$IfDef Trace}
                            TWriteLn( Trace_File, Title + ': Indexer range check error' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'TPnlTxtT.' + Title + ': Indexer range check error', Out_Of_Range );
                           {$EndIf}
                            Colored_Texture_Panel_Depth := Out_Of_Range;
                            Exit;
                          End;
                     {$EndIf} {Debug}
                      Bottom_Right_X := X_Array[ Indexer ];
                      Bottom_Right_Y := Y_Array[ Indexer ];
                      Bottom_Right_Z := Z_Array[ Indexer ];
                      Bottom_Right.V := 1.0 / Bottom_Right_Z;
                      Bottom_RightT.I := I_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightT.J := J_Array[ Indexer ] * Bottom_Right.V;
                      Bottom_RightC.Red := R_Array[ Indexer ];
                      Bottom_RightC.Blue := B_Array[ Indexer ];
                      Bottom_RightC.Green := G_Array[ Indexer ];
                      Dy_Right := Bottom_Right_Y - Top_Right_Y;
                      If Dy_Right > 0
                        then
                          Right_Side;
                      Inc( Right.Where );
                    End;
              End;
        Until ( Top_Left_Y > Data.Image_Height ) or ( Left.Edges <= 0 ) or ( Right.Edges <= 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Texture panel type - Draw color panel.

    This procedure draws a perspective corrected
    color panel on the image surface.

*************************************************)

    Procedure Texture_Panel_Type.Draw_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                   Const Z_Array: Pass_Real_Type; Points: ShortInt; Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Color_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 1 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 1 ] )
          then
            Begin
              My_Result := Color_Panel( X_Array, Y_Array, Z_Array, Points, 1, 1, Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 1 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                DrawColor := Color;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Color_Panel_Thread,
                                            {$Else}
                                             @Color_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Color_Panel( X_Array, Y_Array, Z_Array, Points, Use_Threads, Use_Threads, Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw color panel depth.

    This procedure draws a perspective corrected color panel
    with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                         Const Z_Array: Pass_Real_Type; Points: ShortInt;
                                                         Color, Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Color_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 2 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 2 ] )
          then
            Begin
              My_Result := Color_Panel_Depth( X_Array, Y_Array, Z_Array, Points, 1, 1, Color, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exitng' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 2 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                DrawColor := Color;
                FarColor := Far_Color;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Color_Panel_Depth_Thread,
                                            {$Else}
                                             @Color_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Color_Panel_Depth( X_Array, Y_Array, Z_Array, Points, Use_Threads, Use_Threads, Color, Far_Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw gouraud panel.

    This procedure draws a perspective corrected gouraud
    color panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Panel( Const X_Array, Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                     Const S_Array: Pass_Byte_Type; Points: ShortInt; Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 3 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 3 ] )
          then
            Begin
              My_Result := Gouraud_Panel( X_Array, Y_Array, Z_Array, S_Array, Points, 1, 1, Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 3 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_R_Array := S_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                DrawColor := Color;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Panel_Thread,
                                            {$Else}
                                             @Gouraud_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Gouraud_Panel( X_Array, Y_Array, Z_Array, S_Array, Points, Use_Threads, Use_Threads, Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw Gouraud shaded panel with depth.

    This procedure draws a perspective corrected gouraud
    color panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                           Const Z_Array: Pass_Real_Type; Const S_Array: Pass_Byte_Type;
                                                           Points: ShortInt; Color, Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 4 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 4 ] )
          then
            Begin
              My_Result := Gouraud_Panel_Depth( X_Array, Y_Array, Z_Array, S_Array, Points, 1, 1, Color, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 4 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_R_Array := S_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                DrawColor := Color;
                FarColor := Far_Color;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Panel_Depth_Thread,
                                            {$Else}
                                             @Gouraud_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Gouraud_Panel_Depth( X_Array, Y_Array, Z_Array, S_Array, Points,
                                            Use_Threads, Use_Threads, Color, Far_Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw gouraud colored panel.

    This procedure draws a perspective corrected gouraud
    color panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                           Const Z_Array: Pass_Real_Type; Const R_Array,
                                                           B_Array, G_Array: Pass_Byte_Type; Points: ShortInt );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Color_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 5 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 5 ] )
          then
            Begin
              My_Result := Gouraud_Color_Panel( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points, 1, 1 );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 5 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_R_Array := R_Array;
                My_B_Array := B_Array;
                My_G_Array := G_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Color_Panel_Thread,
                                            {$Else}
                                             @Gouraud_Color_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title +  ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Gouraud_Color_Panel( X_Array, Y_Array, Z_Array, R_Array, B_Array,
                                            G_Array, Points, Use_Threads, Use_Threads );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw gouraud colored panel with depth.

    This procedure draws a perspective corrected gouraud
    color panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                 Const Z_Array: Pass_Real_Type; Const R_Array,
                                                                 B_Array, G_Array: Pass_Byte_Type;
                                                                 Points: ShortInt; Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Color_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 6 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 6 ] )
          then
            Begin
              My_Result := Gouraud_Color_Panel_Depth( X_Array, Y_Array, Z_Array, R_Array,
                                                      B_Array, G_Array, Points, 1, 1, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 6 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_R_Array := R_Array;
                My_B_Array := B_Array;
                My_G_Array := G_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                FarColor := Far_Color;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Color_Panel_Depth_Thread,
                                            {$Else}
                                             @Gouraud_Color_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
       { Work on the panel }
        Try
          My_Result := Gouraud_Color_Panel_Depth( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array,
                                                  Points, Use_Threads, Use_Threads, Far_Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw gouraud alpha colored panel.

    This procedure draws a perspective corrected gouraud
    color panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Full_Color_Panel( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                Const Z_Array: Pass_Real_Type;
                                                                Const Color_Array: Pass_Integer_Type; Points: ShortInt );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Full_Color_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 7 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 7 ] )
          then
            Begin
              My_Result := Gouraud_Full_Color_Panel( X_Array, Y_Array, Z_Array, Color_Array, Points, 1, 1 );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 7 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_Color_Array := Color_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Full_Color_Panel_Thread,
                                            {$Else}
                                             @Gouraud_Full_Color_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel with the others }
          My_Result := Gouraud_Full_Color_Panel( X_Array, Y_Array, Z_Array, Color_Array, Points, Use_Threads, Use_Threads );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw gouraud alpha colored panel with depth.

    This procedure draws a perspective corrected gouraud
    color panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Gouraud_Full_Color_Panel_Depth( Const X_Array, Y_Array: Pass_Integer_Type;
                                                                      Const Z_Array: Pass_Real_Type;
                                                                      Const Color_Array: Pass_Integer_Type;
                                                                      Points: ShortInt; Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Gouraud_Full_Color_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < cPanel_Height_Limit[ 8 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < cPanel_Width_Limit[ 8 ] )
          then
            Begin
              My_Result := Gouraud_Full_Color_Panel_Depth( X_Array, Y_Array, Z_Array, Color_Array, Points, 1, 1, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, cPanel_Height_Limit[ 8 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up for the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_Color_Array := Color_Array;
                FarColor := Far_Color;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the new task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Gouraud_Full_Color_Panel_Depth_Thread,
                                            {$Else}
                                             @Gouraud_Full_Color_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel with the others }
          My_Result := Gouraud_Full_Color_Panel_Depth( X_Array, Y_Array, Z_Array, Color_Array,
                                                       Points, Use_Threads, Use_Threads, Far_Color );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
        { Deallocate here }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw texture panel.

    This procedure draws a perspective corrected textured
    panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Texture_Panel( Texture: Image_Type; Const X_Array,
                                                     Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                     Var I_Array, J_Array: Pass_Integer_Type; Points: ShortInt );
      Const
        Title = 'Texture_Panel_Type.Draw_Texture_Pane';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 1 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 1 ] )
          then
            Begin
              My_Result := Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, Points, 1, 1 );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 1 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Texture_Panel_Thread,
                                            {$Else}
                                             @Texture_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array,
                                      J_Array, Points, Use_Threads, Use_Threads );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Texture_Panel error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw texture panel depth.

    This procedure draws a perspective corrected textured
    panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                           Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                           Var I_Array, J_Array: Pass_Integer_Type;
                                                           Points: ShortInt; Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Texture_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 2 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 2 ] )
          then
            Begin
              My_Result := Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array,
                                                I_Array, J_Array, Points, 1, 1, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 2 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                FarColor := Far_Color;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Texture_Panel_Depth_Thread,
                                            {$Else}
                                             @Texture_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                            Points, Use_Threads, Use_Threads, Far_Color );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Texture_Panel_Depth error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw shaded texture panel.

    This procedure draws a perspective corrected shaded
    textured panel on the image surface.

***********************************************************)


    Procedure Texture_Panel_Type.Draw_Shaded_Texture_Panel( Texture: Image_Type; Const X_Array,
                                                            Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                            Var I_Array, J_Array: Pass_Integer_Type;
                                                            Const S_Array: Pass_Byte_Type; Points: ShortInt );
      Const
        Title = 'Texture_Panel_Type.Draw_Shaded_Texture_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 3 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 3 ] )
          then
            Begin
              My_Result := Shaded_Texture_Panel( Texture, X_Array, Y_Array, Z_Array,
                                                 I_Array, J_Array, S_Array, Points, 1, 1 );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 3 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                My_R_Array := S_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Shaded_Texture_Panel_Thread,
                                            {$Else}
                                             @Shaded_Texture_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Shaded_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array,
                                             J_Array, S_Array, Points, Use_Threads, Use_Threads );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Shaded_Texture_Panel error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw shaded texture panel depth.

    This procedure draws a perspective corrected shaded
    textured panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Shaded_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                  Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                  Var I_Array, J_Array: Pass_Integer_Type;
                                                                  Const S_Array: Pass_Byte_Type;
                                                                  Points: ShortInt; Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Shaded_Texture_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 4 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 4 ] )
          then
            Begin
              My_Result := Shaded_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array,
                                                       J_Array, S_Array, Points, 1, 1, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 4 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                My_R_Array := S_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                FarColor := Far_Color;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Shaded_Texture_Panel_Depth_Thread,
                                            {$Else}
                                             @Shaded_Texture_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
       { Work on the panel }
        Try
          My_Result := Shaded_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                                   S_Array, Points, Use_Threads, Use_Threads, Far_Color );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Shaded_Texture_Panel_Depth error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw colored texture panel.

    This procedure draws a perspective corrected colored
    textured panel on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Colored_Texture_Panel( Texture: Image_Type; Const X_Array, Y_Array: Pass_Integer_Type;
                                                             Const Z_Array: Pass_Real_Type; Var I_Array,
                                                             J_Array: Pass_Integer_Type; Const R_Array, B_Array,
                                                             G_Array: Pass_Byte_Type; Points: ShortInt );
      Const
        Title = 'Texture_Panel_Type.Draw_Colored_Texture_Panel';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 5 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 5 ] )
          then
            Begin
              My_Result := Colored_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                                  R_Array, B_Array, G_Array, Points, 1, 1 );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 5 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                My_R_Array := R_Array;
                My_B_Array := B_Array;
                My_G_Array := G_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Colored_Texture_Panel_Thread,
                                            {$Else}
                                             @Colored_Texture_Panel_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Colored_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                              R_Array, B_Array, G_Array, Points, Use_Threads, Use_Threads );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Colored_Texture_Panel error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture panel type - Draw colored texture panel depth.

    This procedure draws a perspective corrected colored
    textured panel with depth on the image surface.

***********************************************************)

    Procedure Texture_Panel_Type.Draw_Colored_Texture_Panel_Depth( Texture: Image_Type; Const X_Array,
                                                                   Y_Array: Pass_Integer_Type; Const Z_Array: Pass_Real_Type;
                                                                   Var I_Array, J_Array: Pass_Integer_Type;
                                                                   Const R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                                   Points: ShortInt; Far_Color: Image_Element );
      Const
        Title = 'Texture_Panel_Type.Draw_Colored_Texture_Panel_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Threads: Threads_Array_Type;
        Indexer,
        My_Result,
        Panel_Height: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Panel_Height := Get_Panel_Height( Y_Array, Points );
        If Single_Thread or ( NThreads = 1 ) or ( Panel_Height < tPanel_Height_Limit[ 6 ] ) or
           ( Get_Panel_Height( X_Array, Points ) < tPanel_Width_Limit[ 6 ] )
          then
            Begin
              My_Result := Colored_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                                        R_Array, B_Array, G_Array, Points, 1, 1, Far_Color );
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Panel_Height, tPanel_Height_Limit[ 6 ] );
       { Allocate memory here }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Start the threads }
        My_Result := Start_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Start_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Start_Thread_Array error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Assign the tasks }
        For Indexer := 1 to Pred( Use_Threads ) do
          Begin
           { Set up the task }
            With Thread_Data^.Data[ Indexer ] do
              Begin
                Identity := Identifier;
                Panel := @Self;
                My_Texture := @Texture;
                My_X_Array := X_Array;
                My_Y_Array := Y_Array;
                My_Z_Array := Z_Array;
                My_I_Array := I_Array;
                My_J_Array := J_Array;
                My_R_Array := R_Array;
                My_B_Array := B_Array;
                My_G_Array := G_Array;
                Number_Points := Points;
                Do_Line := Indexer;
                Total_Lines := Use_Threads;
                FarColor := Far_Color;
              End;
           { Start the task }
            My_Result := Thread_Assign_Task( Threads[ Indexer ],
                                            {$IfDef VirtualPascal}
                                             Colored_Texture_Panel_Depth_Thread,
                                            {$Else}
                                             @Colored_Texture_Panel_Depth_Thread,
                                            {$EndIf}
                                             @Thread_Data^.Data[ Indexer ], True );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'TPnlTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                 {$EndIf}
                End;
          End;
        Try
         { Work on the panel }
          My_Result := Colored_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array,
                                                    B_Array, G_Array, Points, Use_Threads, Use_Threads, Far_Color );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Colored_Texture_Panel_Depth error', My_Result );
               {$EndIf}
              End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Error_Dialog( 'TPnlTxtT.' + Title + ': Exception Occured!', Exception_Occured );
         {$EndIf}
        End;
       { Finish all the threads }
        My_Result := Finish_Thread_Array( Threads, Pred( Use_Threads ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Finish_Thread_Array error', My_Result );
             {$EndIf}
            End;
       { Deallocate the memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.' + Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Texture Panel Type - Color Panel.

    This procedure draws the panel in the
    specified color on the image.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.ColorPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                            Points: ShortInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ColorPanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort1_F( X_Array, Y_Array, Z_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements1_F( X_Array, Y_Array, Z_Array, Points );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              ColorPanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Color_Panel( X_Array, Y_Array, Z_Array, Points, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        ColorPanel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Color Panel with Depth.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.ColorPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                 Points: ShortInt; Color, Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ColorPanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort1_F( X_Array, Y_Array, Z_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements1_F( X_Array, Y_Array, Z_Array, Points );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              ColorPanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Color_Panel_Depth( X_Array, Y_Array, Z_Array, Points, Color, Background );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        ColorPanelDepth := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Texture Panel Type - Gouraud Panel.

    This procedure draws the panel in the
    specified color on the image.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.GouraudPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                              Var S_Array: Pass_Byte_Type; Points: ShortInt; Color: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.GouraudPanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort2_F( X_Array, Y_Array, Z_Array, S_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements2_F( X_Array, Y_Array, Z_Array, S_Array, Points );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              GouraudPanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Panel( X_Array, Y_Array, Z_Array, S_Array, Points, Color );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        GouraudPanel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Gouraud Panel with Depth.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.GouraudPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type;
                                                   Var Z_Array: Pass_Real_Type; Var S_Array: Pass_Byte_Type;
                                                   Points: ShortInt; Color, Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.GouraudPanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort2_F( X_Array, Y_Array, Z_Array, S_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements2_F( X_Array, Y_Array, Z_Array, S_Array, Points );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              GouraudPanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Panel_Depth( X_Array, Y_Array, Z_Array, S_Array, Points, Color, Background );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        GouraudPanelDepth := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Gouraud Color Panel.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.GouraudColorPanel( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                   Var R_Array, B_Array, G_Array: Pass_Byte_Type; Points: ShortInt ): LongInt;
      Const
        Title = 'Texture_Panel_Type.GouraudColorPanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              GouraudColorPanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Color_Panel( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        GouraudColorPanel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Gouraud Color Panel with Depth.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.GouraudColorPanelDepth( Var X_Array, Y_Array: Pass_Integer_Type; Var Z_Array: Pass_Real_Type;
                                                        Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                        Points: ShortInt; Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.GouraudColorPanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements3_F( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       {$EndIf}
       { Lock the image }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              GouraudColorPanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Color_Panel_Depth( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points, Background );
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        GouraudColorPanelDepth := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Full Gouraud Panel.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.FullGouraudPanel( Var X_Array, Y_Array, C_Array: Pass_Integer_Type;
                                                  Var Z_Array: Pass_Real_Type; Points: ShortInt ): LongInt;
      Const
        Title = 'Texture_Panel_Type.FullGouraudPanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort7_F( X_Array, Y_Array, Z_Array, C_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements7_F( X_Array, Y_Array, Z_Array, C_Array, Points );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              FullGouraudPanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Full_Color_Panel( X_Array, Y_Array, Z_Array, C_Array, Points );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        FullGouraudPanel := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Texture Panel Type - Full Gouraud Panel with Depth.

    This procedure draws the panel in the specified color on
    the image.  It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Texture_Panel_Type.FullGouraudPanelDepth( Var X_Array, Y_Array, C_Array: Pass_Integer_Type;
                                                       Var Z_Array: Pass_Real_Type; Points: ShortInt;
                                                       Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.FullGouraudPanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort7_F( X_Array, Y_Array, Z_Array, C_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements7_F( X_Array, Y_Array, Z_Array, C_Array, Points );
       {$EndIf}
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              FullGouraudPanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Gouraud_Full_Color_Panel_Depth( X_Array, Y_Array, Z_Array, C_Array, Points, Background );
       { Release the structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        FullGouraudPanelDepth := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: Texture panel type - Texture Panel.

    This function draws a perspective corrected
    colored textured panel with depth on the image
    surface.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.TexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                              Var Z_Array: Pass_Real_Type; Points: ShortInt; Texture: Image_Type ): LongInt;
      Const
        Title = 'Texture_Panel_Type.TexturePanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              TexturePanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
       { Release first structure }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        TexturePanel := My_Result;
       { Release base structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              TexturePanel := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function: Texture panel type - Texture Panel with Depth.

    This function draws a perspective corrected colored
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.TexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                   Var Z_Array: Pass_Real_Type; Points: ShortInt;
                                                   Texture: Image_Type; Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.TexturePanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements4_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              TexturePanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, Points, Background );
       { Release first structure }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        TexturePanelDepth := My_Result;
       { Release base structure }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              TexturePanelDepth := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: Texture panel type - Shaded Texture Panel.

    This function draws a perspective corrected
    colored textured panel with depth on the image
    surface.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Texture_Panel_Type.ShadedTexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                    Var Z_Array: Pass_Real_Type; Var S_Array: Pass_Byte_Type;
                                                    Points: ShortInt; Texture: Image_Type ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ShadedTexturePanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              ShadedTexturePanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Shaded_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points );
       { Release the texture }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
        ShadedTexturePanel := My_Result;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              ShadedTexturePanel := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function: Texture panel type - Shaded Texture Panel with Depth.

    This function draws a perspective corrected colored
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.ShadedTexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                         Var Z_Array: Pass_Real_Type; Var S_Array: Pass_Byte_Type;
                                                         Points: ShortInt;
                                                         Texture: Image_Type; Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ShadedTexturePanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements5_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              ShadedTexturePanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Shaded_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points, Background );
       { Release the texture }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
        ShadedTexturePanelDepth := My_Result;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              ShadedTexturePanelDepth := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function: Texture panel type - Colored Texture Panel.

    This function draws a perspective corrected colored
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.ColoredTexturePanel( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                     Var Z_Array: Pass_Real_Type;
                                                     Var R_Array, B_Array, G_Array: Pass_Byte_Type;
                                                     Points: ShortInt; Texture: Image_Type ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ColoredTexturePanel';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              ColoredTexturePanel := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Colored_Texture_Panel( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, Points );
       { Release the texture }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
        ColoredTexturePanel := My_Result;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              ColoredTexturePanel := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function: Texture panel type - Colored Texture Panel with Depth.

    This function draws a perspective corrected colored
    textured panel with depth on the image surface.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Texture_Panel_Type.ColoredTexturePanelDepth( Var X_Array, Y_Array, I_Array, J_Array: Pass_Integer_Type;
                                                          Var Z_Array: Pass_Real_Type; Var R_Array, B_Array,
                                                          G_Array: Pass_Byte_Type; Points: ShortInt;
                                                          Texture: Image_Type; Background: Image_Element ): LongInt;
      Const
        Title = 'Texture_Panel_Type.ColoredTexturePanelDepth';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Sort the elements }
       {$IfDef Quick}
        Quick_Sort6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, 0, Pred( Points ) );
       {$Else}
        Sort_Elements6_F( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, Points );
       {$EndIf}
       { Lock the structures }
        My_Result := Reserve_With_Fast( Texture );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              ColoredTexturePanelDepth := My_Result;
              Exit;
            End;
       { Draw the panel }
        Draw_Colored_Texture_Panel_Depth( Texture, X_Array, Y_Array, Z_Array, I_Array, J_Array,
                                          R_Array, B_Array, G_Array, Points, Background );
       { Release the texture }
        My_Result := Texture.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Texture.Release_Fast error', My_Result );
             {$EndIf}
            End;
        ColoredTexturePanelDepth := My_Result;
       { Release the image }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
              ColoredTexturePanelDepth := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure deallocates the unit
    resources.

***************************************)

    Procedure UnInitialize;
      Var
        Block: Block_Pointer_Type;
        My_Result: LongInt;
      Begin
       { Restore the old exit procedure }
        ExitProc := Exit_Procedure;
       {$IfNDef SpeedPascal}
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'TPnlTxtT.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { End the unit semaphore }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Uninitialze exiting, End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TPnlTxtT.Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef PTrace}
              WriteOutInt( 'TPnlTxtT.Uninitialize exiting, End_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Empty the recycling bin }
        While Recycle_Bin <> Nil do
          Begin
            Block := Recycle_Bin;
            Recycle_Bin := Block^.Next;
           { Release the memory }
            Memory_Lock;
            Dispose( Block );
            Memory_Unlock;
          End;
       {$IfDef Trace}
        TDone( Trace_File, 'UnInitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'TPnlTxtT.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure: Initialize.

    This procedure sets up the values
    and semaphores for the unit's use.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize the recycle bin }
        Recycle_Bin := Nil;
       { Set up the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'TPnlTxtT.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'TPnlTxtT.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       { Adjust thread number }
        If NThreads > Maximum_Threads
          then
            NThreads := Maximum_Threads
          else
            If NThreads < 1
              then
                NThreads := 1;
       { Put new exit procedure in exit chain }
        Exit_Procedure := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'TPnlTxtT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'TPnlTxtT.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'TPnlTxtT started' );
   {$EndIf}
  End.



