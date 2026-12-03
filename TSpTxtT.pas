(*****************************************************************************

  Threaded Spheres Texture True Color
    Unit version 2.01

  This unit holds special routines designed to quickly draw 3-D spheres on the
    Z_buffered image plane using multiple threads.

  Purpose:
    3d graphics require very fast rendering routines that can quickly produce
    the needed image.  This unit attempts to render the given 3d spheres as
    quickly as possible while still maintaining accuracy and versitility.

  How it works:
    This unit draws panels on the given image plane by rendering them from top
    to bottom.  The panels are produced as quickly as possible to avoid any
    unnecessary delay caused by having to re-draw points already rendered.

  Features:
    As normal, image locking and unlocking is supported for multi-threading.
    Makes use of Integer variables where-ever possible for the best compromise
     of between speed and accuracy.
    Depth shading and light-source shading supported.
    Full support for transparency.

  Versions:
    1.00 - original version derived from Spheres Texture True Color.
    1.01 - Updated code for higher resolution / larger spheres.
    1.02 - Updated code for tracing.
    1.10 - Revised code to correct Z depth rendering problems.
    1.20 - Combined unit TSpClrT with this unit to eliminate redundancy.
    1.21 - Updated code to vary thread usage depending on size.
    1.22 - Updated code to improve FreePascal performance.
    1.23 - Minor update to code for the sake of FreePascal.
    1.24 - various changes for improving speed.
    1.30 - Updated unit to work with updated SpCoreT unit.
    1.31 - Revisions for faster performing code.
    1.32 - Alternations to use TCore unit.
    1.33 - Minor changes to assembler code for increased speed.
    1.34 - Altered code to work with altered SpCoreT unit.
    1.35 - Changed AMD 64-bit code for faster performance.
    1.36 - Added Arm 64-bit assembler code.
    2.00 - Altered code to use shading type object.
    2.01 - Optimized AMD/Intel assembler code.

  Notes:
    Functions pointers are needed to bypass a Free Pascal compiler bug where
    as any function can't assign itself as a parameter to another function
    whereas all the other compilers can.

  Authors:
    Paul Renaud - 2016-2024, 1999-2003.

  Dedication:
    To Mary, queen of the heavens.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 3.2.0+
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

Unit TSpTxtT;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      SpCoreT,
      ImgCoreT,
      ImgBaseT,
      ColorBse,
      MiscBase;

    Type
     { This defines the extention to the image type for drawing spheres }
      Sphere_Texture_Type = Object( Image_Type )
                              Function Color_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                     Color: Image_Element; Convex: Boolean ): LongInt;
                              Function Color_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                           Color, Far_Color: Image_Element; Convex: Boolean ): LongInt;
                              Function Depth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                  C_Z: Double; Color, Far_Color: Image_Element;
                                                                  Var Shader: Shading_Type; Convex: Boolean ): LongInt;
                              Function Depth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                    C_Z: Double; Color, Far_Color: Image_Element;
                                                                    Var Shader: Shading_Type; Convex: Boolean ): LongInt;
                              Function Bitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                      Var Bitmap: Image_Type; Convex: Boolean ): LongInt;
                              Function Depth_Bitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                   C_Z: Double; Far_Color: Image_Element;
                                                                   Var Bitmap: Image_Type; Var Shader: Shading_Type;
                                                                   Convex: Boolean ): LongInt;
                              Function Depth_Bitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                    C_Z: Double; Far_Color: Image_Element;
                                                                    Var Bitmap: Image_Type; Var Shader: Shading_Type;
                                                                    Convex: Boolean ): LongInt;
                             Private
                              Procedure Double_Bow_Color_Line( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                               My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                               Color: Image_Element; Convex: Boolean );
                              Procedure Double_Bow_Color_Line_Depth( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                                     My_YTop, My_MaxY: LongInt; C_Z: Single; Color,
                                                                     Far_Color: Image_Element; Convex: Boolean );
                              Procedure Double_Bow_Depth_Color_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                            My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                            C_Z: Single; Color, Far_Color: Image_Element;
                                                                            Var Shader: Shading_Type; Convex: Boolean );
                              Procedure Double_Bow_Depth_Colored_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                              My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                              C_Z: Single; Color, Far_Color: Image_Element;
                                                                              Var Shader: Shading_Type; Convex: Boolean );
                              Procedure Double_Bow_Bitmap_Line( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                                My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                                Var Bitmap: Image_Type; Convex: Boolean );
                              Procedure Double_Bow_Depth_Bitmap_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                             My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                             C_Z: Single; Far_Color: Image_Element;
                                                                             Var Bitmap: Image_Type;
                                                                             Var Shader: Shading_Type; Convex: Boolean );
                              Procedure Double_Bow_Depth_Bitmap_Colored_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius,
                                                                                     Z_Radius, My_YBottom, My_YTop,
                                                                                     My_MaxY: LongInt; C_Z: Single;
                                                                                     Far_Color: Image_Element;
                                                                                     Var Bitmap: Image_Type;
                                                                                     Var Shader: Shading_Type;
                                                                                     Convex: Boolean );
                              Function IColor_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                      C_Z: Double; Color: Image_Element;
                                                      Line, Line_Total: Word; Convex: Boolean ): LongInt;
                              Function IColor_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                            C_Z: Double; Color, Far_Color: Image_Element;
                                                            Line, Line_Total: Word; Convex: Boolean ): LongInt;
                              Function IDepth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                   C_Z: Double; Color, Far_Color: Image_Element;
                                                                   Var Shader: Shading_Type; Line, Line_Total: Word;
                                                                   Convex: Boolean ): LongInt;
                              Function IDepth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                                     C_Z: Double; Color, Far_Color: Image_Element;
                                                                     Var Shader: Shading_Type; Line, Line_Total: Word;
                                                                     Convex: Boolean ): LongInt;
                              Function IBitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                       C_Z: Double; Var Bitmap: Image_Type;
                                                       Line, Line_Total: Word; Convex: Boolean ): LongInt;
                              Function IBitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                              C_Z: Double; Far_Color: Image_Element;
                                                              Var Bitmap: Image_Type; Var Shader: Shading_Type;
                                                              Line, Line_Total: Word; Convex: Boolean ): LongInt;
                              Function IBitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                               C_Z: Double; Far_Color: Image_Element;
                                                               Var Bitmap: Image_Type; Var Shader: Shading_Type;
                                                               Line, Line_Total: Word; Convex: Boolean ): LongInt;
                            End;

{----------------------------------------------------------------------------}

  Implementation

   { This generates alternative faster code }
    {$UnDef Optimize}
    {$Define Optimize}

   { This generates alternative AMD64 code }
    {$UnDef Faster}
    {$Define Faster}

   { This generates alternative AMD64 code }
    {$UnDef Faster1}
    {$Define Faster1}

   { This generates alternative Arm64 code }
    {$UnDef Faster2}
    {$Define Faster2}

   { This generates alternative Arm64 code }
    {$UnDef Faster3}
    {$Define Faster3}

   { This switch generates additional tracing code for debugging }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch generates additional prefetching code for 64 bit assembler }
    {$Define PreFetch}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FastMath,
      MemLock,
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
     { This defines a structure to hold sphere limits }
      Sphere_Array = Array[ 1 .. 4 ] of Byte;

    Const
     { When set to true, this will force the use of a single thread }
      Single_Thread = False;

     { This defines the maximum interations for the loop }
      Max_Loops = 100000;

     { Defines the size of the thread stacks }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 65000;
     {$EndIf}

     { Identifier used for checking structure integrity }
      Block_Identifier = 9499284;

     { Defines the minimum size to use multiple threads }
      cSphere_Size_Limit: Sphere_Array =
       {$IfDef Intel32}
        ( 20, 20, 20, 20 );
       {$Else}
       {$IfDef AMD64}
        (15, 15, 15, 10 );
       {$Else}
        ( 10, 10, 10, 10 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}

      tSphere_Size_Limit: Sphere_Array =
       {$IfDef Intel32}
        ( 10, 10, 10, 0 );
       {$Else}
       {$IfDef AMD64}
        ( 15, 15, 15, 0 );
       {$Else}
        ( 10, 10, 10, 0 );
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}

    Type
     { Defines a pointer to the sphere type }
      Sphere_Texture_Pointer_Type = ^Sphere_Texture_Type;

     { Defines a pointer to the block type }
      Block_Pointer_Type = ^Block_Type;

     { Used for passing data to the threads }
      Block_Type = Record
                     CZ: Double;
                     Next: Block_Pointer_Type;
                     Image: Sphere_Texture_Pointer_Type;
                     Texture: ^Image_Type;
                     MyShader: ^Shading_Type;
                     CX,
                     CY,
                     XRadius,
                     YRadius,
                     ZRadius,
                     Block_Identity: LongInt;
                     MyColor,
                     MyFarColor: Image_Element;
                     Do_Line,
                     Total_Lines: Word;
                     IsConvex: Boolean;
                    {$IfDef FreePascal}
                     Thread_Pointer: Thread_Task_Type;
                    {$EndIf}
                   End;

    Var
     { This holds the old exit procedure }
      Exit_Procedure: Pointer;

     { This holds the unit semaphore }
      Unit_Semaphore: Semaphore_Type;

     { This holds the recycling list }
      Recycle_Bin: Block_Pointer_Type;

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Allocate Block.

    This function gets a block for use.
    It returns zero if successful,
    otherwise an error code.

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
       { Lock the recycle lists }
        My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Request_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Request_Mutex_Semaphore error', My_Result );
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
       { Release the recycle lists }
        My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Release_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Release_Mutex_Semaphore error', My_Result );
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

    This function gets rid of a block.
    It returns zero if successful,
    otherwise an error  code.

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
       { Set the default error code }
        Deallocate_Block := 0;
       { Make sure the block is valid }
        If Block <> Nil
          then
            Begin
             { Lock the recycle lists }
              My_Result := Request_Mutex_Semaphore( Unit_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Request_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                    Deallocate_Block := My_Result;
                    Exit;
                  End;
             { Put the block on the recycle bin }
              Block^.Next := Recycle_Bin;
              Recycle_Bin := Block;
             { Release the recycle lists }
              My_Result := Release_Mutex_Semaphore( Unit_Semaphore );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Release_Mutex_Semaphore error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Release_Mutex_Semaphore error', My_Result );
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

  Function:  Color Sphere Thread.

    This function draws a portion of the
    sphere and if there are more
    portions, will start a clone thread
    of itself to do the next part.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Color_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Color_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ' Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Color_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Color_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If Thread_Data^.Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Color_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Color_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Color_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Color_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Color_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Color_Sphere_Thread := Image^.IColor_Sphere( CX, CY, XRadius, YRadius, ZRadius, CZ,
                                                         MyColor, Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Color_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Color_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Color_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Color Sphere Depth Thread.

    This function draws a line of the
    sphere and if there are more lines,
    will start a clone of itself to do
    the next line.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Color_Sphere_Depth_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Color_Sphere_Depth_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Color_Sphere_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Color_Sphere_Depth_Thread := Invalid_Structure;
              Exit;
            End;
        If Thread_Data^.Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Color_Sphere_Depth_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Color_Sphere_Depth_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Color_Sphere_Depth_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Color_Sphere_Depth_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Color_Sphere_Depth_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Color_Sphere_Depth_Thread := Image^.IColor_Sphere_Depth( CX, CY, XRadius, YRadius, ZRadius, CZ, MyColor,
                                                                     MyFarColor, Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Color_Sphere_Depth_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Color_Sphere_Depth_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Color_Sphere_Depth_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth Color shaded Sphere Thread.

    This function draws a color shades sphere
    with depth shading on the image and starts up
    a clone thread if needed.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Depth_Color_Shaded_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Depth_Color_Shaded_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Depth_Color_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Depth_Color_Shaded_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If Thread_Data^.Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Depth_Color_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Depth_Color_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Depth_Color_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Depth_Color_Shaded_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Depth_Color_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Depth_Color_Shaded_Sphere_Thread := Image^.IDepth_Color_Shaded_Sphere( CX, CY, XRadius, YRadius, ZRadius, CZ,
                                                                                   MyColor, MyFarColor, MyShader^ ,
                                                                                   Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Depth_Color_Shaded_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Depth_Color_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Depth_Color_Shaded_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Depth Colored shaded Sphere Thread.

    This function draws a colored shades sphere
    with depth shading on the image and starts up
    a clone thread if needed.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Depth_Colored_Shaded_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Depth_Colored_Shaded_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Depth_Colored_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Depth_Colored_Shaded_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If Thread_Data^.Image = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Depth_Colored_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Depth_Colored_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Depth_Colored_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Depth_Colored_Shaded_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Depth_Colored_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Depth_Colored_Shaded_Sphere_Thread := Image^.IDepth_Colored_Shaded_Sphere( CX, CY, XRadius, YRadius, ZRadius,
                                                                                       CZ, MyColor, MyFarColor, MyShader^,
                                                                                       Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Depth_Colored_Shaded_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Depth_Colored_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Depth_Colored_Shaded_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Bitmap Sphere Thread.

    This function draws a portion of the
    textured sphere and if there are
    more portions, will start a clone
    thread of itself to do the next
    part.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Bitmap_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Bitmap_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Bitmap_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If ( Thread_Data^.Image = Nil ) or ( Thread_Data^.Texture = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Bitmap_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Bitmap_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Bitmap_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Bitmap_Sphere_Thread := Image^.IBitmap_Sphere( CX, CY, XRadius, YRadius, ZRadius, CZ,
                                                           Texture^, Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Bitmap_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Bitmap_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Bitmap Shaded Sphere Thread.

    This function draws a portion of the
    textured shaded sphere and if there
    are more portions, will start a
    clone thread of itself to do the
    next part.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Bitmap_Shaded_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Bitmap_Shaded_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Bitmap_Shaded_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If ( Thread_Data^.Image = Nil ) or ( Thread_Data^.Texture = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Shaded_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Bitmap_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Bitmap_Shaded_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Bitmap_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Bitmap_Shaded_Sphere_Thread := Image^.IBitmap_Shaded_Sphere( CX, CY, XRadius, YRadius, ZRadius,
                                                                         CZ, MyFarColor, Texture^, MyShader^,
                                                                         Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Bitmap_Shaded_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Bitmap_Shaded_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Shaded_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Bitmap Colored Sphere Thread.

    This function draws a portion of the textured
    colored sphere and if there are more portions,
    will start a clone thread of itself to do the
    next part.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Bitmap_Colored_Sphere_Thread( P: Pointer ): LongInt;
      Const
        Title = 'Bitmap_Colored_Sphere_Thread';
      Var
        Thread_Data: Block_Pointer_Type absolute P;
        New_Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If P = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Colored_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Block_Identity <> Block_Identifier
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid structure' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid structure!', Invalid_Structure );
             {$EndIf}
              Bitmap_Colored_Sphere_Thread := Invalid_Structure;
              Exit;
            End;
        If ( Thread_Data^.Image = Nil ) or ( Thread_Data^.Texture = Nil )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid pointer' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'TSpTxtT.' + Title + ': Invalid pointer!', Invalid_Pointer );
             {$EndIf}
              Bitmap_Colored_Sphere_Thread := Invalid_Pointer;
              Exit;
            End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
              New_Thread_Data := Nil;
              My_Result := Allocate_Block( New_Thread_Data );
              If New_Thread_Data = Nil
                then
                  My_Result := Out_Of_Memory;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Allocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Colored_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Start the thread }
              My_Result := Thread_Creation( Thread, Thread_Stack_Size );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Creation error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Creation error', My_Result );
                   {$EndIf}
                    Bitmap_Colored_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Initialize the block }
              New_Thread_Data^ := Thread_Data^;
              Inc( New_Thread_Data^.Do_Line );
             { Start the new task }
              My_Result := Thread_Assign_Task( Thread,
                                              {$IfDef FreePascal}
                                               Thread_Data^.Thread_Pointer,
                                              {$Else}
                                               Bitmap_Colored_Sphere_Thread,
                                              {$EndIf}
                                               New_Thread_Data, True );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Assign_Task error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Assign_Task error', My_Result );
                   {$EndIf}
                    Bitmap_Colored_Sphere_Thread := My_Result;
                    Exit;
                  End;
            End;
       { Work on our portion of the sphere }
        Try
          With Thread_Data^ do
            Bitmap_Colored_Sphere_Thread := Image^.IBitmap_Colored_Sphere( CX, CY, XRadius, YRadius, ZRadius,
                                                                           CZ, MyFarColor, Texture^, MyShader^,
                                                                           Do_Line, Total_Lines, IsConvex );
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ': Exception Occured!' );
         {$EndIf}
          Bitmap_Colored_Sphere_Thread := Exception_Occured;
        End;
        If Thread_Data^.Do_Line < Thread_Data^.Total_Lines
          then
            Begin
             { Wait for the thread to finish }
              My_Result := Thread_Destruction( Thread );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Thread_Destruction error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Thread_Destruction error', My_Result );
                   {$EndIf}
                    Bitmap_Colored_Sphere_Thread := My_Result;
                    Exit;
                  End;
             { Dispose of the thread's memory }
              My_Result := Deallocate_Block( New_Thread_Data );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Deallocate_Block error', My_Result );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'TSpTxtT.' + Title + ': Deallocate_Block error', My_Result );
                   {$EndIf}
                    Bitmap_Colored_Sphere_Thread := My_Result;
                  End;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Sphere Texture type - Double bow color line.

    This procedure draws two bowed lines across the
    z-buffered image area horizontally while extending the
    depth toward the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Color_Line( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                         My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                         Color: Image_Element; Convex: Boolean );
      Var
        X: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( CzValue: Single; Color: Image_Element );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Color_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold_XArea,
          Hold_YArea,
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
         {$IfDef Intel32}
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          CxPlus,
          CxMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If CzValue > 0.0
            then
              Begin
                CxPlus := C_X + X;
                CxMinus := C_X - X;
               {$IfDef Optimize}
               { Set up local holders }
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                              MovZX RCx, Color.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Color
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Color
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Color.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Color.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Color.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, Color.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB R4, Color.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Color
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Color.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Color.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Color.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB W4, Color.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Color
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Color
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Color.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Color.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Color.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                              MovZX RCx, Color.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Color
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Color
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Color.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Color.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Color.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, Color.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB R4, Color.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Color
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Color.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Color.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Color.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB W4, Color.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Color
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Color
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Color.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Color.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Color.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                              MovZX RCx, Color.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Color
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Color
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Color.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Color.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Color.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, Color.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB R4, Color.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Color
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Color.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Color.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Color.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB W4, Color.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Color
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Color
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Color.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Color.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Color.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                              MovZX RCx, Color.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Color
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Color
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Color.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Color.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Color.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                    MovZX ECx, Color.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB R4, Color.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Color
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Color.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Color.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Color.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                              LdRB W4, Color.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Color
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Color
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Color.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Color.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Color.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                    End;
               {$Else}
               { Draw the pixels }
                Internal_Put_3D_Pixel( CxMinus, C_Y1, CzValue, Color );
                Internal_Put_3D_Pixel( CxMinus, C_Y2, CzValue, Color );
                If CxMinus <> CxPlus
                  then
                    Begin
                      Internal_Put_3D_Pixel( CxPlus, C_Y1, CzValue, Color );
                      Internal_Put_3D_Pixel( CxPlus, C_Y2, CzValue, Color );
                    End;
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Color_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( C_Z + Z, Color );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( C_Z - Z, Color );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( C_Z - Z, Color )
            else
              Draw( C_Z + Z, Color );
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow color line depth.

    This procedure draws two depth shaded bowed lines across
    the z-buffered image area horizontally while extending
    the depth toward the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Color_Line_Depth( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                               My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                               Color, Far_Color: Image_Element; Convex: Boolean );
      Var
        X: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( CzValue: Single );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Color_Line_Depth.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold_XArea,
          Hold_YArea,
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
         {$IfDef Intel32}
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          HoldZ,
          CxPlus,
          CxMinus: LongInt;
          Shade: Image_Element;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If CzValue > 0.0
            then
              Begin
                HoldZ := Trunc( CzValue );
                CxPlus := C_X + X;
                CxMinus := C_X - X;
                Shade := Internal_Figure_Shade( Color, Far_Color, HoldZ );
               {$IfDef Optimize}
               { Set up local holders }
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
               { Draw the pixels }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                              MovZX RCx, Shade.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Shade
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Shade
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Shade.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Shade.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Shade.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, byte ptr Shade.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, Shade.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB R4, Shade.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Shade
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Shade.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Shade.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Shade.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB W4, Shade.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Shade
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Shade
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Shade.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Shade.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Shade.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                              MovZX RCx, Shade.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Shade
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Shade
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Shade.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Shade.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Shade.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, byte ptr Shade.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, Shade.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB R4, Shade.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Shade
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Shade.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Shade.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Shade.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB W4, Shade.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Shade
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Shade
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Shade.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Shade.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Shade.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                              MovZX RCx, Shade.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Shade
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Shade
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Shade.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Shade.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Shade.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, byte ptr Shade.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, Shade.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                End;
                           {$EndIf} {SP}
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB R4, Shade.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Shade
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Shade.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Shade.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Shade.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB W4, Shade.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Shade
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Shade
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Shade.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Shade.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Shade.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                           {$IfDef AMD64}
                            Asm
                             { If ZBuffer_Pointer^[ Indexer ] > CzValue then }
                              Mov RSi, ZBuffer_Pointer
                              MovSXD RBx, Indexer
                              MovSS Xmm0, CzValue
                              LEA RSi, [ RSi + RBx * 4 - 4 ]
                              ComISS Xmm0, [ RSi ]
                              JNB @Over
                             { ZBuffer_Pointer^[ Indexer ] := CzValue }
                              MovSS [ RSi ], Xmm0
                             { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                              MovZX RCx, Shade.Alpha
                              Mov RSi, Area_Pointer
                              JRCxZ @Over
                              LEA RDi, [ RSi + RBx * 4 - 4 ]
                             {$IfDef PreFetch}
                              PreFetch [ RDi ]
                             {$EndIf}
                              Cmp Cl, $FF
                              JNE @Skip
                              Mov EAx, Shade
                              StoSD
                              Jmp @Over
                              @Skip:
                             {$IfDef Faster}
                              Mov EBx, $100
                              PMovZXBW Xmm0, Shade
                              PMovZXBW Xmm2, [ RDi ]
                              Sub EBx, ECx
                              MovD Xmm1, ECx
                              MovD Xmm3, EBx
                              PShufLW Xmm1, Xmm1, 0
                              PShufLW Xmm3, Xmm3, 0
                              PMulLW Xmm0, Xmm1
                              PMulLW Xmm2, Xmm3
                              PAddUSW Xmm0, Xmm2
                              PSRLW Xmm0, 8
                              PBlendW Xmm0, Xmm1, 8
                              PackUSWB Xmm0, Xmm0
                              MovD [ RDi ], Xmm0
                             {$Else}
                              Mov EBx, $100
                             { Destination.Alpha := Source.Alpha }
                              Mov [ RDi ].Image_Element.Alpha, Cl
                              Sub EBx, ECx
                             { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Red
                              MovZX EAx, Shade.Red
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Blue
                             { Destination.Red := byte( Calculate_Red shr 8 ) }
                              Mov [ RDi ].Image_Element.Red, Ah
                              MovZX EAx, Shade.Blue
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                              MovZX EDx, [ RDi ].Image_Element.Green
                             { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                              Mov [ RDi ].Image_Element.Blue, Ah
                              MovZX EAx, Shade.Green
                              IMul EDx, EBx
                              IMul EAx, ECx
                              Add EAx, EDx
                             { Destination.Green := byte( Calculate_Green shr 8 ) }
                              Mov [ RDi ].Image_Element.Green, Ah
                             {$EndIf} {Faster}
                              @Over:
                            End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                           {$Else}
                           {$IfDef Intel32}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                 {$IfDef SpeedPascal}
                                  Asm
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, byte ptr Shade.Image_Element.Alpha
                                    Mov EBx, Indexer
                                    Mov ESi, Area_Pointer
                                    Dec EBx
                                    JECxZ !Over
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al,Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) }
                                    MovZX ECx, Shade.Alpha
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    JECxZ @Over
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                               End;
                           {$Else}
                           {$IfDef Arm32}
                           {$IfDef VFP}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdR R7, Indexer
                              LdR R1, ZBuffer_Pointer
                              Sub R7, R7, #1
                              FLdS S0, CzValue
                              Add R2, R1, R7, LSL #2
                              FLdS S1, [ R2 ]
                              FCmpS S1, S0
                              FMStat
                              BLE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              FStS S0, [ R2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB R4, Shade.Alpha
                              LdR R1, Area_Pointer
                              Cmp R4, #0
                              BEq .LSkip
                              Add R2, R1, R7, LSL #2
                              Cmp R4, #0xFF
                              BNE .LOver
                              LdR R0, Shade
                              StR R0, [ R2 ]
                              B .LSkip
                              .LOver:
                             (* Blend_Destination := $100 - Blend_Source *)
                              RSb R5, R4, #0x100
                             (* Destination.Alpha := Source.Alpha *)
                              StRB R4, [ R2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB R0, Shade.Red
                              LdRB R6, [ R2, Image_Element.Red ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB R0, Shade.Blue
                              LdRB R6, [ R2, Image_Element.Blue ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB R0, Shade.Green
                              LdRB R6, [ R2, Image_Element.Green ]
                              Mul R3, R0, R4
                              MlA R3, R6, R5, R3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR R3, R3, #8
                              StRB R3, [ R2, Image_Element.Green ]
                              .LSkip:
                            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0', 'S1' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {VFP}
                           {$Else}
                           {$IfDef Arm64}
                            Asm
                             (* If ZBuffer_Pointer^[ Indexer ] > CzValue then *)
                              LdRSW X7, Indexer
                              LdR X1, ZBuffer_Pointer
                              Sub X7, X7, #1
                              LdR S0, CzValue
                              Add X2, X1, X7, LSL #2
                              LdR S1, [ X2 ]
                              FCmp S1, S0
                              B.LE .LSkip
                             (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                              StR S0, [ X2 ]
                             (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade ) *)
                              LdRB W4, Shade.Alpha
                              LdR X1, Area_Pointer
                              CBZ W4, .LSkip
                              Add X2, X1, X7, LSL #2
                              Cmp W4, #0xFF
                              B.NE .LOver
                              LdR W0, Shade
                              StR W0, [ X2 ]
                              B .LSkip
                              .LOver:
                             {$IfDef Faster3}
                              LdR S0, Shade
                              Mov W5, #0x100
                              LdR S1, [ X2 ]
                              Sub W5, W5, W4
                             {$IfDef Neon}
                              Dub V2.8B, W4              (* Blend_Source *)
                              Dup V3.8B, W5              (* Blend_Destination *)
                              UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                              UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                              AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                              Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                             {$Else}
                              .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                              .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                              .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                              .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                              .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                              .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                             {$EndIf} (*Neon*)
                              StR S0, [ X2 ]
                             {$Else}
                             (* Blend_Destination := $100 - Blend_Source *)
                              Mov W5, #0x100
                              Sub W5, W5, W4
                             (* Destination.Alpha := Source.Alpha *)
                              StRB W4, [ X2, Image_Element.Alpha ]
                             (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                              LdRB W0, Shade.Red
                              LdRB W6, [ X2, Image_Element.Red ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Red ]
                             (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                              LdRB W0, Shade.Blue
                              LdRB W6, [ X2, Image_Element.Blue ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Blue ]
                             (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                              LdRB W0, Shade.Green
                              LdRB W6, [ X2, Image_Element.Green ]
                              Mul W3, W0, W4
                              MAdd W3, W6, W5, W3
                             (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                              LSR W3, W3, #8
                              StRB W3, [ X2, Image_Element.Green ]
                             {$EndIf}
                              .LSkip:
                            End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'S1', 'Q0', 'Q1', 'Q2', 'Q3' ];
                           {$Else}
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Shade );
                                End;
                           {$EndIf} {Arm64}
                           {$EndIf} {Arm32}
                           {$EndIf} {Intel32}
                           {$EndIf} {AMD64}
                          End;
                    End;
                {$Else}
               { Draw the pixels }
                Internal_Put_3D_Pixel( CxMinus, C_Y1, CzValue, Shade );
                Internal_Put_3D_Pixel( CxMinus, C_Y2, CzValue, Shade );
                If X <> 0
                  then
                    Begin
                      Internal_Put_3D_Pixel( CxPlus, C_Y1, CzValue, Shade );
                      Internal_Put_3D_Pixel( CxPlus, C_Y2, CzValue, Shade );
                    End;
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Color_Line_Depth';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( C_Z + Z );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( C_Z - Z );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( C_Z - Z )
            else
              Draw( C_Z + Z );
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow depth color shaded line.

    This procedure draws two depth shaded and light shaded
    bowed lines across the z-buffered image area
    horizontally while extending the depth toward the view-
    point.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Color_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                      My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                      C_Z: Single; Color, Far_Color: Image_Element;
                                                                      Var Shader: Shading_Type; Convex: Boolean );
      Var
        X: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt; Color, Far_Color: Image_Element );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Color_Shaded_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold_XArea,
          Hold_YArea,
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
         {$IfDef Intel32}
          Hold_Low,
          Hold_High,
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          HoldZ,
          CxPlus,
          CxMinus: LongInt;
          CzValue: Single;
          Shade,
          Color_Shade: Image_Element;
          Intensity: Byte;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0.0
            then
              Begin
                HoldZ := Trunc( CzValue );
                Surface_Point.Z := HoldZ;
                Surface_Point.W := 0.0;
                Surface_Normal.Z := ZValue;
                Surface_Normal.W := 0.0;
                CxPlus := C_X + X;
                CxMinus := C_X - X;
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                Area_Pointer := Image_Area;
                ZBuffer_Pointer := ZBuffer;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
               { Draw the pixels }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxMinus;
                                  Surface_Normal.X := -X;
                                  Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                    MovZX EAx, byte ptr Intensity
                                    PMovZXBD Xmm0, Color
                                    MovD Xmm1, EAx
                                    PShufD Xmm1, Xmm1, 0
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { New_Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { New_Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { New_Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Green, Al
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    JRCxZ @Over
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdRB R0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB R1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB R2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB R3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    Mul R1, R1, R0
                                    Mul R2, R2, R0
                                    Mul R3, R3, R0
                                    LSR R1, R1, #8
                                    LSR R2, R2, #8
                                    LSR R3, R3, #8
                                    StRB R1, Shade.Red
                                    StRB R2, Shade.Blue
                                    StRB R3, Shade.Green
                                    StRB R4, Shade.Alpha
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdRB W0, Intensity
                                    LdR S0, Color
                                   {$IfDef Neon}
                                    Dup V1.8B, W0
                                    LdRB W1, Color.Alpha
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W1
                                   {$Else}
                                    .Long 0x0E010C01  (* Dup V1.8B,W0 *)
                                    LdRB W1, Color.Alpha
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C20  (* Ins V0.B[3],W1 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'W1', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                    LdRB W0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB W1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB W2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB W3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W4, Color.Alpha
                                    Mul W1, W1, W0
                                    Mul W2, W2, W0
                                    Mul W3, W3, W0
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    LSR W3, W3, #8
                                    StRB W1, Shade.Red
                                    StRB W2, Shade.Blue
                                    StRB W3, Shade.Green
                                    StRB W4, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Intensity ) shr 8;
                                  Shade.Blue := ( Color.Blue * Intensity ) shr 8;
                                  Shade.Green := ( Color.Green * Intensity ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxPlus;
                                  Surface_Normal.X := X;
                                  Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                    MovZX EAx, byte ptr Intensity
                                    PMovZXBD Xmm0, Color
                                    MovD Xmm1, EAx
                                    PShufD Xmm1, Xmm1, 0
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { New_Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { New_Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { New_Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Green, Al
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    JRCxZ @Over
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdRB R0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB R1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB R2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB R3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    Mul R1, R1, R0
                                    Mul R2, R2, R0
                                    Mul R3, R3, R0
                                    LSR R1, R1, #8
                                    LSR R2, R2, #8
                                    LSR R3, R3, #8
                                    StRB R1, Shade.Red
                                    StRB R2, Shade.Blue
                                    StRB R3, Shade.Green
                                    StRB R4, Shade.Alpha
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdRB W0, Intensity
                                    LdR S0, Color
                                   {$IfDef Neon}
                                    Dup V1.8B, W0
                                    LdRB W1, Color.Alpha
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W1
                                   {$Else}
                                    .Long 0x0E010C01  (* Dup V1.8B,W0 *)
                                    LdRB W1, Color.Alpha
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C20  (* Ins V0.B[3],W1 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'W1', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                    LdRB W0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB W1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB W2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB W3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W4, Color.Alpha
                                    Mul W1, W1, W0
                                    Mul W2, W2, W0
                                    Mul W3, W3, W0
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    LSR W3, W3, #8
                                    StRB W1, Shade.Red
                                    StRB W2, Shade.Blue
                                    StRB W3, Shade.Green
                                    StRB W4, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Intensity ) shr 8;
                                  Shade.Blue := ( Color.Blue * Intensity ) shr 8;
                                  Shade.Green := ( Color.Green * Intensity ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxMinus;
                                  Surface_Normal.X := -X;
                                  Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                    MovZX EAx, byte ptr Intensity
                                    PMovZXBD Xmm0, Color
                                    MovD Xmm1, EAx
                                    PShufD Xmm1, Xmm1, 0
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { New_Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { New_Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { New_Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Green, Al
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    JRCxZ @Over
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdRB R0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB R1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB R2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB R3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    Mul R1, R1, R0
                                    Mul R2, R2, R0
                                    Mul R3, R3, R0
                                    LSR R1, R1, #8
                                    LSR R2, R2, #8
                                    LSR R3, R3, #8
                                    StRB R1, Shade.Red
                                    StRB R2, Shade.Blue
                                    StRB R3, Shade.Green
                                    StRB R4, Shade.Alpha
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdRB W0, Intensity
                                    LdR S0, Color
                                   {$IfDef Neon}
                                    Dup V1.8B, W0
                                    LdRB W1, Color.Alpha
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W1
                                   {$Else}
                                    .Long 0x0E010C01  (* Dup V1.8B,W0 *)
                                    LdRB W1, Color.Alpha
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C20  (* Ins V0.B[3],W1 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'W1', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                    LdRB W0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB W1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB W2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB W3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W4, Color.Alpha
                                    Mul W1, W1, W0
                                    Mul W2, W2, W0
                                    Mul W3, W3, W0
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    LSR W3, W3, #8
                                    StRB W1, Shade.Red
                                    StRB W2, Shade.Blue
                                    StRB W3, Shade.Green
                                    StRB W4, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Intensity ) shr 8;
                                  Shade.Blue := ( Color.Blue * Intensity ) shr 8;
                                  Shade.Green := ( Color.Green * Intensity ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxPlus;
                                  Surface_Normal.X := X;
                                  Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                    MovZX EAx, byte ptr Intensity
                                    PMovZXBD Xmm0, Color
                                    MovD Xmm1, EAx
                                    PShufD Xmm1, Xmm1, 0
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { New_Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { New_Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { New_Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Green, Al
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    JRCxZ @Over
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Intensity ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Intensity ) shr 8 }
                                   { Shade.Green := ( Color.Green * Intensity ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    MovZX EAx, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Intensity
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdRB R0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB R1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB R2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB R3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    Mul R1, R1, R0
                                    Mul R2, R2, R0
                                    Mul R3, R3, R0
                                    LSR R1, R1, #8
                                    LSR R2, R2, #8
                                    LSR R3, R3, #8
                                    StRB R1, Shade.Red
                                    StRB R2, Shade.Blue
                                    StRB R3, Shade.Green
                                    StRB R4, Shade.Alpha
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    LdR R1, Area_Pointer
                                    Sub R7, R7, #1
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdRB W0, Intensity
                                    LdR S0, Color
                                   {$IfDef Neon}
                                    Dup V1.8B, W0
                                    LdRB W1, Color.Alpha
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W1
                                   {$Else}
                                    .Long 0x0E010C01  (* Dup V1.8B,W0 *)
                                    LdRB W1, Color.Alpha
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C20  (* Ins V0.B[3],W1 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'W1', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                    LdRB W0, Intensity
                                   (* Shade.Red := ( Color.Red * Intensity ) shr 8 *)
                                    LdRB W1, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Intensity ) shr 8 *)
                                    LdRB W2, Color.Blue
                                   (* Shade.Green := ( Color.Green * Intensity ) shr 8 *)
                                    LdRB W3, Color.Green
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W4, Color.Alpha
                                    Mul W1, W1, W0
                                    Mul W2, W2, W0
                                    Mul W3, W3, W0
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    LSR W3, W3, #8
                                    StRB W1, Shade.Red
                                    StRB W2, Shade.Blue
                                    StRB W3, Shade.Green
                                    StRB W4, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Intensity ) shr 8;
                                  Shade.Blue := ( Color.Blue * Intensity ) shr 8;
                                  Shade.Green := ( Color.Green * Intensity ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
               {$Else}
               { Draw the pixels }
                Surface_Point.X := CxMinus;
                Surface_Point.Y := C_Y1;
                Surface_Normal.X := -X;
                Surface_Normal.Y := Y1;
                Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                Shade := Internal_Calculate_Shade( Color, Intensity );
                Internal_Put_3D_Pixel( CxMinus, C_Y1, CzValue, Internal_Figure_Shade( Shade, Far_Color, HoldZ ) );
                Surface_Point.X := CxPlus;
                Surface_Point.Y := C_Y1;
                Surface_Normal.X := X;
                Surface_Normal.Y := Y1;
                Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                Shade := Internal_Calculate_Shade( Color, Intensity );
                Internal_Put_3D_Pixel( CxPlus, C_Y1, CzValue, Internal_Figure_Shade( Shade, Far_Color, HoldZ ) );
                Surface_Point.X := CxMinus;
                Surface_Point.Y := C_Y2;
                Surface_Normal.X := -X;
                Surface_Normal.Y := Y2;
                Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                Shade := Internal_Calculate_Shade( Color, Intensity );
                Internal_Put_3D_Pixel( CxMinus, C_Y2, CzValue, Internal_Figure_Shade( Shade, Far_Color, HoldZ ) );
                Surface_Point.X := CxPlus;
                Surface_Point.Y := C_Y2;
                Surface_Normal.X := X;
                Surface_Normal.Y := Y2;
                Intensity := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                Shade := Internal_Calculate_Shade( Color, Intensity );
                Internal_Put_3D_Pixel( CxPlus, C_Y2, CzValue, Internal_Figure_Shade( Shade, Far_Color, HoldZ ) );
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Color_Shaded_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z, Color, Far_Color );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z, Color, Far_Color );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z, Color, Far_Color )
            else
              Draw( Z, Color, Far_Color );
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow depth colored shaded line.

    This procedure draws two depth shaded and light colored
    bowed lines across the z-buffered image area
    horizontally while extending the depth toward the view-
    point.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Colored_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                        My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                        C_Z: Single; Color, Far_Color: Image_Element;
                                                                        Var Shader: Shading_Type; Convex: Boolean );
      Var
        X: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt; Color, Far_Color: Image_Element );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Colored_Shaded_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
         {$EndIf}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          HoldZ,
          CxPlus,
          CxMinus: LongInt;
         {$IfDef Optimize}
          Indexer,
          Hold_XArea,
          Hold_YArea,
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
         {$IfDef Intel32}
          Hold_Low,
          Hold_High,
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          CzValue: Single;
          Shade,
          Color_Shade,
          Current_Color: Image_Element;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0.0
            then
              Begin
                HoldZ := Trunc( CzValue );
                Surface_Point.Z := HoldZ;
                Surface_Point.W := 0.0;
                Surface_Normal.Z := ZValue;
                Surface_Normal.W := 0.0;
                CxPlus := C_X + X;
                CxMinus := C_X - X;
               { Draw the pixels }
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                Area_Pointer := Image_Area;
                ZBuffer_Pointer := ZBuffer;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxMinus;
                                  Surface_Normal.X := -X;
                                  Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                    PMovZXBD Xmm0, Color
                                    PMovZXBD Xmm1, Current_Color
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { Color_Shade.Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { Color_Shade.Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { Color_Shade.Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov Color_Shade.Green, Al
                                    JRCxZ @Over
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    Mov Color_Shade.Alpha, Cl
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, dword ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB R1, Color.Red
                                    LdRB R2, Current_Color.Red
                                    Mul R3, R1, R2
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB R1, Color.Blue
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Blue
                                    StRB R0, Shade.Red
                                    Mul R3, R1, R2
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB R1, Color.Green
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Green
                                    StRB R0, Shade.Blue
                                    Mul R3, R1, R2
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    LSR R0, R3, #8
                                    StRB R4, Shade.Alpha
                                    StRB R0, Shade.Green
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdR S0, Color
                                    LdR S1, Current_Color
                                    LdRB W0, Color.Alpha
                                   {$IfDef Neon}
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W0
                                   {$Else}
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB W0, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB W1, Color.Blue
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB W2, Color.Green
                                    LdRB W3, Current_Color.Red
                                    LdRB W4, Current_Color.Blue
                                    LdRB W5, Current_Color.Green
                                    Mul W0, W0, W3
                                    Mul W1, W1, W4
                                    Mul W2, W2, W5
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W3, Color.Alpha
                                    LSR W0, W0, #8
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    StRB W0, Shade.Red
                                    StRB W1, Shade.Blue
                                    StRB W2, Shade.Green
                                    StRB W3, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Current_Color.Red ) shr 8;
                                  Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8;
                                  Shade.Green := ( Color.Green * Current_Color.Green ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxPlus;
                                  Surface_Normal.X := X;
                                  Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                    PMovZXBD Xmm0, Color
                                    PMovZXBD Xmm1, Current_Color
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { Color_Shade.Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { Color_Shade.Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { Color_Shade.Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov Color_Shade.Green, Al
                                    JRCxZ @Over
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    Mov Color_Shade.Alpha, Cl
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB R1, Color.Red
                                    LdRB R2, Current_Color.Red
                                    Mul R3, R1, R2
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB R1, Color.Blue
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Blue
                                    StRB R0, Shade.Red
                                    Mul R3, R1, R2
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB R1, Color.Green
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Green
                                    StRB R0, Shade.Blue
                                    Mul R3, R1, R2
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    LSR R0, R3, #8
                                    StRB R4, Shade.Alpha
                                    StRB R0, Shade.Green
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdR S0, Color
                                    LdR S1, Current_Color
                                    LdRB W0, Color.Alpha
                                   {$IfDef Neon}
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W0
                                   {$Else}
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB W0, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB W1, Color.Blue
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB W2, Color.Green
                                    LdRB W3, Current_Color.Red
                                    LdRB W4, Current_Color.Blue
                                    LdRB W5, Current_Color.Green
                                    Mul W0, W0, W3
                                    Mul W1, W1, W4
                                    Mul W2, W2, W5
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W3, Color.Alpha
                                    LSR W0, W0, #8
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    StRB W0, Shade.Red
                                    StRB W1, Shade.Blue
                                    StRB W2, Shade.Green
                                    StRB W3, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Current_Color.Red ) shr 8;
                                  Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8;
                                  Shade.Green := ( Color.Green * Current_Color.Green ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxMinus;
                                  Surface_Normal.X := -X;
                                  Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                    PMovZXBD Xmm0, Color
                                    PMovZXBD Xmm1, Current_Color
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { Color_Shade.Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { Color_Shade.Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { Color_Shade.Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov Color_Shade.Green, Al
                                    JRCxZ @Over
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    Mov Color_Shade.Alpha, Cl
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB R1, Color.Red
                                    LdRB R2, Current_Color.Red
                                    Mul R3, R1, R2
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB R1, Color.Blue
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Blue
                                    StRB R0, Shade.Red
                                    Mul R3, R1, R2
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB R1, Color.Green
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Green
                                    StRB R0, Shade.Blue
                                    Mul R3, R1, R2
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    LSR R0, R3, #8
                                    StRB R4, Shade.Alpha
                                    StRB R0, Shade.Green
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdR S0, Color
                                    LdR S1, Current_Color
                                    LdRB W0, Color.Alpha
                                   {$IfDef Neon}
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W0
                                   {$Else}
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB W0, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB W1, Color.Blue
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB W2, Color.Green
                                    LdRB W3, Current_Color.Red
                                    LdRB W4, Current_Color.Blue
                                    LdRB W5, Current_Color.Green
                                    Mul W0, W0, W3
                                    Mul W1, W1, W4
                                    Mul W2, W2, W5
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W3, Color.Alpha
                                    LSR W0, W0, #8
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    StRB W0, Shade.Red
                                    StRB W1, Shade.Blue
                                    StRB W2, Shade.Green
                                    StRB W3, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Current_Color.Red ) shr 8;
                                  Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8;
                                  Shade.Green := ( Color.Green * Current_Color.Green ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  ZBuffer_Pointer^[ Indexer ] := CzValue;
                                  Surface_Point.X := CxPlus;
                                  Surface_Normal.X := X;
                                  Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                                 {$IfDef AMD64}
                                  Asm
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                    PMovZXBD Xmm0, Color
                                    PMovZXBD Xmm1, Current_Color
                                    PMulLD Xmm0, Xmm1
                                    PExtrB Shade.Blue, Xmm0, Blue_Byte
                                    PExtrB Shade.Green, Xmm0, Green_Byte
                                    PExtrB Shade.Red, Xmm0, Red_Byte
                                   { New_Depth := $7FFFFFFF - Depth }
                                    Mov RCx, $7FFFFFFF
                                    MovSXD R8, HoldZ
                                    Mov RBx, RCx
                                    Sub RCx, R8
                                   { Color_Shade.Red := ( ( Far_Red * Depth ) + ( Shade.Red * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Red
                                    MovZX RAx, Shade.Red
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Red, Al
                                   { Color_Shade.Blue := ( ( Far_Blue * Depth ) + ( Shade.Blue * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Blue
                                    MovZX RAx, Shade.Blue
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                    Mov Color_Shade.Blue, Al
                                   { Color_Shade.Green := ( ( Far_Green * Depth ) + ( Shade.Green * New_Depth ) ) div $7FFFFFFF }
                                    MovZX R9, Far_Color.Green
                                    MovZX RAx, Shade.Green
                                    IMul R9, R8
                                    IMul RCx
                                    Add RAx, R9
                                   {$IfDef Faster1}
                                    Mov RDx, RAx
                                    SAR RDx, 32
                                    IDiv EBx
                                   {$Else}
                                    CQO
                                    IDiv RBx
                                   {$EndIf}
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    MovZX RCx, Color.Alpha
                                    Mov Color_Shade.Green, Al
                                    JRCxZ @Over
                                    Mov RSi, Area_Pointer
                                    MovSXD RBx, Indexer
                                    Mov Color_Shade.Alpha, Cl
                                    LEA RDi, [ RSi + RBx * 4 - 4 ]
                                   {$IfDef PreFetch}
                                    PreFetch [ RDi ]
                                   {$EndIf}
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                   {$IfDef Faster}
                                    Mov EBx, $100
                                    PMovZXBW Xmm0, Color_Shade
                                    PMovZXBW Xmm2, [ RDi ]
                                    Sub EBx, ECx
                                    MovD Xmm1, ECx
                                    MovD Xmm3, EBx
                                    PShufLW Xmm1, Xmm1, 0
                                    PShufLW Xmm3, Xmm3, 0
                                    PMulLW Xmm0, Xmm1
                                    PMulLW Xmm2, Xmm3
                                    PAddUSW Xmm0, Xmm2
                                    PSRLW Xmm0, 8
                                    PBlendW Xmm0, Xmm1, 8
                                    PackUSWB Xmm0, Xmm0
                                    MovD [ RDi ], Xmm0
                                   {$Else}
                                    Mov EBx, $100
                                   { Destination.Alpha := Source.Alpha }
                                    Mov [ RDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                   { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Blue
                                   { Destination.Red := byte( Calculate_Red shr 8 ) }
                                    Mov [ RDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                    MovZX EDx, [ RDi ].Image_Element.Green
                                   { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                    Mov [ RDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                   { Destination.Green := byte( Calculate_Green shr 8 ) }
                                    Mov [ RDi ].Image_Element.Green, Ah
                                   {$EndIf} {Faster}
                                    @Over:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                        'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Red
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Red, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Blue
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Image_Element.Blue, Al
                                    MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                    IMul dword ptr HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Image_Element.Green
                                    Mov Hold_High, EDx
                                    Mul byte ptr Current_Color.Image_Element.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, byte ptr Color.Image_Element.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ !Over
                                    IDiv EBx
                                    Mov ESi, Area_Pointer
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Image_Element.Alpha, Cl
                                    Dec EBx
                                    Mov Color_Shade.Image_Element.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 ]
                                    Cmp Cl, $FF
                                    JNE !Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp !Over
                                    !Skip:
                                    Mov EBx, $100
                                    Sub EBx, ECx
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Mov Blend_Destination, EBx
                                    Mov Al, Color_Shade.Image_Element.Red
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Red
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Blue
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov Al, Color_Shade.Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Bh
                                    Mul Cl
                                    Mov EBx, EAx
                                    Mov Al, [ EDi ].Image_Element.Green
                                    Mul byte ptr Blend_Destination
                                    Add Bx, Ax
                                    Mov [ EDi ].Image_Element.Green, Bh
                                    !Over:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 }
                                   { Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 }
                                   { Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 }
                                   { Shade.Alpha := Color.Alpha }
                                   { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                    Mov ECx, $7FFFFFFF
                                    Mov EBx, ECx
                                    Sub ECx, HoldZ
                                    MovZX EAx, Far_Color.Red
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Red
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Red
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Red, Al
                                    MovZX EAx, Far_Color.Blue
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Blue
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Blue
                                    MovZX EAx, Ah
                                    IMul ECx
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    IDiv EBx
                                    Mov Color_Shade.Blue, Al
                                    MovZX EAx, Far_Color.Green
                                    IMul HoldZ
                                    Mov Hold_Low, EAx
                                    Mov Al, Color.Green
                                    Mov Hold_High, EDx
                                    Mul Current_Color.Green
                                    MovZX EAx, Ah
                                    IMul ECx
                                    MovZX ECx, Color.Alpha
                                    Add EAx, Hold_Low
                                    AdC EDx, Hold_High
                                    JECxZ @Over
                                    IDiv EBx
                                   { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                    Mov ESi, Area_Pointer
                                    Mov Color_Shade.Alpha, Cl
                                    Mov EBx, Indexer
                                    Mov Color_Shade.Green, Al
                                    LEA EDi, [ ESi + EBx * 4 - 4 ]
                                    Cmp Cl, $FF
                                    JNE @Skip
                                    Mov EAx, Color_Shade
                                    StoSD
                                    Jmp @Over
                                    @Skip:
                                    Mov EBx, $100
                                    Mov [ EDi ].Image_Element.Alpha, Cl
                                    Sub EBx, ECx
                                    MovZX EDx, [ EDi ].Image_Element.Red
                                    MovZX EAx, Color_Shade.Red
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Blue
                                    Mov [ EDi ].Image_Element.Red, Ah
                                    MovZX EAx, Color_Shade.Blue
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    MovZX EDx, [ EDi ].Image_Element.Green
                                    Mov [ EDi ].Image_Element.Blue, Ah
                                    MovZX EAx, Color_Shade.Green
                                    IMul EDx, EBx
                                    IMul EAx, ECx
                                    Add EAx, EDx
                                    Mov [ EDi ].Image_Element.Green, Ah
                                    @Over:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB R1, Color.Red
                                    LdRB R2, Current_Color.Red
                                    Mul R3, R1, R2
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB R1, Color.Blue
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Blue
                                    StRB R0, Shade.Red
                                    Mul R3, R1, R2
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB R1, Color.Green
                                    LSR R0, R3, #8
                                    LdRB R2, Current_Color.Green
                                    StRB R0, Shade.Blue
                                    Mul R3, R1, R2
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB R4, Color.Alpha
                                    LSR R0, R3, #8
                                    StRB R4, Shade.Alpha
                                    StRB R0, Shade.Green
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdR R7, Indexer
                                    LdRB R4, Color_Shade.Alpha
                                    Sub R7, R7, #1
                                    LdR R1, Area_Pointer
                                    Cmp R4, #0
                                    BEq .LSkip
                                    Add R2, R1, R7, LSL #2
                                    Cmp R4, #0xFF
                                    BNE .LOver
                                    LdR R0, Color_Shade
                                    StR R0, [ R2 ]
                                    B .LSkip
                                    .LOver:
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    RSb R5, R4, #0x100
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB R4, [ R2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Red
                                    LdRB R6, [ R2, Image_Element.Red ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Blue
                                    LdRB R6, [ R2, Image_Element.Blue ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB R0, Color_Shade.Green
                                    LdRB R6, [ R2, Image_Element.Green ]
                                    Mul R3, R0, R4
                                    MlA R3, R6, R5, R3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR R3, R3, #8
                                    StRB R3, [ R2, Image_Element.Green ]
                                    .LSkip:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                 {$IfDef Faster2}
                                  Asm
                                    LdR S0, Color
                                    LdR S1, Current_Color
                                    LdRB W0, Color.Alpha
                                   {$IfDef Neon}
                                    UMulL V0.8H, V0.8B, V1.8B
                                    ShRN V0.8B, V0.8H, #8
                                    Ins V0.B[ 3 ], W0
                                   {$Else}
                                    .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                    .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                    .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                   {$EndIf} (*Neon*)
                                    StR S0, Shade
                                  End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                 {$Else}
                                  Asm
                                   (* Shade.Red := ( Color.Red * Current_Color.Red ) shr 8 *)
                                    LdRB W0, Color.Red
                                   (* Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8 *)
                                    LdRB W1, Color.Blue
                                   (* Shade.Green := ( Color.Green * Current_Color.Green ) shr 8 *)
                                    LdRB W2, Color.Green
                                    LdRB W3, Current_Color.Red
                                    LdRB W4, Current_Color.Blue
                                    LdRB W5, Current_Color.Green
                                    Mul W0, W0, W3
                                    Mul W1, W1, W4
                                    Mul W2, W2, W5
                                   (* Shade.Alpha := Color.Alpha *)
                                    LdRB W3, Color.Alpha
                                    LSR W0, W0, #8
                                    LSR W1, W1, #8
                                    LSR W2, W2, #8
                                    StRB W0, Shade.Red
                                    StRB W1, Shade.Blue
                                    StRB W2, Shade.Green
                                    StRB W3, Shade.Alpha
                                  End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5' ];
                                 {$EndIf} {Faster2}
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Asm
                                   (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                    LdRSW X7, Indexer
                                    LdRB W4, Color_Shade.Alpha
                                    LdR X1, Area_Pointer
                                    Sub X7, X7, #1
                                    CBZ W4, .LSkip
                                    Add X2, X1, X7, LSL #2
                                    Cmp W4, #0xFF
                                    B.NE .LOver
                                    LdR W0, Color_Shade
                                    StR W0, [ X2 ]
                                    B .LSkip
                                    .LOver:
                                   {$IfDef Faster3}
                                    LdR S0, Color_Shade
                                    Mov W5, #0x100
                                    LdR S1, [ X2 ]
                                    Sub W5, W5, W4
                                   {$IfDef Neon}
                                    Dub V2.8B, W4              (* Blend_Source *)
                                    Dup V3.8B, W5              (* Blend_Destination *)
                                    UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                    UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                    AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                    Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                   {$Else}
                                    .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                    .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                    .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                    .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                    .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                    .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                   {$EndIf} (*Neon*)
                                    StR S0, [ X2 ]
                                   {$Else}
                                   (* Blend_Destination := $100 - Blend_Source *)
                                    Mov W5, #0x100
                                    Sub W5, W5, W4
                                   (* Destination.Alpha := Source.Alpha *)
                                    StRB W4, [ X2, Image_Element.Alpha ]
                                   (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Red
                                    LdRB W6, [ X2, Image_Element.Red ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Red ]
                                   (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Blue
                                    LdRB W6, [ X2, Image_Element.Blue ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Blue ]
                                   (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                    LdRB W0, Color_Shade.Green
                                    LdRB W6, [ X2, Image_Element.Green ]
                                    Mul W3, W0, W4
                                    MAdd W3, W6, W5, W3
                                   (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                    LSR W3, W3, #8
                                    StRB W3, [ X2, Image_Element.Green ]
                                   {$EndIf}
                                    .LSkip:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                 {$Else}
                                  Shade.Red := ( Color.Red * Current_Color.Red ) shr 8;
                                  Shade.Blue := ( Color.Blue * Current_Color.Blue ) shr 8;
                                  Shade.Green := ( Color.Green * Current_Color.Green ) shr 8;
                                  Shade.Alpha := Color.Alpha;
                                  Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                  Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                          End;
                    End;
               {$Else}
                Surface_Point.X := CxMinus;
                Surface_Point.Y := C_Y1;
                Surface_Normal.X := -X;
                Surface_Normal.Y := Y1;
                Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                Shade := Internal_Calculate_Color( Color, Current_Color );
                Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                Internal_Put_3D_Pixel( CxMinus, C_Y1, CzValue, Color_Shade );
                Surface_Point.X := CxPlus;
                Surface_Point.Y := C_Y1;
                Surface_Normal.X := X;
                Surface_Normal.Y := Y1;
                Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                Shade := Internal_Calculate_Color( Color, Current_Color );
                Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                Internal_Put_3D_Pixel( CxPlus, C_Y1, CzValue, Color_Shade );
                Surface_Point.X := CxMinus;
                Surface_Point.Y := C_Y2;
                Surface_Normal.X := -X;
                Surface_Normal.Y := Y2;
                Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                Shade := Internal_Calculate_Color( Color, Current_Color );
                Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                Internal_Put_3D_Pixel( CxMinus, C_Y2, CzValue, Color_Shade );
                Surface_Point.X := CxPlus;
                Surface_Point.Y := C_Y2;
                Surface_Normal.X := X;
                Surface_Normal.Y := Y2;
                Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color );
                Shade := Internal_Calculate_Color( Color, Current_Color );
                Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                Internal_Put_3D_Pixel( CxPlus, C_Y2, CzValue, Color_Shade );
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Colored_Shaded_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z, Color, Far_Color );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z, Color, Far_Color );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z, Color, Far_Color )
            else
              Draw( Z, Color, Far_Color );
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow bitmap line.

    This procedure draws two bitmapped bowed lines across
    the z-buffered image area horizontally while extending
    the depth towards the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Bitmap_Line( C_X, C_Y1, C_Y2, X_Radius, Z_Radius, My_YBottom,
                                                          My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                          Var Bitmap: Image_Type; Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Bitmap_J_Bottom: LongInt;
       {$IfDef Optimize}
        Precalc_J_Top,
        Precalc_J_Bottom: LongInt;
       {$EndIf}

     (* This sub-procedure draws the pixels *)
      Procedure Draw( CzValue: Single );
        Var
         {$IfDef Optimize}
          Area_Pointer,
          Texture_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea,
          Hold_Top_Row,
          Hold_Bottom_Row: LongInt;
         {$IfDef Intel32}
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          CxPlus,
          CxMinus,
          Bitmap_I_Left,
          Bitmap_I_Right: LongInt;
          Color: Image_Element;
        Begin
          If CzValue > 0.0
            then
              Begin
               { Do precalculations }
                CxPlus := C_X + X;
                CxMinus := C_X - X;
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and ( Bitmap_J_Bottom > 0 ) and
                   ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and ( Bitmap_I_Left > 0 ) and
                         ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  Color := Texture_Pointer^[ Precalc_J_Bottom + Bitmap_I_Left ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov RSi, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX RCx, Color.Alpha
                                          LEA RSi, [ RSi + RBx * 4 - 4 ]
                                          Mov RDi, Area_Pointer
                                          MovSS [ RSi ], Xmm0
                                          JRCxZ @Over
                                          LEA RDi, [ RDi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Mov EBx, Indexer
                                          Mov ESi, Area_Pointer
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX ECx, Color.Alpha
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          JECxZ @Over
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                       {$IfDef VFP}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdR R7, Indexer
                                          LdR R1, ZBuffer_Pointer
                                          Sub R7, R7, #1
                                          FLdS S0, CzValue
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR R1, Area_Pointer
                                          LdRB R4, Color.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R0' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {VFP}
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdRSW X7, Indexer
                                          LdR X1, ZBuffer_Pointer
                                          Sub X7, X7, #1
                                          LdR S0, CzValue
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR X1, Area_Pointer
                                          LdRB W4, Color.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and ( Bitmap_I_Right > 0 ) and
                         ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  Color := Texture_Pointer^[ Precalc_J_Bottom + Bitmap_I_Right ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov RSi, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX RCx, Color.Alpha
                                          LEA RSi, [ RSi + RBx * 4 - 4 ]
                                          Mov RDi, Area_Pointer
                                          MovSS [ RSi ], Xmm0
                                          JRCxZ @Over
                                          LEA RDi, [ RDi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Mov EBx, Indexer
                                          Mov ESi, Area_Pointer
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX ECx, Color.Alpha
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          JECxZ @Over
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                       {$IfDef VFP}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdR R7, Indexer
                                          LdR R1, ZBuffer_Pointer
                                          Sub R7, R7, #1
                                          FLdS S0, CzValue
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR R1, Area_Pointer
                                          LdRB R4, Color.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {VFP}
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdRSW X7, Indexer
                                          LdR X1, ZBuffer_Pointer
                                          Sub X7, X7, #1
                                          LdR S0, CzValue
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR X1, Area_Pointer
                                          LdRB W4, Color.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea ) and ( Bitmap_J_Top > 0 ) and
                   ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and ( Bitmap_I_Left > 0 ) and
                         ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  Color := Texture_Pointer^[ Precalc_J_Top + Bitmap_I_Left ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov RSi, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX RCx, Color.Alpha
                                          LEA RSi, [ RSi + RBx * 4 - 4 ]
                                          Mov RDi, Area_Pointer
                                          MovSS [ RSi ], Xmm0
                                          JRCxZ @Over
                                          LEA RDi, [ RDi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Mov EBx, Indexer
                                          Mov ESi, Area_Pointer
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX ECx, Color.Alpha
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          JECxZ @Over
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                       {$IfDef VFP}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdR R7, Indexer
                                          LdR R1, ZBuffer_Pointer
                                          Sub R7, R7, #1
                                          FLdS S0, CzValue
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR R1, Area_Pointer
                                          LdRB R4, Color.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {VFP}
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdRSW X7, Indexer
                                          LdR X1, ZBuffer_Pointer
                                          Sub X7, X7, #1
                                          LdR S0, CzValue
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR X1, Area_Pointer
                                          LdRB W4, Color.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and ( Bitmap_I_Right > 0 ) and
                         ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                  Color := Texture_Pointer^[ Precalc_J_Top + Bitmap_I_Right ];
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov RSi, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX RCx, Color.Alpha
                                          LEA RSi, [ RSi + RBx * 4 - 4 ]
                                          Mov RDi, Area_Pointer
                                          MovSS [ RSi ], Xmm0
                                          JRCxZ @Over
                                          LEA RDi, [ RDi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$IfDef SpeedPascal}
                                        Asm
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Mov EBx, Indexer
                                          Mov ESi, Area_Pointer
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) }
                                          MovZX ECx, Color.Alpha
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          JECxZ @Over
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                       {$IfDef VFP}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdR R7, Indexer
                                          LdR R1, ZBuffer_Pointer
                                          Sub R7, R7, #1
                                          FLdS S0, CzValue
                                          Add R2, R1, R7, LSL #2
                                          FStS S0, [ R2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR R1, Area_Pointer
                                          LdRB R4, Color.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'S0' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {VFP}
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* ZBuffer_Pointer^[ Indexer ] := CzValue *)
                                          LdRSW X7, Indexer
                                          LdR X1, ZBuffer_Pointer
                                          Sub X7, X7, #1
                                          LdR S0, CzValue
                                          Add X2, X1, X7, LSL #2
                                          StR S0, [ X2 ]
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color ) *)
                                          LdR X1, Area_Pointer
                                          LdRB W4, Color.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'S0', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
               {$Else}
               { Outside bottom left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Bottom );
                Internal_Put_3d_Pixel( CxMinus, C_Y1, CzValue, Color );
               { Outside bottom right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Bottom );
                Internal_Put_3d_Pixel( CxPlus, C_Y1, CzValue, Color );
               { Outside top left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Top );
                Internal_Put_3d_Pixel( CxMinus, C_Y2, CzValue, Color );
               { Outside top right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Top );
                Internal_Put_3d_Pixel( CxPlus, C_Y2, CzValue, Color );
               {$EndIf} {Optimize}
              End;
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Bitmap_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
       {$IfDef Optimize}
        Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap.X_Area;
        Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap.X_Area;
       {$EndIf}
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( C_Z + Z );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( C_Z - Z );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( C_Z - Z )
            else
              Draw( C_Z + Z );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow depth bitmap shaded line.

    This procedure draws two bitmapped depth shaded bowed
    lines across the z-buffered image area horizontally
    while extending the depth toward the viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                       My_YBottom, My_YTop, My_MaxY: LongInt; C_Z: Single;
                                                                       Far_Color: Image_Element; Var Bitmap: Image_Type;
                                                                       Var Shader: Shading_Type; Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Bitmap_J_Bottom: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt; Far_Color: Image_Element );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer,
          Texture_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold2,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea,
          Hold_Top_Row,
          Precalc_J_Top,
          Hold_Bottom_Row,
          Precalc_J_Bottom: LongInt;
         {$IfDef Intel32}
          Hold_Low,
          Hold_High,
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          HoldZ,
          CxPlus,
          CxMinus,
          Bitmap_I_Left,
          Bitmap_I_Right,
          Intensity_Left_Top,
          Intensity_Right_Top,
          Intensity_Left_Bottom,
          Intensity_Right_Bottom: LongInt;
          CzValue: Single;
          Color,
          Shade,
          Color_Shade: Image_Element;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0.0
            then
              Begin
               { Do precalculations }
                HoldZ := Trunc( CzValue );
                Surface_Point.Z := HoldZ;
                Surface_Point.W := 0.0;
                Surface_Normal.Z := ZValue;
                Surface_Normal.W := 0.0;
                CxPlus := C_X + X;
                CxMinus := C_X - X;
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap_XArea;
                Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap_XArea;
               { Inside bottom left }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and
                   ( Bitmap_J_Bottom > 0 ) and ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Precalc_J_Bottom + Bitmap_I_Left ] }
                                    Mov EAx, Precalc_J_Bottom
                                    Add EAx, Bitmap_I_Left
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Left
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Left }
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Intensity_Left_Bottom := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          MovSXD R10, HoldZ
                                          Mov RCx, $7FFFFFFF
                                          MovSXD R9, Intensity_Left_Bottom
                                          Mov RBx, RCx
                                          Sub RCx, R10
                                         { Do Red values }
                                          MovZX RAx, Color.Red
                                          MovZX R8, Far_Color.Red
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Red, Al
                                         { Do Blue values }
                                          MovZX RAx, Color.Blue
                                          MovZX R8, Far_Color.Blue
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Blue, Al
                                         { Do Green values }
                                          MovZX RAx, Color.Green
                                          MovZX R8, Far_Color.Green
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          MovZX RCx, Color.Alpha
                                          Mov Color_Shade.Green, Al
                                         { Do alpha }
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          JRCxZ @Over
                                          Mov RSi, Area_Pointer
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom ) *)
                                          LdR R0, Intensity_Left_Bottom
                                          LdRB R1, Color.Red
                                          LdRB R2, Color.Blue
                                          LdRB R3, Color.Green
                                          LdRB R4, Color.Alpha
                                          Mul R1, R1, R0
                                          Mul R2, R2, R0
                                          Mul R3, R3, R0
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, Shade.Red
                                          StRB R2, Shade.Blue
                                          StRB R3, Shade.Green
                                          StRB R4, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom ) *)
                                          LdR W0, Intensity_Left_Bottom
                                          LdRB W1, Color.Red
                                          LdRB W2, Color.Blue
                                          LdRB W3, Color.Green
                                          LdRB W4, Color.Alpha
                                          Mul W1, W1, W0
                                          Mul W2, W2, W0
                                          Mul W3, W3, W0
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, Shade.Red
                                          StRB W2, Shade.Blue
                                          StRB W3, Shade.Green
                                          StRB W4, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Precalc_J_Bottom + Bitmap_I_Right ] }
                                    Mov EAx, Precalc_J_Bottom
                                    Add EAx, Bitmap_I_Right
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Right
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Right }
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Intensity_Right_Bottom := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          MovSXD R10, HoldZ
                                          Mov RCx, $7FFFFFFF
                                          MovSXD R9, Intensity_Right_Bottom
                                          Mov RBx, RCx
                                          Sub RCx, R10
                                         { Do red values }
                                          MovZX RAx, Color.Red
                                          MovZX R8, Far_Color.Red
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Red, Al
                                         { Do blue values }
                                          MovZX RAx, Color.Blue
                                          MovZX R8, Far_Color.Blue
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Blue, Al
                                         { Do green values }
                                          MovZX RAx, Color.Green
                                          MovZX R8, Far_Color.Green
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          MovZX RCx, Color.Alpha
                                          Mov Color_Shade.Green, Al
                                         { Do alpha }
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          JRCxZ @Over
                                          Mov RSi, Area_Pointer
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, byte ptr Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Bottom
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom ) *)
                                          LdR R0, Intensity_Right_Bottom
                                          LdRB R1, Color.Red
                                          LdRB R2, Color.Blue
                                          LdRB R3, Color.Green
                                          LdRB R4, Color.Alpha
                                          Mul R1, R1, R0
                                          Mul R2, R2, R0
                                          Mul R3, R3, R0
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, Shade.Red
                                          StRB R2, Shade.Blue
                                          StRB R3, Shade.Green
                                          StRB R4, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom ) *)
                                          LdR W0, Intensity_Right_Bottom
                                          LdRB W1, Color.Red
                                          LdRB W2, Color.Blue
                                          LdRB W3, Color.Green
                                          LdRB W4, Color.Alpha
                                          Mul W1, W1, W0
                                          Mul W2, W2, W0
                                          Mul W3, W3, W0
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, Shade.Red
                                          StRB W2, Shade.Blue
                                          StRB W3, Shade.Green
                                          StRB W4, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea ) and ( Bitmap_J_Top > 0 ) and ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Precalc_J_Top + Bitmap_I_Left ] }
                                    Mov EAx, Precalc_J_Top
                                    Add EAx, Bitmap_I_Left
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Left
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Left }
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Top + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Intensity_Left_Top := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          MovSXD R10, HoldZ
                                          Mov RCx, $7FFFFFFF
                                          MovSXD R9, Intensity_Left_Top
                                          Mov RBx, RCx
                                          Sub RCx, R10
                                         { Do red values }
                                          MovZX RAx, Color.Red
                                          MovZX R8, Far_Color.Red
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Red, Al
                                         { Do blue values }
                                          MovZX RAx, Color.Blue
                                          MovZX R8, Far_Color.Blue
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Blue, Al
                                         { Do green values }
                                          MovZX RAx, Color.Green
                                          MovZX R8, Far_Color.Green
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          MovZX RCx, Color.Alpha
                                          Mov Color_Shade.Green, Al
                                         { Do alpha }
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          JRCxZ @Over
                                          Mov RSi, Area_Pointer
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, byte ptr Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add EBx, EAx
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Intensity_Left_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top ) *)
                                          LdR R0, Intensity_Left_Top
                                          LdRB R1, Color.Red
                                          LdRB R2, Color.Blue
                                          LdRB R3, Color.Green
                                          LdRB R4, Color.Alpha
                                          Mul R1, R1, R0
                                          Mul R2, R2, R0
                                          Mul R3, R3, R0
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, Shade.Red
                                          StRB R2, Shade.Blue
                                          StRB R3, Shade.Green
                                          StRB R4, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top ) *)
                                          LdR W0, Intensity_Left_Top
                                          LdRB W1, Color.Red
                                          LdRB W2, Color.Blue
                                          LdRB W3, Color.Green
                                          LdRB W4, Color.Alpha
                                          Mul W1, W1, W0
                                          Mul W2, W2, W0
                                          Mul W3, W3, W0
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, Shade.Red
                                          StRB W2, Shade.Blue
                                          StRB W3, Shade.Green
                                          StRB W4, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Color := Texture_Pointer^[ Precalc_J_Top + Bitmap_I_Right ] }
                                    Mov EAx, Precalc_J_Top
                                    Add EAx, Bitmap_I_Right
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Right
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Right }
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Top + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Intensity_Right_Top := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          MovSXD R10, HoldZ
                                          Mov RCx, $7FFFFFFF
                                          MovSXD R9, Intensity_Right_Top
                                          Mov RBx, RCx
                                          Sub RCx, R10
                                         { Do red values }
                                          MovZX RAx, Color.Red
                                          MovZX R8, Far_Color.Red
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Red, Al
                                         { Do blue values }
                                          MovZX RAx, Color.Blue
                                          MovZX R8, Far_Color.Blue
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          Mov Color_Shade.Blue, Al
                                         { Do green values }
                                          MovZX RAx, Color.Green
                                          MovZX R8, Far_Color.Green
                                          IMul R9
                                          IMul R8, R10
                                          SAR RAx, 8
                                          IMul RCx
                                          Add RAx, R8
                                         {$IfDef Faster1}
                                          Mov RDx, RAx
                                          SAR RDx, 32
                                          IDiv EBx
                                         {$Else}
                                          CQO
                                          IDiv RBx
                                         {$EndIf}
                                          MovZX RCx, Color.Alpha
                                          Mov Color_Shade.Green, Al
                                         { Do alpha }
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          JRCxZ @Over
                                          Mov RSi, Area_Pointer
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, byte ptr Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, byte ptr Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul dword ptr Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZx EAx, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          MovZX EAx, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Intensity_Right_Top
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top ) *)
                                          LdR R0, Intensity_Right_Top
                                          LdRB R1, Color.Red
                                          LdRB R2, Color.Blue
                                          LdRB R3, Color.Green
                                          LdRB R4, Color.Alpha
                                          Mul R1, R1, R0
                                          Mul R2, R2, R0
                                          Mul R3, R3, R0
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          LSR R3, R3, #8
                                          StRB R1, Shade.Red
                                          StRB R2, Shade.Blue
                                          StRB R3, Shade.Green
                                          StRB R4, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                        Asm
                                         (* Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top ) *)
                                          LdR W0, Intensity_Right_Top
                                          LdRB W1, Color.Red
                                          LdRB W2, Color.Blue
                                          LdRB W3, Color.Green
                                          LdRB W4, Color.Alpha
                                          Mul W1, W1, W0
                                          Mul W2, W2, W0
                                          Mul W3, W3, W0
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          LSR W3, W3, #8
                                          StRB W1, Shade.Red
                                          StRB W2, Shade.Blue
                                          StRB W3, Shade.Green
                                          StRB W4, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
               {$Else}
               { Outside bottom left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Bottom );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxMinus;
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.X := -X;
                      Surface_Normal.Y := Y1;
                      Intensity_Left_Bottom := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                      Shade := Internal_Calculate_Shade( Color, Intensity_Left_Bottom );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxMinus, C_Y1, CzValue, Color_Shade );
                    End;
               { Outside bottom right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Bottom );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxPlus;
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.X := X;
                      Surface_Normal.Y := Y1;
                      Intensity_Right_Bottom := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                      Shade := Internal_Calculate_Shade( Color, Intensity_Right_Bottom );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxPlus, C_Y1, CzValue, Color_Shade );
                    End;
               { Outside top left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Top );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxMinus;
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.X := -X;
                      Surface_Normal.Y := Y2;
                      Intensity_Left_Top := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                      Shade := Internal_Calculate_Shade( Color, Intensity_Left_Top );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxMinus, C_Y2, CzValue, Color_Shade );
                    End;
               { Outside top right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Top );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxPlus;
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.X := X;
                      Surface_Normal.Y := Y2;
                      Intensity_Right_Top := Shader.Calculate_Shade( Surface_Point, Surface_Normal );
                      Shade := Internal_Calculate_Shade( Color, Intensity_Right_Top );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxPlus, C_Y2, CzValue, Color_Shade );
                    End;
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Shaded_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z, Far_Color );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z, Far_Color );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z, Far_Color )
            else
              Draw( Z, Far_Color );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Procedure:  Sphere Texture type - Double bow depth bitmap colored shaded line.

    This procedure draws two bitmapped depth colored shaded
    bowed lines across the z-buffered image area
    horizontally while extending the depth toward the
    viewpoint.

***********************************************************)

    Procedure Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Shaded_Line( Y1, Y2, C_X, C_Y1, C_Y2, X_Radius, Z_Radius,
                                                                               My_YBottom, My_YTop, My_MaxY: LongInt;
                                                                               C_Z: Single; Far_Color: Image_Element;
                                                                               Var Bitmap: Image_Type;
                                                                               Var Shader: Shading_Type; Convex: Boolean );
      Var
        X,
        My_MaxX,
        My_XLeft,
        My_XRight,
        Bitmap_J_Top,
        Bitmap_J_Bottom: LongInt;

     (* This sub-procedure draws the pixels *)
      Procedure Draw( ZValue: LongInt; Far_Color: Image_Element );
        Const
          Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Shaded_Line.Draw';
        Var
         {$IfDef Optimize}
          Area_Pointer,
          Texture_Pointer: DImage_Type_Pointer;
          ZBuffer_Pointer: ZBuffer_Type_Pointer;
          Indexer,
          Hold2,
          Hold_XArea,
          Hold_YArea,
          Bitmap_XArea,
          Bitmap_YArea,
          Hold_Top_Row,
          Precalc_J_Top,
          Hold_Bottom_Row,
          Precalc_J_Bottom: LongInt;
         {$IfDef Intel32}
          Hold_Low,
          Hold_High,
          Blend_Destination: LongInt;
         {$EndIf} {Intel32}
         {$EndIf} {Optimize}
          Surface_Point,
          Surface_Normal: Vector_3D_Type;
          HoldZ,
          CxPlus,
          CxMinus,
          Bitmap_I_Left,
          Bitmap_I_Right: LongInt;
          CzValue: Single;
          Color,
          Shade,
          Color_Shade,
          Current_Color_Left_Top,
          Current_Color_Right_Top,
          Current_Color_Left_Bottom,
          Current_Color_Right_Bottom: Image_Element;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          CzValue := C_Z + ZValue;
          If CzValue > 0.0
            then
              Begin
                HoldZ := Trunc( CzValue );
                Surface_Point.Z := HoldZ;
                Surface_Point.W := 0.0;
                Surface_Normal.Z := ZValue;
                Surface_Normal.W := 0.0;
                CxPlus := C_X + X;
                CxMinus := C_X - X;
               { Do precalculations }
                Bitmap_I_Left := ( My_XLeft * Bitmap.X_Area ) div My_MaxX;
                Bitmap_I_Right := ( My_XRight * Bitmap.X_Area ) div My_MaxX;
               {$IfDef Optimize}
                Hold_XArea := X_Area;
                Hold_YArea := Y_Area;
                ZBuffer_Pointer := ZBuffer;
                Area_Pointer := Image_Area;
                Bitmap_XArea := Bitmap.X_Area;
                Bitmap_YArea := Bitmap.Y_Area;
                Texture_Pointer := Bitmap.Image_Area;
                Hold_Top_Row := Pred( C_Y1 ) * Hold_XArea;
                Hold_Bottom_Row := Pred( C_Y2 ) * Hold_XArea;
                Precalc_J_Top := Pred( Bitmap_J_Top ) * Bitmap_XArea;
                Precalc_J_Bottom := Pred( Bitmap_J_Bottom ) * Bitmap_XArea;
               { draw the pixels }
                If ( C_Y1 > 0 ) and ( C_Y1 <= Hold_YArea ) and
                   ( Bitmap_J_Bottom > 0 ) and ( Bitmap_J_Bottom <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.Y := Y1;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Left }
                                    Mov EAx, Precalc_J_Bottom
                                    Add EAx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Left
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Left }
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Left_Bottom );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          MovSXD R10, HoldZ
                                          Mov EBx, ECx
                                          Sub ECx, R10d
                                          MovZX EAx, Far_Color.Red
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Red
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Bottom.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Blue
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Bottom.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Green
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Bottom.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX RCx, Color.Alpha
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          JRCxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov RSi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Bottom.Image_Element.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Bottom.Image_Element.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Bottom.Image_Element.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Bottom.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Bottom.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Bottom.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom ) *)
                                          LdRB R0, Color.Red
                                          LdRB R1, Color.Blue
                                          LdRB R2, Color.Green
                                          LdRB R3, Color.Alpha
                                          LdRB R4, Current_Color_Left_Bottom.Red
                                          LdRB R5, Current_Color_Left_Bottom.Blue
                                          LdRB R6, Current_Color_Left_Bottom.Green
                                          Mul R0, R0, R4
                                          Mul R1, R1, R5
                                          Mul R2, R2, R6
                                          LSR R0, R0, #8
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          StRB R0, Shade.Red
                                          StRB R1, Shade.Blue
                                          StRB R2, Shade.Green
                                          StRB R3, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                       {$IfDef Faster2}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom ) *)
                                          LdR S0, Color
                                          LdR S1, Current_Color_Left_Bottom
                                          LdRB W0, Color.Alpha
                                         {$IfDef Neon}
                                          UMulL V0.8H, V0.8B, V1.8B
                                          ShRN V0.8B, V0.8H, #8
                                          Ins V0.B[ 3 ], W0
                                         {$Else}
                                          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                          .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                         {$EndIf} (*Neon*)
                                          StR S0, Shade
                                        End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                       {$Else}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom ) *)
                                          LdRB W0, Color.Red
                                          LdRB W1, Color.Blue
                                          LdRB W2, Color.Green
                                          LdRB W3, Color.Alpha
                                          LdRB W4, Current_Color_Left_Bottom.Red
                                          LdRB W5, Current_Color_Left_Bottom.Blue
                                          LdRB W6, Current_Color_Left_Bottom.Green
                                          Mul W0, W0, W4
                                          Mul W1, W1, W5
                                          Mul W2, W2, W6
                                          LSR W0, W0, #8
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          StRB W0, Shade.Red
                                          StRB W1, Shade.Blue
                                          StRB W2, Shade.Green
                                          StRB W3, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
                                       {$EndIf} {Faster2}
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Top_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Right }
                                    Mov EAx, Precalc_J_Bottom
                                    Add EAx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Right
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Bottom + Bitmap_I_Right }
                                    Mov EBx, Precalc_J_Bottom
                                    Add EBx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Bottom + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Shader.Calculate_Color( Surface_Point, Surface_Normal,
                                                              Current_Color_Right_Bottom );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          MovSXD R10, HoldZ
                                          Mov EBx, ECx
                                          Sub ECx, R10d
                                          MovZX EAx, Far_Color.Red
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Red
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Bottom.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Blue
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Bottom.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Green
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Bottom.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX RCx, Color.Alpha
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          JRCxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov RSi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Bottom.Image_Element.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Bottom.Image_Element.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Bottom.Image_Element.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Bottom.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Bottom.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Bottom.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom ) *)
                                          LdRB R0, Color.Red
                                          LdRB R1, Color.Blue
                                          LdRB R2, Color.Green
                                          LdRB R3, Color.Alpha
                                          LdRB R4, Current_Color_Right_Bottom.Red
                                          LdRB R5, Current_Color_Right_Bottom.Blue
                                          LdRB R6, Current_Color_Right_Bottom.Green
                                          Mul R0, R0, R4
                                          Mul R1, R1, R5
                                          Mul R2, R2, R6
                                          LSR R0, R0, #8
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          StRB R0, Shade.Red
                                          StRB R1, Shade.Blue
                                          StRB R2, Shade.Green
                                          StRB R3, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                       {$IfDef Faster2}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom ) *)
                                          LdR S0, Color
                                          LdR S1, Current_Color_Right_Bottom
                                          LdRB W0, Color.Alpha
                                         {$IfDef Neon}
                                          UMulL V0.8H, V0.8B, V1.8B
                                          ShRN V0.8B, V0.8H, #8
                                          Ins V0.B[ 3 ], W0
                                         {$Else}
                                          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                          .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                         {$EndIf} (*Neon*)
                                          StR S0, Shade
                                        End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                       {$Else}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom ) *)
                                          LdRB W0, Color.Red
                                          LdRB W1, Color.Blue
                                          LdRB W2, Color.Green
                                          LdRB W3, Color.Alpha
                                          LdRB W4, Current_Color_Right_Bottom.Red
                                          LdRB W5, Current_Color_Right_Bottom.Blue
                                          LdRB W6, Current_Color_Right_Bottom.Green
                                          Mul W0, W0, W4
                                          Mul W1, W1, W5
                                          Mul W2, W2, W6
                                          LSR W0, W0, #8
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          StRB W0, Shade.Red
                                          StRB W1, Shade.Blue
                                          StRB W2, Shade.Green
                                          StRB W3, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
                                       {$EndIf} {Faster2}
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
                If ( C_Y2 > 0 ) and ( C_Y2 <= Hold_YArea ) and
                   ( Bitmap_J_Top > 0 ) and ( Bitmap_J_Top <= Bitmap_YArea )
                  then
                    Begin
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.Y := Y2;
                      If ( CxMinus > 0 ) and ( CxMinus <= Hold_XArea ) and
                         ( Bitmap_I_Left > 0 ) and ( Bitmap_I_Left <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxMinus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Left }
                                    Mov EAx, Precalc_J_Top
                                    Add EAx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Left
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Left }
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Left
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Top + Bitmap_I_Left;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxMinus;
                                        Surface_Normal.X := -X;
                                        Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Left_Top );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          MovSXD R10, HoldZ
                                          Mov EBx, ECx
                                          Sub ECx, R10d
                                          MovZX EAx, Far_Color.Red
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Red
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Top.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Blue
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Top.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Green
                                          Mov R9, RDx
                                          Mul Current_Color_Left_Top.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX RCx, Color.Alpha
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          JRCxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov RSi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Top.Image_Element.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Top.Image_Element.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Left_Top.Image_Element.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Top.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Top.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Left_Top.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top ) *)
                                          LdRB R0, Color.Red
                                          LdRB R1, Color.Blue
                                          LdRB R2, Color.Green
                                          LdRB R3, Color.Alpha
                                          LdRB R4, Current_Color_Left_Top.Red
                                          LdRB R5, Current_Color_Left_Top.Blue
                                          LdRB R6, Current_Color_Left_Top.Green
                                          Mul R0, R0, R4
                                          Mul R1, R1, R5
                                          Mul R2, R2, R6
                                          LSR R0, R0, #8
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          StRB R0, Shade.Red
                                          StRB R1, Shade.Blue
                                          StRB R2, Shade.Green
                                          StRB R3, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                       {$IfDef Faster2}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top ) *)
                                          LdR S0, Color
                                          LdR S1, Current_Color_Left_Top
                                          LdRB W0, Color.Alpha
                                         {$IfDef Neon}
                                          UMulL V0.8H, V0.8B, V1.8B
                                          ShRN V0.8B, V0.8H, #8
                                          Ins V0.B[ 3 ], W0
                                         {$Else}
                                          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                          .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                         {$EndIf} (*Neon*)
                                          StR S0, Shade
                                        End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                       {$Else}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top ) *)
                                          LdRB W0, Color.Red
                                          LdRB W1, Color.Blue
                                          LdRB W2, Color.Green
                                          LdRB W3, Color.Alpha
                                          LdRB W4, Current_Color_Left_Top.Red
                                          LdRB W5, Current_Color_Left_Top.Blue
                                          LdRB W6, Current_Color_Left_Top.Green
                                          Mul W0, W0, W4
                                          Mul W1, W1, W5
                                          Mul W2, W2, W6
                                          LSR W0, W0, #8
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          StRB W0, Shade.Red
                                          StRB W1, Shade.Blue
                                          StRB W2, Shade.Green
                                          StRB W3, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
                                       {$EndIf} {Faster2}
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                      If ( CxPlus > 0 ) and ( CxPlus <= Hold_XArea ) and
                         ( Bitmap_I_Right > 0 ) and ( Bitmap_I_Right <= Bitmap_XArea )
                        then
                          Begin
                            Indexer := Hold_Bottom_Row + CxPlus;
                            If ZBuffer_Pointer^[ Indexer ] > CzValue
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Right }
                                    Mov EAx, Precalc_J_Top
                                    Add EAx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov R8, Texture_Pointer
                                    CDQE
                                    Mov EAx, [ R8 + RAx * 4 - 4 ]
                                    Mov Color, EAx
                                  End [ 'RAx', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Right
                                    Mov ESi, Texture_Pointer
                                    Dec EBx
                                    Mov EAx, [ ESi + EBx * 4 ]
                                    Mov Color, EAx
                                  End;
                                 {$Else}
                                  Asm
                                    Push EBx
                                    Push ESi
                                   { Hold2 := Precalc_J_Top + Bitmap_I_Right }
                                    Mov EBx, Precalc_J_Top
                                    Add EBx, Bitmap_I_Right
                                   { Color := Texture_Pointer^[ Hold2 ] }
                                    Mov ESi, Texture_Pointer
                                    Mov EBx, [ ESi + EBx * 4 - 4 ]
                                    Mov Color, EBx
                                    Pop ESi
                                    Pop EBx
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                  Hold2 := Precalc_J_Top + Bitmap_I_Right;
                                  Color := Texture_Pointer^[ Hold2 ];
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                  If Color.Alpha <> 0
                                    then
                                      Begin
                                       {$IfDef AMD64}
                                        Asm
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov R8, ZBuffer_Pointer
                                          MovSXD RBx, Indexer
                                          MovSS Xmm0, CzValue
                                          MovSS [ R8 + RBx * 4 - 4 ], Xmm0
                                        End [ 'RBx', 'R8', 'Xmm0' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          Dec EBx
                                          FStP dword ptr [ EDi + EBx * 4 ]
                                        End;
                                       {$Else}
                                        Asm
                                          Push EBx
                                          Push EDi
                                         { ZBuffer_Pointer^[ Indexer ] := CzValue }
                                          Mov EDi, ZBuffer_Pointer
                                          Mov EBx, Indexer
                                          FLd CzValue
                                          FStP dword ptr [ EDi + EBx * 4 - 4 ]
                                          Pop EDi
                                          Pop EBx
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                        ZBuffer_Pointer^[ Indexer ] := CzValue;
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                        Surface_Point.X := CxPlus;
                                        Surface_Normal.X := X;
                                        Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Right_Top );
                                       {$IfDef AMD64}
                                        Asm
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          MovSXD R10, HoldZ
                                          Mov EBx, ECx
                                          Sub ECx, R10d
                                          MovZX EAx, Far_Color.Red
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Red
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Top.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Blue
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Top.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul R10d
                                          Mov R8, RAx
                                          Mov Al, Color.Green
                                          Mov R9, RDx
                                          Mul Current_Color_Right_Top.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX RCx, Color.Alpha
                                          Add EAx, R8d
                                          AdC EDx, R9d
                                          JRCxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov RSi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          MovSXD RBx, Indexer
                                          LEA RDi, [ RSi + RBx * 4 - 4 ]
                                         {$IfDef PreFetch}
                                          PreFetch [ RDi ]
                                         {$EndIf}
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                         {$IfDef Faster}
                                          Mov EBx, $100
                                          PMovZXBW Xmm0, Color_Shade
                                          PMovZXBW Xmm2, [ RDi ]
                                          Sub EBx, ECx
                                          MovD Xmm1, ECx
                                          MovD Xmm3, EBx
                                          PShufLW Xmm1, Xmm1, 0
                                          PShufLW Xmm3, Xmm3, 0
                                          PMulLW Xmm0, Xmm1
                                          PMulLW Xmm2, Xmm3
                                          PAddUSW Xmm0, Xmm2
                                          PSRLW Xmm0, 8
                                          PBlendW Xmm0, Xmm1, 8
                                          PackUSWB Xmm0, Xmm0
                                          MovD [ RDi ], Xmm0
                                         {$Else}
                                          Mov EBx, $100
                                         { Destination.Alpha := Source.Alpha }
                                          Mov [ RDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                         { Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Blue
                                         { Destination.Red := byte( Calculate_Red shr 8 ) }
                                          Mov [ RDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) }
                                          MovZX EDx, [ RDi ].Image_Element.Green
                                         { Destination.Blue := byte( Calculate_Blue shr 8 ) }
                                          Mov [ RDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                         { Destination.Green := byte( Calculate_Green shr 8 ) }
                                          Mov [ RDi ].Image_Element.Green, Ah
                                         {$EndIf} {Faster}
                                          @Over:
                                        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10',
                                              'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
                                       {$Else}
                                       {$IfDef Intel32}
                                       {$IfDef SpeedPascal}
                                        Asm
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Red
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Top.Image_Element.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Red, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Blue
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Top.Image_Element.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Blue, Al
                                          MovZX EAx, byte ptr Far_Color.Image_Element.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Image_Element.Green
                                          Mov Hold_High, EDx
                                          Mul byte ptr Current_Color_Right_Top.Image_Element.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, byte ptr Color.Image_Element.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Image_Element.Alpha, Cl
                                          Mov ESi, Area_Pointer
                                          Mov EBx, Indexer
                                          Mov Color_Shade.Image_Element.Green, Al
                                          Dec EBx
                                          JECxZ !Over
                                          LEA EDi, [ ESi + EBx * 4 ]
                                          Cmp Cl, $FF
                                          JNE !Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp !Over
                                          !Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Mov Blend_Destination, EBx
                                          Mov Al, Color_Shade.Image_Element.Red
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Red
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Blue
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov Al, Color_Shade.Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Bh
                                          Mul Cl
                                          Mov EBx, EAx
                                          Mov Al, [ EDi ].Image_Element.Green
                                          Mul byte ptr Blend_Destination
                                          Add Bx, Ax
                                          Mov [ EDi ].Image_Element.Green, Bh
                                          !Over:
                                        End;
                                       {$Else}
                                        Asm
                                          PushAD
                                         { Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top ) }
                                         { Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ ) }
                                          Mov ECx, $7FFFFFFF
                                          Mov EBx, ECx
                                          Sub ECx, HoldZ
                                          MovZX EAx, Far_Color.Red
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Red
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Top.Red
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Red, Al
                                          MovZX EAx, Far_Color.Blue
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Blue
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Top.Blue
                                          MovZX EAx, Ah
                                          IMul ECx
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          IDiv EBx
                                          Mov Color_Shade.Blue, Al
                                          MovZX EAx, Far_Color.Green
                                          IMul dword ptr HoldZ
                                          Mov Hold_Low, EAx
                                          Mov Al, Color.Green
                                          Mov Hold_High, EDx
                                          Mul Current_Color_Right_Top.Green
                                          MovZX EAx, Ah
                                          IMul ECx
                                          MovZX ECx, Color.Alpha
                                          Add EAx, Hold_Low
                                          AdC EDx, Hold_High
                                          JECxZ @Over
                                          IDiv EBx
                                          Mov Color_Shade.Alpha, Cl
                                         { Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) }
                                          Mov ESi, Area_Pointer
                                          Mov Color_Shade.Green, Al
                                          Mov EBx, Indexer
                                          LEA EDi, [ ESi + EBx * 4 - 4 ]
                                          Cmp Cl, $FF
                                          JNE @Skip
                                          Mov EAx, Color_Shade
                                          StoSD
                                          Jmp @Over
                                          @Skip:
                                          Mov EBx, $100
                                          Sub EBx, ECx
                                          Mov EBx, $100
                                          Mov [ EDi ].Image_Element.Alpha, Cl
                                          Sub EBx, ECx
                                          MovZX EDx, [ EDi ].Image_Element.Red
                                          MovZX EAx, Color_Shade.Red
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Blue
                                          Mov [ EDi ].Image_Element.Red, Ah
                                          MovZX EAx, Color_Shade.Blue
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          MovZX EDx, [ EDi ].Image_Element.Green
                                          Mov [ EDi ].Image_Element.Blue, Ah
                                          MovZX EAx, Color_Shade.Green
                                          IMul EDx, EBx
                                          IMul EAx, ECx
                                          Add EAx, EDx
                                          Mov [ EDi ].Image_Element.Green, Ah
                                          @Over:
                                          PopAD
                                        End;
                                       {$EndIf} {SP}
                                       {$Else}
                                       {$IfDef Arm32}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top ) *)
                                          LdRB R0, Color.Red
                                          LdRB R1, Color.Blue
                                          LdRB R2, Color.Green
                                          LdRB R3, Color.Alpha
                                          LdRB R4, Current_Color_Right_Top.Red
                                          LdRB R5, Current_Color_Right_Top.Blue
                                          LdRB R6, Current_Color_Right_Top.Green
                                          Mul R0, R0, R4
                                          Mul R1, R1, R5
                                          Mul R2, R2, R6
                                          LSR R0, R0, #8
                                          LSR R1, R1, #8
                                          LSR R2, R2, #8
                                          StRB R0, Shade.Red
                                          StRB R1, Shade.Blue
                                          StRB R2, Shade.Green
                                          StRB R3, Shade.Alpha
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdR R7, Indexer
                                          LdR R1, Area_Pointer
                                          Sub R7, R7, #1
                                          LdRB R4, Color_Shade.Alpha
                                          Add R2, R1, R7, LSL #2
                                          Cmp R4, #0xFF
                                          BNE .LOver
                                          LdR R0, Color_Shade
                                          StR R0, [ R2 ]
                                          B .LSkip
                                          .LOver:
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          RSb R5, R4, #0x100
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB R4, [ R2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Red
                                          LdRB R6, [ R2, Image_Element.Red ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Blue
                                          LdRB R6, [ R2, Image_Element.Blue ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB R0, Color_Shade.Green
                                          LdRB R6, [ R2, Image_Element.Green ]
                                          Mul R3, R0, R4
                                          MlA R3, R6, R5, R3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR R3, R3, #8
                                          StRB R3, [ R2, Image_Element.Green ]
                                          .LSkip:
                                        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                       {$Else}
                                       {$IfDef Arm64}
                                       {$IfDef Faster2}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top ) *)
                                          LdR S0, Color
                                          LdR S1, Current_Color_Right_Top
                                          LdRB W0, Color.Alpha
                                         {$IfDef Neon}
                                          UMulL V0.8H, V0.8B, V1.8B
                                          ShRN V0.8B, V0.8H, #8
                                          Ins V0.B[ 3 ], W0
                                         {$Else}
                                          .Long 0x2E21C000  (* UMulL V0.8H,V0.8B,V1.8B *)
                                          .Long 0x0F088400  (* ShRN V0.8B,V0.8H,#8 *)
                                          .Long 0x4E071C00  (* Ins V0.B[3],W0 *)
                                         {$EndIf} (*Neon*)
                                          StR S0, Shade
                                        End [ 'W0', 'S0', 'S1', 'Q0', 'Q1' ];
                                       {$Else}
                                        Asm
                                         (* Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top ) *)
                                          LdRB W0, Color.Red
                                          LdRB W1, Color.Blue
                                          LdRB W2, Color.Green
                                          LdRB W3, Color.Alpha
                                          LdRB W4, Current_Color_Right_Top.Red
                                          LdRB W5, Current_Color_Right_Top.Blue
                                          LdRB W6, Current_Color_Right_Top.Green
                                          Mul W0, W0, W4
                                          Mul W1, W1, W5
                                          Mul W2, W2, W6
                                          LSR W0, W0, #8
                                          LSR W1, W1, #8
                                          LSR W2, W2, #8
                                          StRB W0, Shade.Red
                                          StRB W1, Shade.Blue
                                          StRB W2, Shade.Green
                                          StRB W3, Shade.Alpha
                                        End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6' ];
                                       {$EndIf} {Faster2}
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Asm
                                         (* Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade ) *)
                                          LdRSW X7, Indexer
                                          LdR X1, Area_Pointer
                                          Sub X7, X7, #1
                                          LdRB W4, Color_Shade.Alpha
                                          Add X2, X1, X7, LSL #2
                                          Cmp W4, #0xFF
                                          B.NE .LOver
                                          LdR W0, Color_Shade
                                          StR W0, [ X2 ]
                                          B .LSkip
                                          .LOver:
                                         {$IfDef Faster3}
                                          LdR S0, Color_Shade
                                          Mov W5, #0x100
                                          LdR S1, [ X2 ]
                                          Sub W5, W5, W4
                                         {$IfDef Neon}
                                          Dub V2.8B, W4              (* Blend_Source *)
                                          Dup V3.8B, W5              (* Blend_Destination *)
                                          UMulL V0.8H, V0.8B, V2.8B  (* Source * Blend_Source *)
                                          UMulL V1.8H, V1.8B, V3.8B  (* Destionation * Blend_Destination *)
                                          AddHN V0.8B, V0.8H, V1.8H  (* Add and shift right by 8 too *)
                                          Ins V0.B[ 3 ], V2.B[ 3 ]   (* alter the alpha channel *)
                                         {$Else}
                                          .Long 0x0E010C82  (* Dub V2.8B,W4 *)
                                          .Long 0x0E010CA3  (* Dup V3.8B,W5 *)
                                          .Long 0x2E22C000  (* UMulL V0.8H,V0.8B,V2.8B *)
                                          .Long 0x2E23C021  (* UMulL V1.8H,V1.8B,V3.8B *)
                                          .Long 0x0E214000  (* AddHN V0.8B,V0.8H,V1.8H *)
                                          .Long 0x6E071C40  (* Ins V0.B[3],V2.B[3] *)
                                         {$EndIf} (*Neon*)
                                          StR S0, [ X2 ]
                                         {$Else}
                                         (* Blend_Destination := $100 - Blend_Source *)
                                          Mov W5, #0x100
                                          Sub W5, W5, W4
                                         (* Destination.Alpha := Source.Alpha *)
                                          StRB W4, [ X2, Image_Element.Alpha ]
                                         (* Calculate_Red := ( Source.Red * Blend_Source ) + ( Destination.Red * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Red
                                          LdRB W6, [ X2, Image_Element.Red ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Red := byte( Calculate_Red shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Red ]
                                         (* Calculate_Blue := ( Source.Blue * Blend_Source ) + ( Destination.Blue * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Blue
                                          LdRB W6, [ X2, Image_Element.Blue ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Blue := byte( Calculate_Blue shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Blue ]
                                         (* Calculate_Green := ( Source.Green * Blend_Source ) + ( Destination.Green * Blend_Destination ) *)
                                          LdRB W0, Color_Shade.Green
                                          LdRB W6, [ X2, Image_Element.Green ]
                                          Mul W3, W0, W4
                                          MAdd W3, W6, W5, W3
                                         (* Destination.Green := byte( Calculate_Green shr 8 ) *)
                                          LSR W3, W3, #8
                                          StRB W3, [ X2, Image_Element.Green ]
                                         {$EndIf}
                                          .LSkip:
                                        End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'Q0', 'Q1', 'Q2', 'Q3' ];
                                       {$Else}
                                        Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top );
                                        Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                                        Internal_Blend_Color( Area_Pointer^[ Indexer ], Color_Shade );
                                       {$EndIf} {Arm64}
                                       {$EndIf} {Arm32}
                                       {$EndIf} {Intel32}
                                       {$EndIf} {AMD64}
                                      End;
                                End;
                          End;
                    End;
               {$Else}
               { Outside bottom left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Bottom );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxMinus;
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.X := -X;
                      Surface_Normal.Y := Y1;
                      Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Left_Bottom );
                      Shade := Internal_Calculate_Color( Color, Current_Color_Left_Bottom );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxMinus, C_Y1, CzValue, Color_Shade );
                    End;
               { Outside bottom right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Bottom );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxPlus;
                      Surface_Point.Y := C_Y1;
                      Surface_Normal.X := X;
                      Surface_Normal.Y := Y1;
                      Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Right_Bottom );
                      Shade := Internal_Calculate_Color( Color, Current_Color_Right_Bottom );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxPlus, C_Y1, CzValue, Color_Shade );
                    End;
               { Outside top left }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Left, Bitmap_J_Top );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxMinus;
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.X := -X;
                      Surface_Normal.Y := Y2;
                      Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Left_Top );
                      Shade := Internal_Calculate_Color( Color, Current_Color_Left_Top );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxMinus, C_Y2, CzValue, Color_Shade );
                    End;
               { Outside top right }
                Color := Bitmap.Internal_Get_Pixel( Bitmap_I_Right, Bitmap_J_Top );
                If Color.Alpha <> 0
                  then
                    Begin
                      Surface_Point.X := CxPlus;
                      Surface_Point.Y := C_Y2;
                      Surface_Normal.X := X;
                      Surface_Normal.Y := Y2;
                      Shader.Calculate_Color( Surface_Point, Surface_Normal, Current_Color_Right_Top );
                      Shade := Internal_Calculate_Color( Color, Current_Color_Right_Top );
                      Color_Shade := Internal_Figure_Shade( Shade, Far_Color, HoldZ );
                      Internal_Put_3d_Pixel( CxPlus, C_Y2, CzValue, Color_Shade );
                    End;
               {$EndIf} {Optimize}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.Double_Bow_Depth_Bitmap_Colored_Shaded_Line';
      Var
        T: TXType;
        D: DXType;
        Z,
        Loop_Limit: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( X_Radius < 1 ) or ( Z_Radius < 0 ) or
           ( ( C_Y1 < 0 ) or ( C_Y1 > Y_Area ) and ( C_Y2 < 0 ) or ( C_Y2 > Y_Area ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up bitmap coordinates }
        My_MaxX := X_Radius * 2;
        My_XLeft := 0;
        My_XRight := My_MaxX;
       { Draw the lines }
        Prepare_For_CircleX( X, Z, X_Radius, Z_Radius, T, D );
        Bitmap_J_Top := ( My_YTop * Bitmap.Y_Area ) div My_MaxY;
        Bitmap_J_Bottom := ( My_YBottom * Bitmap.Y_Area ) div My_MaxY;
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            If not Convex
              then
                Draw( Z, Far_Color );
            Inc( Z );
            T[ 9 ] := T[ 9 ] + T[ 3 ];
            If D[ 1 ] < 0
              then
                Begin
                  D[ 1 ] := D[ 1 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] + T[ 9 ];
                End
              else
                Begin
                  If Convex
                    then
                      Draw( -Z, Far_Color );
                  Dec( X );
                  T[ 8 ] := T[ 8 ] - T[ 6 ];
                  D[ 1 ] := D[ 1 ] - T[ 8 ] + T[ 9 ] + T[ 2 ];
                  D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 9 ] + T[ 5 ];
                  Inc( My_XLeft );
                  Dec( My_XRight );
                End;
            Dec( Loop_Limit );
          End;
        Loop_Limit := Max_Loops;
        Repeat
          If Convex
            then
              Draw( -Z, Far_Color )
            else
              Draw( Z, Far_Color );
          Dec( X );
          Inc( My_XLeft );
          Dec( My_XRight );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Z );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Color sphere.

    This function renders a solid colored bubble like sphere
    in the Z-buffered image area at the given coordinates.
    It returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IColor_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                Color: Image_Element; Line, Line_Total: Word; Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This sub-routine draws the sphere line *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IColor_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the sphere line }
                Double_Bow_Color_Line( C_X, CyPlus, CyMinus, X, Trunc( ZPlus ),
                                       My_YBottom, My_YTop, My_MaxY, C_Z, Color, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IColor_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IColor_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up for sphere }
        Current_Line := 1;
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        Delta_Z := Z_Radius / X_Radius;
        My_MaxY := Y_Radius * 2;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Color sphere depth.

    This function renders a solid colored bubble like sphere
    in the Z-buffered image area at the given coordinates
    with depth shading. It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IColor_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                      C_Z: Double; Color, Far_Color: Image_Element;
                                                      Line, Line_Total: Word; Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This sub-routine draws the sphere parts *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IColor_Sphere_Depth.Depth';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the line }
                Double_Bow_Color_Line_Depth( C_X, CyPlus, CyMinus, X, Trunc( ZPlus ), My_YBottom,
                                             My_YTop, My_MaxY, C_Z, Color, Far_Color, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IColor_Sphere_Depth';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IColor_Sphere_Depth := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up for the sphere }
        Current_Line := 1;
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        Delta_Z := Z_Radius / X_Radius;
        My_MaxY := Y_Radius * 2;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Depth color shaded sphere.

    This function renders a depth and light shaded colored
    bubble like sphere in the Z-buffered image area at the
    given coordinates. It returns zero if successful, other-
    wise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IDepth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                             C_Z: Double; Color, Far_Color: Image_Element;
                                                             Var Shader: Shading_Type; Line, Line_Total: Word;
                                                             Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This sub-routine draws the sphere parts *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IDepth_Color_Shaded_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform Calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the line }
                Double_Bow_Depth_Color_Shaded_Line( Y, -Y, C_X, CyPlus, CyMinus, X, Trunc( ZPlus ), My_YBottom, My_YTop,
                                                    My_MaxY, C_Z, Color, Far_Color, Shader, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IDepth_Color_Shaded_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IDepth_Color_Shaded_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up for the sphere }
        Current_Line := 1;
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        Delta_Z := Z_Radius / X_Radius;
        My_MaxY := Y_Radius * 2;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0  ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Depth colored shaded sphere.

    This function renders a depth and light colored bubble
    like sphere in the Z-buffered image area at the given
    coordinates.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function Sphere_Texture_Type.IDepth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                               C_Z: Double; Color, Far_Color: Image_Element;
                                                               Var Shader: Shading_Type; Line, Line_Total: Word;
                                                               Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This sub-routine draws the sphere parts *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IDepth_Colored_Shaded_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Line = Current_Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the line }
                Double_Bow_Depth_Colored_Shaded_Line( Y, -Y, C_X, CyPlus, CyMinus, X, Trunc( ZPlus ), My_YBottom, My_YTop,
                                                      My_MaxY, C_Z, Color, Far_Color, Shader, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IDepth_Colored_Shaded_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IDepth_Colored_Shaded_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
       { Set up for the sphere }
        Current_Line := 1;
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        Delta_Z := Z_Radius / X_Radius;
        My_MaxY := Y_Radius * 2;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal bitmap sphere.

    This function renders a bitmapped bubble like sphere in
    the Z-buffered image area at the given coordinates.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IBitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                 Var Bitmap: Image_Type; Line, Line_Total: Word; Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IBitmap_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the line }
                Double_Bow_Bitmap_Line( C_X, CyPlus, CyMinus, X, Trunc( ZPlus ), My_YBottom,
                                        My_YTop, My_MaxY, C_Z, Bitmap, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IBitmap_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IBitmap_Sphere := 0;
       { Check parametes }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
        Current_Line := 1;
       { Draw the sphere }
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        Delta_Z := Z_Radius / X_Radius;
        My_MaxY := Y_Radius * 2;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Depth Bitmap shaded sphere.

    This function renders a depth shaded and light shaded
    bitmapped bubble like sphere in the Z-buffered image
    area at the given coordinates.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IBitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                        Far_Color: Image_Element; Var Bitmap: Image_Type;
                                                        Var Shader: Shading_Type; Line, Line_Total: Word;
                                                        Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IBitmap_Shaded_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the line }
                Double_Bow_Depth_Bitmap_Shaded_Line( Y, -Y, C_X, CyPlus, CyMinus, X, Trunc( ZPlus ), My_YBottom,
                                                     My_YTop, My_MaxY, C_Z, Far_Color, Bitmap, Shader, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IBitmap_Shaded_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IBitmap_Shaded_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
        Current_Line := 1;
       { Draw the sphere }
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        My_MaxY := Y_Radius * 2;
        Delta_Z := Z_Radius / X_Radius;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Internal Depth Bitmap colored shaded sphere.

    This function renders a depth color shaded and light
    colored shaded bitmapped bubble like sphere in the
    Z-buffered image area at the given coordinates.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.IBitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                         Far_Color: Image_Element; Var Bitmap: Image_Type;
                                                         Var Shader: Shading_Type; Line, Line_Total: Word;
                                                         Convex: Boolean ): LongInt;
      Var
        Delta_Z: Double;
        X,
        Y,
        My_MaxY,
        My_YTop,
        My_YBottom: LongInt;
        Current_Line: Word;

     (* This procedure draws the sphere's lines *)
      Procedure Draw;
        Const
          Title = 'Sphere_Texture_Type.IBitmap_Colored_Sphere.Draw';
        Var
          ZPlus: Double;
          CyPlus,
          CyMinus: LongInt;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          If Current_Line = Line
            then
              Begin
               { Perform calculations }
                CyPlus := C_Y + Y;
                CyMinus := C_Y - Y;
                ZPlus := X * Delta_Z;
               { Draw the sphere line }
                Double_Bow_Depth_Bitmap_Colored_Shaded_Line( Y, -Y, C_X, CyPlus, CyMinus, X, Trunc( ZPlus ),
                                                             My_YBottom, My_YTop, My_MaxY, C_Z, Far_Color,
                                                             Bitmap, Shader, Convex );
              End;
          Inc( Current_Line );
          If Current_Line > Line_Total
            then
              Current_Line := 1;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Sphere_Texture_Type.IBitmap_Colored_Sphere';
      Var
        T: TXType;
        D: DXType;
        Loop_Limit: LongInt;
        Draw_Pixel: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        IBitmap_Colored_Sphere := 0;
       { Check parameters }
        If ( X_Radius < 1 ) or ( Y_Radius < 1 ) or ( Z_Radius < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid radius' );
             {$EndIf}
              Exit;
            End;
        Current_Line := 1;
       { Draw the sphere }
        My_YTop := Y_Radius;
        My_YBottom := Y_Radius;
        My_MaxY := Y_Radius * 2;
        Delta_Z := Z_Radius / X_Radius;
        Prepare_For_CircleX( X, Y, X_Radius, Y_Radius, T, D );
        Loop_Limit := Max_Loops;
        While ( D[ 2 ] < 0 ) and ( Loop_Limit > 0 ) do
          Begin
            Draw;
            Circle_Calculate1X( X, Y, T, D );
            Dec( My_YTop );
            Inc( My_YBottom );
            Dec( Loop_Limit );
          End;
        Draw_Pixel := True;
        Loop_Limit := Max_Loops;
        Repeat
          If Draw_Pixel
            then
              Begin
                Draw;
                Draw_Pixel := False;
              End;
          Dec( X );
          T[ 8 ] := T[ 8 ] - T[ 6 ];
          If D[ 2 ] < 0
            then
              Begin
                Inc( Y );
                T[ 9 ] := T[ 9 ] + T[ 3 ];
                D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ] + T[ 9 ];
                Dec( My_YTop );
                Inc( My_YBottom );
                Draw_Pixel := True;
              End
            else
              D[ 2 ] := D[ 2 ] - T[ 8 ] + T[ 5 ];
          Dec( Loop_Limit );
        Until ( X < 0 ) or ( Loop_Limit < 0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Sphere Texture type - Color sphere.

    This function renders a solid colored bubble
    like sphere in the Z-buffered image area at
    the given coordinates.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Sphere_Texture_Type.Color_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                               Color: Image_Element; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IColor_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Color, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Color_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < cSphere_Size_Limit[ 1 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Color_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, cSphere_Size_Limit[ 1 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Color_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Color_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            CZ := C_Z;
            MyColor := Color;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Color_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Color_Sphere_Thread,
                                        {$Else}
                                         @Color_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Color_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Color_Sphere := IColor_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Color, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Color_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Color_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Color sphere depth.

    This function renders a solid colored bubble like sphere
    in the Z-buffered image area at the given coordinates
    with depth shading. It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Color_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                     Color, Far_Color: Image_Element; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IColor_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Color, Far_Color, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Color_Sphere_Depth';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < cSphere_Size_Limit[ 2 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Color_Sphere_Depth := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, cSphere_Size_Limit[ 2 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Color_Sphere_Depth := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Color_Sphere_Depth := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            CZ := C_Z;
            MyColor := Color;
            MyFarColor := Far_Color;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Color_Sphere_Depth_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Color_Sphere_Depth_Thread,
                                        {$Else}
                                         @Color_Sphere_Depth_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Color_Sphere_Depth := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Color_Sphere_Depth := IColor_Sphere_Depth( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                   Color, Far_Color, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Color_Sphere_Depth := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Color_Sphere_Depth := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Depth color shaded sphere.

    This function renders a depth shaded colored bubble like
    sphere in the Z-buffered image area at the given
    coordinates. It returns zero if successful, otherwise an
    error code.

***********************************************************)

    Function Sphere_Texture_Type.Depth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                            C_Z: Double; Color, Far_Color: Image_Element;
                                                            Var Shader: Shading_Type; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IDepth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                Color, Far_Color, Shader, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Depth_Color_Shaded_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < cSphere_Size_Limit[ 3 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Depth_Color_Shaded_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, cSphere_Size_Limit[ 3 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Depth_Color_Shaded_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Depth_Color_Shaded_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            CZ := C_Z;
            MyColor := Color;
            MyFarColor := Far_Color;
            MyShader := @Shader;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Depth_Color_Shaded_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Depth_Color_Shaded_Sphere_Thread,
                                        {$Else}
                                         @Depth_Color_Shaded_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Depth_Color_Shaded_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Depth_Color_Shaded_Sphere := IDepth_Color_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Color,
                                                                 Far_Color, Shader, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Depth_Color_Shaded_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Depth_Color_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Depth colored shaded sphere.

    This function renders a depth and light colored bubble
    like sphere in the Z-buffered image area at the given
    coordinates.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function Sphere_Texture_Type.Depth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt;
                                                              C_Z: Double; Color, Far_Color: Image_Element;
                                                              Var Shader: Shading_Type; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IDepth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                  Color, Far_Color, Shader, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Depth_Colored_Shaded_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < cSphere_Size_Limit[ 4 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, cSphere_Size_Limit[ 4 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            CZ := C_Z;
            MyColor := Color;
            MyFarColor := Far_Color;
            MyShader := @Shader;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Depth_Colored_Shaded_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Depth_Colored_Shaded_Sphere_Thread,
                                        {$Else}
                                         @Depth_Colored_Shaded_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Depth_Colored_Shaded_Sphere := IDepth_Colored_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                                     Color, Far_Color, Shader, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Depth_Colored_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Sphere Texture type - Bitmap sphere.

    This function renders a bitmapped bubble
    like sphere in the Z-buffered image area at
    the given coordinates.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Sphere_Texture_Type.Bitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                Var Bitmap: Image_Type; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IBitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Bitmap, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Bitmap_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < tSphere_Size_Limit[ 1 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished' );
             {$EndIf}
              Bitmap_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, tSphere_Size_Limit[ 1 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Bitmap_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Bitmap_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            CZ := C_Z;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            Texture := @Bitmap;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Bitmap_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Bitmap_Sphere_Thread,
                                        {$Else}
                                         @Bitmap_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Bitmap_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Bitmap_Sphere := IBitmap_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z, Bitmap, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Bitmap_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Bitmap_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Depth Bitmap shaded sphere.

    This function renders a depth shaded and light shaded
    bitmapped bubble like sphere in the Z-buffered image
    area at the given coordinates.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Depth_Bitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                             Far_Color: Image_Element; Var Bitmap: Image_Type;
                                                             Var Shader: Shading_Type; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IBitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                           Far_Color, Bitmap, Shader, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Depth_Bitmap_Shaded_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < tSphere_Size_Limit[ 2 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished' );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, tSphere_Size_Limit[ 2 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            CZ := C_Z;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            Texture := @Bitmap;
            MyFarColor := Far_Color;
            MyShader := @Shader;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Bitmap_Shaded_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Bitmap_Shaded_Sphere_Thread,
                                        {$Else}
                                         @Bitmap_Shaded_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Depth_Bitmap_Shaded_Sphere := IBitmap_Shaded_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                             Far_Color, Bitmap, Shader, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Depth_Bitmap_Shaded_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Sphere Texture type - Depth Bitmap colored shaded sphere.

    This function renders a depth color shaded and light
    colored shaded bitmapped bubble like sphere in the
    Z-buffered image area at the given coordinates.  It
    returns zero if successful, otherwise an error code.

***********************************************************)

    Function Sphere_Texture_Type.Depth_Bitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius: LongInt; C_Z: Double;
                                                              Far_Color: Image_Element; Var Bitmap: Image_Type;
                                                              Var Shader: Shading_Type; Convex: Boolean ): LongInt;

     (* This sub-function draws the sphere with a single thread *)
      Function Single: LongInt;
        Begin
          Single := IBitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                            Far_Color, Bitmap, Shader, 1, 1, Convex );
        End;

      Const
        Title = 'Sphere_Texture_Type.Depth_Bitmap_Colored_Sphere';
      Var
        Thread_Data: Block_Pointer_Type;
        Thread: Thread_Manager_Pointer_Type;
        My_Result: LongInt;
        Use_Threads: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Single_Thread or ( NThreads = 1 ) or ( Y_Radius < tSphere_Size_Limit[ 3 ] )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished' );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := Single;
              Exit;
            End;
       { Determine how many threads to use }
        Use_Threads := Calculate_Threads( Y_Radius, tSphere_Size_Limit[ 3 ] );
       { Allocate memory for thread }
        Thread_Data := Nil;
        My_Result := Allocate_Block( Thread_Data );
        If Thread_Data = Nil
          then
            My_Result := Out_Of_Memory;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Allocate_Block error', My_Result );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := Single;
              Exit;
            End;
       { Start the thread }
        My_Result := Thread_Creation( Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation error', My_Result );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := Single;
              Exit;
            End;
       { Initialize the block }
        With Thread_Data^ do
          Begin
            Block_Identity := Block_Identifier;
            Image := @Self;
            Next := Nil;
            Do_Line := 2;
            Total_Lines := Use_Threads;
            CX := C_X;
            CY := C_Y;
            CZ := C_Z;
            XRadius := X_Radius;
            YRadius := Y_Radius;
            ZRadius := Z_Radius;
            Texture := @Bitmap;
            MyFarColor := Far_Color;
            MyShader := @Shader;
            IsConvex := Convex;
           {$IfDef FreePascal}
            Thread_Pointer := @Bitmap_Colored_Sphere_Thread;
           {$EndIf}
          End;
       { Start the new task }
        My_Result := Thread_Assign_Task( Thread,
                                        {$IfDef VirtualPascal}
                                         Bitmap_Colored_Sphere_Thread,
                                        {$Else}
                                         @Bitmap_Colored_Sphere_Thread,
                                        {$EndIf}
                                         Thread_Data, True );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Assign_Task error', My_Result );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := Single;
              Exit;
            End;
       { Work on our portion of the sphere }
        Depth_Bitmap_Colored_Sphere := IBitmap_Colored_Sphere( C_X, C_Y, X_Radius, Y_Radius, Z_Radius, C_Z,
                                                               Far_Color, Bitmap, Shader, 1, Use_Threads, Convex );
       { Wait for the thread to finish }
        My_Result := Thread_Destruction( Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction error', My_Result );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := My_Result;
              Exit;
            End;
       { Dispose of the thread's memory }
        My_Result := Deallocate_Block( Thread_Data );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Deallocate_Block error', My_Result );
             {$EndIf}
              Depth_Bitmap_Colored_Sphere := My_Result;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This procedure disposing of all the
    memory in the recycle bin.

***************************************)

    Procedure Uninitialize;
      Var
        Block: Block_Pointer_Type;
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Exit_Procedure;
       {$IfNDef SpeedPascal}
       { Exit if not ending normally }
        If ErrorAddr <> Nil
          then
            Exit;
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'TSpTxtT.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}
       { End the recycle list }
        My_Result := End_Mutex_Semaphore( Unit_Semaphore );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'TSpTxtT.Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Empty the recycle bin }
        While Recycle_Bin <> Nil do
          Begin
            Block := Recycle_Bin;
            Recycle_Bin := Block^.Next;
            Memory_Lock;
            Dispose( Block );
            Memory_Unlock;
          End;
       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'TSpTxtT.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This starts the unit semaphore and
    sets up the recycle bin.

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
       { Start the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Unit_Semaphore, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef PTrace}
              WriteOutInt( 'TSpTxtT.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Start_Unit_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'TSpTxtT.Initialize: Start_Unit_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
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
    Set up the unit structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'TSpTxtT starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'TSpTxtT.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'TSpTxtT started' );
   {$EndIf}
  End.


